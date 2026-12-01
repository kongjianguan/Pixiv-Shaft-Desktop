use std::net::SocketAddr;
use std::sync::{Mutex, OnceLock};
use std::time::Duration;

use reqwest::header::{HeaderMap, HeaderValue, REFERER, USER_AGENT};

pub const IMAGE_HOST: &str = "i.pximg.net";

const IMAGE_HOST_IPS: &[&str] = &[
    "210.140.139.134",
    "210.140.139.133",
    "210.140.139.131",
];

const PIXIV_REFERER: &str = "https://app-api.pixiv.net/";
const PIXIV_USER_AGENT: &str = "PixivIOSApp/8.6.10 (iOS 26.5; iPhone16,2)";

fn image_host_addrs() -> Vec<SocketAddr> {
    IMAGE_HOST_IPS
        .iter()
        .map(|ip| {
            format!("{ip}:443")
                .parse()
                .unwrap_or_else(|_| panic!("配置的 CDN 地址不是合法 IP: {ip}"))
        })
        .collect()
}

pub fn image_client(bypass: bool, proxy: bool) -> reqwest::Client {
    let mut headers = HeaderMap::new();
    headers.insert(REFERER, HeaderValue::from_static(PIXIV_REFERER));
    headers.insert(USER_AGENT, HeaderValue::from_static(PIXIV_USER_AGENT));

    let mut builder = reqwest::Client::builder();
    if bypass {
        builder = builder
            .use_preconfigured_tls((*crate::tls::client_config(false)).clone())
            .http1_only()
            .resolve_to_addrs(IMAGE_HOST, &image_host_addrs());
    }
    crate::proxy::configure(builder, proxy)
        .default_headers(headers)
        .connect_timeout(Duration::from_secs(15))
        .timeout(Duration::from_secs(30))
        .build()
        .expect("构建图片客户端")
}

struct Cache {
    key: Option<(bool, bool)>,
    client: Option<reqwest::Client>,
}

static CACHE: OnceLock<Mutex<Cache>> = OnceLock::new();

fn cached_client(bypass: bool, proxy: bool) -> reqwest::Client {
    let cell = CACHE.get_or_init(|| Mutex::new(Cache { key: None, client: None }));
    let mut guard = cell.lock().expect("图片客户端缓存锁");
    if guard.key == Some((bypass, proxy)) {
        if let Some(existing) = guard.client.as_ref() {
            return existing.clone();
        }
    }
    let built = image_client(bypass, proxy);
    guard.key = Some((bypass, proxy));
    guard.client = Some(built.clone());
    built
}

pub async fn fetch_image(url: &str) -> Result<Vec<u8>, String> {
    let bypass = crate::settings::get_bool("isDirectConnect", true)?;
    let proxy = crate::settings::get_bool("useProxy", false)?;
    let client = cached_client(bypass, proxy);
    let response = client
        .get(url)
        .send()
        .await
        .map_err(|e| format!("请求 {url} 失败: {e}"))?;

    let status = response.status();
    if !status.is_success() {
        return Err(format!("请求 {url} 返回状态码 {status}"));
    }

    let bytes = response
        .bytes()
        .await
        .map_err(|e| format!("读取 {url} 的响应体失败: {e}"))?;
    Ok(bytes.to_vec())
}
