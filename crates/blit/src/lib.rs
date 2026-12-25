//! blit.cc as an application: what answers at an address is in the file of
//! `routes/` named for it, from which `sdo` writes the router.
//! The `blit` binary serves it, `sdo build` crawls that server into static
//! files, and `blit-i18n` keeps the catalogues in step with the templates.

pub mod config;
pub mod cv;
pub mod routes;
pub mod server;
pub mod site;
