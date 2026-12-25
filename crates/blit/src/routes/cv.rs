//! `/cv`: the CV as an article, typeset by [`crate::cv`].

use std::ops::Deref;

// The template's `__` calls resolve through `Deref` to `Layout`'s impl.
use askama_gettext::Translate as _;
use askamastar::{Page, Route as _, get, view};
use axum::extract::State;
use axum::response::Result;
use koan_kit_web as kit;

use crate::routes::__root::Layout;
use crate::routes::cv_pdf::Pdf;
use crate::site::Site;

#[get("/cv")]
pub struct Cv;

#[view("cv/page.html")]
pub struct CvPage {
    layout: Layout,
    /// Typst's HTML from the repository's own `content/cv.typ`, rendered `|safe`.
    cv: String,
}

impl Deref for CvPage {
    type Target = Layout;

    fn deref(&self) -> &Layout {
        &self.layout
    }
}

impl Page for Cv {
    type Cx = State<Site>;
    type View = CvPage;

    async fn load(&self, State(site): &State<Site>) -> Result<CvPage> {
        let layout = Layout::of(self, site, false);
        Ok(CvPage {
            layout,
            cv: site.cv().html.clone(),
        })
    }
}
