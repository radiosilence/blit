//! What a page is drawn with: everything the site needs, loaded once, and the
//! locale it is asked for in.

use std::path::Path;
use std::sync::Arc;

use anyhow::Result;
use askama_gettext::{Catalogs, Translator};
use sando::Assets;

use crate::config::{FUZZY, LOCALES, Locale, SOURCE};

/// The site in one locale. Each locale's pages are routed with their own.
#[derive(Clone)]
pub struct Site {
    pub locale: &'static Locale,
    loaded: Arc<Loaded>,
}

struct Loaded {
    catalogs: Catalogs,
    /// What `sdo` published: the stylesheet, the font, the icons and the
    /// manifest at their hashed names, with their references already rewritten.
    assets: Assets,
    cv: crate::cv::Cv,
}

impl Site {
    /// The site in each of its locales, from this crate and the assets `sdo`
    /// published into `SANDO_ASSETS`.
    pub fn open() -> Result<Vec<Self>> {
        Self::load(Path::new(env!("CARGO_MANIFEST_DIR")), Assets::from_env()?)
    }

    /// Reads the catalogues and the CV from the crate's directory.
    pub fn load(root: &Path, assets: Assets) -> Result<Vec<Self>> {
        let codes: Vec<&str> = LOCALES.iter().map(|l| l.code).collect();
        let loaded = Arc::new(Loaded {
            catalogs: Catalogs::load(&root.join("locales"), &codes, SOURCE, FUZZY)?,
            assets,
            cv: crate::cv::render(root)?,
        });
        let site = |locale| Self {
            locale,
            loaded: Arc::clone(&loaded),
        };
        Ok(LOCALES.iter().map(site).collect())
    }

    pub fn assets(&self) -> &Assets {
        &self.loaded.assets
    }

    /// The CV, typeset once and shared by every locale.
    pub fn cv(&self) -> &crate::cv::Cv {
        &self.loaded.cv
    }

    pub fn translator(&self) -> Translator<'_> {
        Translator::new(&self.loaded.catalogs, self.locale.code)
    }
}
