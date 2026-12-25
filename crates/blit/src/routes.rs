//! Written by `sdo` from the files in `routes/`. What is changed here is lost.

use ::askamastar::RouterExt as _;

#[path = "routes"]
pub mod __root {
    #[path = "__root.rs"]
    mod __file;
    pub use __file::*;
}

#[path = "routes"]
pub mod cv {
    #[path = "cv.rs"]
    mod __file;
    pub use __file::*;
}

#[path = "routes"]
pub mod cv_pdf {
    #[path = "cv[.]pdf.rs"]
    mod __file;
    pub use __file::*;
}

#[path = "routes"]
pub mod index {
    #[path = "index.rs"]
    mod __file;
    pub use __file::*;
}

#[rustfmt::skip]
pub fn router() -> ::axum::Router<__root::Context> {
    __root::layer(::axum::Router::new()
        .page::<index::Home>()  // GET  /
        .page::<cv::Cv>()       // GET  /cv
        .handle(cv_pdf::pdf)    // GET  /cv.pdf
    )
}
