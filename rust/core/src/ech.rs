use std::net::SocketAddr;
use std::sync::{Arc, OnceLock};
use std::time::Duration;

use base64::Engine;
use base64::engine::general_purpose::STANDARD;
use reqwest::header::HeaderMap;
use rustls::client::{EchConfig, EchMode};
use rustls::crypto::aws_lc_rs::hpke::ALL_SUPPORTED_SUITES;
use rustls::pki_types::EchConfigListBytes;
use tokio::sync::Mutex;

const ALIDNS_RESOLVE_ENDPOINT: &str = "https://223.5.5.5/resolve";
const ECH_BOOTSTRAP_HOST: &str = "cloudflare-ech.com";
const ECH_IPS: [&str; 2] = ["104.18.10.118", "104.18.11.118"];

const PIXIV_HOSTS: [&str; 4] = [
    "app-api.pixiv.net",
    "oauth.secure.pixiv.net",
    "www.pixiv.net",
    "comic.pixiv.net",
];

struct CachedClient {
    proxy: Option<bool>,
    client: Option<Arc<reqwest::Client>>,
}

static CLIENT: OnceLock<Mutex<CachedClient>> = OnceLock::new();

fn cell() -> &'static Mutex<CachedClient> {
    CLIENT.get_or_init(|| Mutex::new(CachedClient { proxy: None, client: None }))
}

pub async fn client(proxy: bool) -> Result<Arc<reqwest::Client>, String> {
    let mut guard = cell().lock().await;
    if guard.proxy == Some(proxy) {
        if let Some(existing) = guard.client.as_ref() {
            return Ok(existing.clone());
        }
    }
    let built = Arc::new(build_client(&lookup_ech_config().await?, proxy).await?);
    guard.proxy = Some(proxy);
    guard.client = Some(built.clone());
    Ok(built)
}

async fn invalidate_client() {
    cell().lock().await.client = None;
}

async fn lookup_ech_config() -> Result<Vec<u8>, String> {
    let response = reqwest::Client::builder()
        .no_proxy()
        .connect_timeout(Duration::from_secs(8))
        .build()
        .map_err(|e| format!("构建解析用客户端失败：{e}"))?
        .get(ALIDNS_RESOLVE_ENDPOINT)
        .query(&[("name", ECH_BOOTSTRAP_HOST), ("type", "HTTPS")])
        .header("accept", "application/json")
        .send()
        .await
        .map_err(|e| format!("AliDNS 请求失败：{e}"))?;

    let body: serde_json::Value = response
        .json()
        .await
        .map_err(|e| format!("解析 AliDNS 响应失败：{e}"))?;
    let answers = body["Answer"]
        .as_array()
        .ok_or_else(|| "AliDNS 响应里没有 Answer".to_string())?;

    for answer in answers {
        let data = answer["data"].as_str().unwrap_or("");
        if let Some(ech) = extract_https_svc_param(data, "ech") {
            return STANDARD
                .decode(ech.trim())
                .map_err(|e| format!("ECH 配置 base64 解码失败：{e}"));
        }
    }
    Err("HTTPS 记录里没有 ech= 参数".to_string())
}

fn extract_https_svc_param<'a>(data: &'a str, key: &str) -> Option<&'a str> {
    let prefix = format!("{key}=\"");
    let start = data.find(&prefix)? + prefix.len();
    let tail = &data[start..];
    let end = tail.find('"')?;
    Some(&tail[..end])
}

async fn build_client(ech_config: &[u8], proxy: bool) -> Result<reqwest::Client, String> {
    let ech_config = EchConfig::new(
        EchConfigListBytes::from(ech_config.to_vec()),
        ALL_SUPPORTED_SUITES,
    )
    .map_err(|e| format!("ECH 配置无效：{e:?}"))?;

    let mut roots = rustls::RootCertStore::empty();
    roots.add_parsable_certificates(webpki_root_certs::TLS_SERVER_ROOT_CERTS.to_vec());

    let tls = rustls::ClientConfig::builder_with_provider(Arc::new(
        rustls::crypto::aws_lc_rs::default_provider(),
    ))
    .with_ech(EchMode::from(ech_config))
    .map_err(|e| format!("ECH 装配失败：{e:?}"))?
    .with_root_certificates(roots)
    .with_no_client_auth();

    let mut builder = crate::proxy::configure(reqwest::Client::builder(), proxy)
        .connect_timeout(Duration::from_secs(10))
        .timeout(Duration::from_secs(20))
        .tls_backend_preconfigured(tls);
    for host in PIXIV_HOSTS {
        for ip in ECH_IPS {
            let address: SocketAddr = format!("{ip}:443")
                .parse()
                .map_err(|e| format!("任播地址 {ip} 不合法：{e}"))?;
            builder = builder.resolve(host, address);
        }
    }
    builder
        .build()
        .map_err(|e| format!("构建 ECH 客户端失败：{e}"))
}

pub async fn request(
    host: &str,
    method: &str,
    path: &str,
    headers: HeaderMap,
    body: Option<String>,
) -> Result<(u16, String), String> {
    let proxy = crate::settings::get_bool("useProxy", false)?;
    let url = format!("https://{host}{path}");

    let first = client(proxy).await?;
    match send(&first, method, &url, headers.clone(), body.clone()).await {
        Ok(result) => return Ok(result),
        Err(failure) if !failure.ech_rejected => {
            return Err(format!("ECH 请求 {url} 失败：{}", failure.message));
        }
        Err(_) => {}
    }

    eprintln!("ECH 被服务端拒绝，重新取一份配置再试");
    invalidate_client().await;
    let refreshed = client(proxy).await?;
    match send(&refreshed, method, &url, headers, body).await {
        Ok(result) => Ok(result),
        Err(failure) => Err(format!("ECH 请求 {url} 失败：{}", failure.message)),
    }
}

struct Failure {
    message: String,
    ech_rejected: bool,
}

async fn send(
    client: &reqwest::Client,
    method: &str,
    url: &str,
    headers: HeaderMap,
    body: Option<String>,
) -> Result<(u16, String), Failure> {
    let mut builder = client.request(
        reqwest::Method::from_bytes(method.as_bytes()).map_err(|e| Failure {
            ech_rejected: false,
            message: format!("请求方法 {method} 不合法：{e}"),
        })?,
        url,
    );
    builder = builder.headers(headers);
    if let Some(payload) = body {
        builder = builder.body(payload);
    }

    let response = builder.send().await.map_err(|e| Failure {
        ech_rejected: is_ech_rejection(&e),
        message: describe(&e),
    })?;

    let status = response.status().as_u16();
    let text = response.text().await.map_err(|e| Failure {
        ech_rejected: false,
        message: describe(&e),
    })?;
    Ok((status, text))
}

fn is_ech_rejection(error: &reqwest::Error) -> bool {
    let mut source: Option<&(dyn std::error::Error + 'static)> = Some(error);
    while let Some(current) = source {
        if current.to_string().contains("ServerRejectedEncryptedClientHello") {
            return true;
        }
        source = current.source();
    }
    false
}

fn describe(error: &reqwest::Error) -> String {
    let mut parts = vec![error.to_string()];
    let mut source: Option<&(dyn std::error::Error + 'static)> = std::error::Error::source(error);
    while let Some(current) = source {
        parts.push(current.to_string());
        source = current.source();
    }
    parts.join(" → ")
}
