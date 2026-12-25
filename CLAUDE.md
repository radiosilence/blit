# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

```bash
mise run serve        # sdo serve: the server, rendering each page on request, on :3000
mise run dev          # sdo dev: every change shown in the open page, on :3000
mise run build        # sdo build: Tailwind, the hashed assets, then the crawl into dist/
mise run check        # clippy, rustfmt, tests, actionlint and the changelog
mise run ci           # Everything CI checks: check, audit, then build
mise run i18n-sync    # Extract messages from the templates into every catalogue
mise run i18n-check   # Fail when the catalogues lack a change to the templates' messages
mise run docker:build # Build the site, then the container image (PUSH=true to push)
mise run clean        # Drop dist/ and target/
```

`mise tasks` is authoritative; prefer it over this list going stale.

## Architecture Overview

Personal website for [blit.cc](https://blit.cc). A server-rendered app, prerendered
into a static site for deployment, with no framework and no bundler — the browser
receives HTML, CSS and a font, nothing else.

- **App**: Rust, in `crates/blit` (laid out per the kōan standard, §3).
  What answers at an address is in the file of `routes/` named for it, an
  askamastar page with its view, and `sdo` writes `routes.rs` from the files
  (`mise run dev`, or `sdo routes`; never edit it). `site::Site` is what a page is
  loaded from, in one locale; `server::router` puts the pages under each locale's
  path, beside the published assets (`sando::Assets::service`)
- **One server, crawled**: `blit` (`main.rs`) serves the router. `sdo build`
  (sando) runs it, crawls it from `/`, follows every internal link in pages, the
  stylesheet and the manifest, requests `Sando.toml`'s `[prerender].entries`
  (`/{locale}/`, `/{locale}/cv`, and the paths asked for by name), and writes each
  response to `dist/`. There is no render path of its own, so what is deployed is
  exactly what the server answers. Listing every route as an entry keeps the check
  that every route is reached, since sdo cannot list the app's routes
- **Templates**: [Askama](https://askama.rs) over `crates/blit/templates/` (a folder
  for each file of `routes/`), bound to a struct at compile time
- **i18n**: [askama_gettext](https://github.com/radiosilence/askama-gettext) — plain gettext `.po`, 36 locales, CLDR plurals
- **Content**: `crates/blit/content/cv.typ`, the CV in Typst
- **Styling**: [koan-kit-web](https://kit.koan.rocks/web/), the kōan web kit: its askama
  components in the templates, its stylesheet (and Geist Mono) compiled by the
  TailwindCSS v4 CLI. `styles/app.css` overrides the kit's colour tokens with the
  site's and sizes the CV's headings; nothing else restyles the kit
- **CV**: `src/cv.rs` compiles `content/cv.typ` twice with Typst, as pages
  for `/cv.pdf` and as HTML for the `/cv` article; `templates/cv.typ` styles
  both, branching on `target()`, with fonts from `fonts/` (all under `crates/blit`). The PDF is PDF/UA-1,
  and any Typst warning from either compile fails the build. Unhashed URL, because
  it gets pasted into application forms
- **Toolchain**: mise (`mise.toml`) — rust, sdo, tailwind, gh
- **Deployment**: container image → k3s on a Hetzner VPS, behind Traefik terminating
  Let's Encrypt over DNS-01. Cloudflare serves DNS only, no proxy or tunnel. The
  cluster and this deployment are one Pulumi program in
  [jaritanet](https://github.com/radiosilence/jaritanet)

Key decisions:

- Nothing ships to the browser but HTML, CSS and a font. The locale picker runs on
  `command`/`commandfor`, `closedby="any"`, `<form method="dialog">` and `autofocus`.
  Reach for a native element and style it rather than adding script.
- Base element rules in `app.css` must stay inside `@layer base`. Unlayered CSS beats
  every `@layer` regardless of specificity, so an unlayered `a` silently overrides
  utilities like `no-underline`.
- Askama binds a template to a struct at compile time, so a field a template names
  but the struct lacks fails `cargo build`. That is the type check — there is no
  runtime view guard to maintain.
- `{% extends %}` requires a child to carry every field the layout names. Those live
  once in `routes/__root.rs`'s `Layout`, which also holds `asset()` and the
  `Translate` impl; each page's view has a `layout: Layout` and `Deref<Target =
  Layout>`, and askama's generated `self.x` reaches the shared fields through it.
- askamastar's pages need no script, and this site gives them none: a layout that does
  not write `askamastar::head` and `body` is plain HTML.
- The English lives in the template: `__("github")` is both what renders and the
  `msgid`. Untranslated strings fall back to the source locale, so a new string is
  live everywhere the moment it is written.
- Which `msgstr[n]` a count selects comes from CLDR, not from the catalogue's
  `Plural-Forms` expression — but the header is checked against CLDR and a
  disagreement fails the build rather than writing to a slot nobody will translate.
- The tags in a `__h` message are names, not markup. A translator can move
  `<cv>…</cv>` wherever the sentence needs it; code decides where it points, and
  anything unregistered is escaped.
- Every asset reaches a page through `asset('logo.png')`, which gives its URL under
  a content hash. Writing the path by hand fails the build, because the crawl
  follows `href`, `src` and `content`, including absolute URLs on the site's origin,
  and a link that does not answer 200 fails it. A route in the table that no link
  reaches fails it too.
- Hashing is not decoration. nano-web picks caching by MIME type alone, so CSS,
  images and fonts are all served `immutable, max-age=1y`. `favicon.ico`,
  `robots.txt`, `geist-mono.woff2` and `cv.pdf` are the exceptions — the first two are conventions and
  the CV's URL gets pasted into application forms, so they publish unhashed and
  always. The kit names the font with a hash in its query, which does the same job.
  All but the PDF are `[assets].fixed`; the PDF is rendered by the app and
  served by `routes/cv[.]pdf.rs`, never through `asset()`.
- `dist/` is written entirely by the crawl, which clears it first. Only what
  something links to or an entry names is published.
- sdo publishes the assets: the stylesheet and the manifest name other assets, so
  their references are rewritten before their own hash is taken. Tailwind is a
  `[[steps]]` entry writing `{assets}/style.css`, sdo's staging directory, so the
  rewrite has a fixed input.
- sando's version is in three places that move together: sdo and the shared tasks'
  tag in `mise.toml`, and the library in `Cargo.toml`.
- Tailwind is the only JavaScript left — its compiler is TypeScript, and Oxide is
  only the scanner. It arrives as a mise tool.
- `mise run kit`, a step in `Sando.toml`, links the kit's source at the version
  `Cargo.lock` names to `styles/kit`, so the markup and the rules are one release.
  `mise run lint` runs its `kit-check`. The dark and light `--bg` are stated twice, in
  `app.css` and in `Head::grounds` in `layout.html`; change them together.
- `dev`, `serve` and `build` are sando's shared tasks, included in `mise.toml`; only
  blit's own tasks are in `mise-tasks/`.
- Pages are written as directory indexes (`dist/cv/index.html`) because nano-web
  resolves `/cv` to `/cv/`. Don't put extensions on internal links.
- Adding a page means a file in `src/routes/` and a folder of the same name in
  `templates/`, and its entry in `Sando.toml`.
- `dist/` sits at the workspace root beside `Sando.toml`, where mise-tasks/, the
  Dockerfile and CI expect it; the app reads the published assets from
  `SANDO_ASSETS` and everything else from the crate at run time.
- The server follows §7 and §8: the perimeter (catch-panic, 2 MiB body limit, 30 s
  timeout, 64 in flight behind load-shed), the security headers, `/healthz`,
  `tracing` to stderr under `RUST_LOG`, `sando::listener()` binding once, and SIGTERM serving
  on for 5 s then a 10 s deadline. Departures, all because production is the
  prerendered `dist/` on nano-web and this server holds no state or credential: no
  header-read timeout or connection cap (`axum::serve` has neither), no `Host`
  check against DNS rebinding (there is nothing to read), no metrics, and assets
  read from the crate at start rather than embedded in the binary.
- GitHub Actions supplies an environment and decides what runs: it checks out,
  installs mise, supplies credentials and a cargo cache, then calls just recipes.
  If a step can't be run locally, it's in the wrong file. Jobs run only for the
  domains a change touches and report through one required status, `Checks`; the
  README's CI/CD section lists the domains and how to add one.
- The deployment pins `sha-<short>`, and only CD writes that tag, after `Checks`.
  CI pushes the image under the full commit SHA, which nothing reads.
