//! `/`: the name, the role, and the way to the CV.

use std::ops::Deref;

// The template's `__` calls resolve through `Deref` to `Layout`'s impl.
use askama_gettext::Translate as _;
use askamastar::{Page, get, view};
use axum::extract::State;
use axum::response::Result;
use koan_kit_web as kit;

use crate::routes::__root::Layout;
use crate::site::Site;

#[get("/")]
pub struct Home;

#[view("index/page.html")]
pub struct HomePage {
    layout: Layout,
}

impl Deref for HomePage {
    type Target = Layout;

    fn deref(&self) -> &Layout {
        &self.layout
    }
}

impl Page for Home {
    type Cx = State<Site>;
    type View = HomePage;

    async fn load(&self, State(site): &State<Site>) -> Result<HomePage> {
        let layout = Layout::of(self, site, true);
        Ok(HomePage { layout })
    }
}
