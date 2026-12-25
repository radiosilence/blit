//! What every page has around it, `templates/__root/layout.html`: the locale it
//! is drawn in, where it lives and the links between its translations.
//!
//! A page holds a [`Layout`] and dereferences to it, so what the layout names is
//! declared once and a page adds only what its own template uses.

use askama_gettext::{Translate, Translator};
use askamastar::Address;
use axum::Router;
use axum::http::{HeaderValue, header};
use axum::middleware::map_response;
use axum::response::Response;

use crate::config::{LOCALES, Locale, ORIGIN, SOURCE};
use crate::routes::cv::Cv;
use crate::site::Site;

/// What a page is loaded from.
pub type Context = Site;

/// A page's address never carries a hash, so it is cached for the same hour as
/// any other unhashed name.
pub fn layer(router: Router<Site>) -> Router<Site> {
    router.layer(map_response(async |mut response: Response| {
        if response.status().is_success() {
            let hour = HeaderValue::from_static(sando::HOUR);
            response.headers_mut().insert(header::CACHE_CONTROL, hour);
        }
        response
    }))
}

pub struct LocaleLink {
    pub code: &'static str,
    pub href: String,
    pub name: &'static str,
    pub place: &'static str,
    pub current: bool,
}

pub struct Urls {
    pub home: String,
    pub cv: String,
}

pub struct Layout {
    site: Site,
    pub locale: &'static str,
    pub dir: &'static str,
    pub canonical_url: String,
    /// Whether to name each locale's copy as an alternate of this one.
    pub alternates: bool,
    pub urls: Urls,
    pub locale_links: Vec<LocaleLink>,
}

impl Layout {
    /// Around `page`, whose main content is in each locale if it is
    /// `translated`. The CV is written once, in English, and only the text
    /// around it is translated, which a search engine counts as the same page
    /// rather than a translation of it: its one canonical copy is the source
    /// locale's.
    pub fn of(page: &impl Address, site: &Site, translated: bool) -> Self {
        let address = page.to_string();
        let path = address.strip_prefix(site.locale.prefix).unwrap_or(&address);
        let locale_links = LOCALES.iter().map(|other| LocaleLink {
            code: other.code,
            href: url(other, path),
            name: other.name,
            place: other.place.unwrap_or_default(),
            current: other.code == site.locale.code,
        });
        let source = LOCALES.iter().find(|locale| locale.code == SOURCE);
        let canonical = source.filter(|_| !translated).unwrap_or(site.locale);
        Self {
            locale: site.locale.code,
            dir: site.locale.direction.as_str(),
            canonical_url: format!("{ORIGIN}{}", url(canonical, path)),
            alternates: translated,
            urls: Urls {
                home: url(site.locale, "/"),
                cv: Cv::at().to_string(),
            },
            locale_links: locale_links.collect(),
            site: site.clone(),
        }
    }

    pub fn asset(&self, name: &str) -> String {
        self.site.assets().href(name)
    }
}

impl Translate for Layout {
    fn translator(&self) -> Translator<'_> {
        self.site.translator()
    }
}

/// `path` in a locale. The source locale is at the root (`/`, `/cv`) and every
/// other under its code (`/fr-FR`, `/fr-FR/cv`).
fn url(locale: &Locale, path: &str) -> String {
    match locale.url(path) {
        root if root == "/" => root,
        url => url.trim_end_matches('/').to_owned(),
    }
}
