//! `/cv.pdf`: the CV's PDF, rendered by the app rather than published as an
//! asset. It is a link handed to people and pasted into application forms, so it
//! keeps its name and carries no hash. There is one, for every locale.

use askamastar::get;
use axum::extract::State;
use axum::http::{StatusCode, header};
use axum::response::{IntoResponse, Result};

use crate::config::SOURCE;
use crate::site::Site;

#[get("/cv.pdf")]
pub struct Pdf;

pub async fn pdf(_: Pdf, State(site): State<Site>) -> Result<impl IntoResponse> {
    if site.locale.code != SOURCE {
        return Err(StatusCode::NOT_FOUND.into());
    }
    let kind = [(header::CONTENT_TYPE, "application/pdf")];
    Ok((kind, site.cv().pdf.clone()))
}
