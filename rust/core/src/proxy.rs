use std::process::Command;

use reqwest::Proxy;

pub fn configure(builder: reqwest::ClientBuilder, use_proxy: bool) -> reqwest::ClientBuilder {
    if !use_proxy {
        return builder.no_proxy();
    }
    match proxy_url() {
        Some(url) => builder
            .proxy(Proxy::all(url.as_str()).unwrap_or_else(|error| panic!("代理地址 {url} 无效：{error}"))),
        None => builder,
    }
}

fn proxy_url() -> Option<String> {
    if let Some(url) = env_proxy() {
        return Some(url);
    }
    system_proxy()
}

fn env_proxy() -> Option<String> {
    for key in [
        "ALL_PROXY",
        "all_proxy",
        "HTTPS_PROXY",
        "https_proxy",
        "HTTP_PROXY",
        "http_proxy",
    ] {
        if let Ok(value) = std::env::var(key) {
            let value = value.trim();
            if value.starts_with("http://") || value.starts_with("https://") {
                return Some(value.to_string());
            }
        }
    }
    None
}

fn system_proxy() -> Option<String> {
    let output = Command::new("scutil").arg("--proxy").output().ok()?;
    if !output.status.success() {
        return None;
    }
    let text = String::from_utf8_lossy(&output.stdout);
    if value(&text, "HTTPSEnable").as_deref() == Some("1") {
        if let (Some(host), Some(port)) = (value(&text, "HTTPSProxy"), value(&text, "HTTPSPort")) {
            return Some(format!("http://{host}:{port}"));
        }
    }
    if value(&text, "HTTPEnable").as_deref() == Some("1") {
        if let (Some(host), Some(port)) = (value(&text, "HTTPProxy"), value(&text, "HTTPPort")) {
            return Some(format!("http://{host}:{port}"));
        }
    }
    None
}

fn value(text: &str, key: &str) -> Option<String> {
    let prefix = format!("{key} ");
    for line in text.lines() {
        let line = line.trim();
        if let Some(rest) = line.strip_prefix(&prefix) {
            if let Some(index) = rest.find(':') {
                let value = rest[index + 1..].trim();
                if !value.is_empty() {
                    return Some(value.to_string());
                }
            }
        }
    }
    None
}
