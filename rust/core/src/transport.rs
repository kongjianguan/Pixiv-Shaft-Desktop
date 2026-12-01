use reqwest::header::HeaderMap;

pub const APP_API_HOST: &str = "app-api.pixiv.net";
pub const OAUTH_HOST: &str = "oauth.secure.pixiv.net";

pub async fn request(
    host: &str,
    method: &str,
    path: &str,
    headers: HeaderMap,
    body: Option<String>,
) -> Result<(u16, String), String> {
    let direct_connect = crate::settings::get_bool("isDirectConnect", true)?;
    if !direct_connect {
        return crate::plain::request(host, method, path, headers, body).await;
    }
    match crate::ech::request(host, method, path, headers.clone(), body.clone()).await {
        Ok(result) => Ok(result),
        Err(ech_error) => crate::quic::request(host, method, path, headers, body)
            .await
            .map_err(|quic_error| format!("{ech_error}；QUIC 同样失败：{quic_error}")),
    }
}
