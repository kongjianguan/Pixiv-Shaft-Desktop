use std::sync::{Mutex, OnceLock};
use std::time::Duration;

use reqwest::header::HeaderMap;

struct Cache {
    proxy: Option<bool>,
    client: Option<reqwest::Client>,
}

static CACHE: OnceLock<Mutex<Cache>> = OnceLock::new();

fn client(proxy: bool) -> reqwest::Client {
    let cell = CACHE.get_or_init(|| Mutex::new(Cache { proxy: None, client: None }));
    let mut guard = cell.lock().expect("普通客户端缓存锁");
    if guard.proxy == Some(proxy) {
        if let Some(existing) = guard.client.as_ref() {
            return existing.clone();
        }
    }
    let built = crate::proxy::configure(reqwest::Client::builder(), proxy)
        .connect_timeout(Duration::from_secs(15))
        .timeout(Duration::from_secs(30))
        .build()
        .expect("构建普通 HTTPS 客户端");
    guard.proxy = Some(proxy);
    guard.client = Some(built.clone());
    built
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
    let client = client(proxy);

    let mut builder = client.request(
        reqwest::Method::from_bytes(method.as_bytes())
            .map_err(|error| format!("请求方法 {method} 不合法：{error}"))?,
        url.as_str(),
    );
    builder = builder.headers(headers);
    if let Some(payload) = body {
        builder = builder.body(payload);
    }

    let response = builder
        .send()
        .await
        .map_err(|error| format!("请求 {url} 失败：{error}"))?;
    let status = response.status().as_u16();
    let text = response
        .text()
        .await
        .map_err(|error| format!("读取 {url} 响应失败：{error}"))?;
    Ok((status, text))
}
