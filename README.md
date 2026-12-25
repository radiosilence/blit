<img alt="" src="docs/logo.svg" width="96">

# blit.cc personal site

![CI/CD](https://github.com/radiosilence/blit/actions/workflows/ci-cd.yml/badge.svg)

A server-rendered site for [blit.cc](https://blit.cc), deployed as its static prerender — a homepage and a CV, in 36 locales.
The browser gets HTML, CSS and a font. No JavaScript at all.

## Why there's no framework

The site is two pages, seven translated strings and a CV written in Typst. Its only piece of
interactivity is the language picker, so there was nothing for a client-side
framework to do.

The picker is a `<dialog>` driven entirely by attributes:

| Behaviour                    | Mechanism                             |
| ---------------------------- | ------------------------------------- |
| Open                         | `command="show-modal"` + `commandfor` |
| Click-outside and Esc        | `closedby="any"`                      |
| Close button                 | `<form method="dialog">`              |
| Scroll to the current locale | `autofocus` on the active link        |

Focus trapping and returning focus to the trigger are the element's own. The
principle is to lean on native elements for _behaviour_ and style them ourselves —
`<dialog>` is fully styleable, which is what separates it from something like
`<input type="date">` and its unstyleable shadow DOM.

This costs pre-2025 browsers: without `command` support the button does nothing.
Two lines of feature-detected script would buy that back if it ever matters.

Locale names are endonyms — the picker reads "日本語 / 日本" rather than "ja-JP".
They come from CLDR at build time: [sando](https://github.com/radiosilence/sando)'s
build script derives each locale's endonym, place and direction from ICU4X, and
`Sando.toml` overrides the two locales CLDR's compiled data has no names for
(Tibetan and Divehi).

## Stack

- [Askama](https://askama.rs) renders `crates/blit/templates/`, bound to a struct at
  compile time — a field a template names but the struct lacks fails `cargo build`
- [askama_gettext](https://github.com/radiosilence/askama-gettext) handles the messages: `__`/`__p`/`__n` in the template,
  extraction through Askama's own parser, plural selection from CLDR
- [koan-kit-web](https://kit.koan.rocks/web/), the kōan web kit, for the components, the
  stylesheet and Geist Mono, in this site's colours
- [TailwindCSS](https://tailwindcss.com) v4
- [Typst](https://typst.app), as a library, typesets the CV into both `/cv` and
  `/cv.pdf`
- Everything the build needs is installed by [mise](https://mise.jdx.dev), which also runs
  the tasks: rust, sdo, tailwind, gh

The build is a Rust binary. Tailwind is the only JavaScript left in it — its
compiler is TypeScript, and Oxide is only the scanner — so it arrives as a
pinned tool rather than as a `package.json` and a `node_modules` tree.

## How it is put together

The site is a server-rendered app: pages of
[askamastar](https://github.com/radiosilence/askamastar), each in the file of
`crates/blit/src/routes/` named for its address, from which
[sando](https://github.com/radiosilence/sando) writes the router. The same pages are
served under every locale's path. The static site is a crawl of that server by
[sando](https://github.com/radiosilence/sando)'s `sdo build`: it runs the server,
requests `/`, follows every internal link it finds in a page, the stylesheet or the
manifest, and writes each response to `dist/` (a page as a directory index). What
no link reaches is listed in `Sando.toml`'s `[prerender].entries`, as patterns over
the locales: `/{locale}/` is every locale's home, `/{locale}/cv` every CV, and the
files asked for by name are listed as paths. The static build has no render path
of its own, so `dist/` holds exactly what the server answers, and only what
something links to or an entry names. A path that does not answer 200 fails the
build, and listing every route as an entry is what fails it on a route no link
reaches.

sdo also builds the assets: Tailwind runs as a step in `Sando.toml`, and every file
in `crates/blit/assets/` is published under a content-hashed name, with the
stylesheet's and the manifest's references to the font and the icons rewritten
before their own hash is taken. `favicon.ico` and `robots.txt` keep their names,
and so does the font, which the web kit asks for with a hash in the query.
`/cv.pdf` is not an asset: the app renders it and serves it at that name.

```bash
mise run serve   # sdo serve: renders each page on request at http://127.0.0.1:3000
mise run build   # sdo build: crawls the server into dist/, which production serves
mise run dev     # sdo dev: every change shown in the open page at http://127.0.0.1:3000
```

The server listens where sdo says (`SANDO_ADDR`), reads the published assets from
`SANDO_ASSETS` and its log level from `RUST_LOG` (default `blit=info,warn`), and
answers `/healthz`.

```
Sando.toml            the origin, the locales and their overrides, the fuzzy policy,
                      the assets, the crawl's entries and the steps that build the stylesheet
crates/blit/
  build.rs            writes Sando.toml as constants (sando::build::configure)
  src/
    site.rs           Site: the catalogues, the published assets and the CV, loaded once,
                      and the locale that a page is asked for in
    routes/           what answers at each address, in the file named for it; __root.rs
                      is what every page has around it
    routes.rs         the router, which sdo writes from those files
    server.rs         the pages under each locale's path, the assets, the perimeter and
                      headers
    main.rs           the server
    bin/blit-i18n.rs  extraction into the catalogues
    config.rs (Sando.toml's constants)  cv.rs
  templates/          a folder for each file of routes/, and cv.typ, the CV's Typst styling
  styles/app.css      Tailwind's input: the site's colours over the web kit's, and the CV
  styles/kit          a link to the web kit's source, made by `mise run kit` (ignored)
  assets/             icons, the logo, robots.txt and the manifest
  locales/            one gettext catalogue per locale
  content/cv.typ      the CV
  fonts/              the fonts Typst typesets the CV with
```

Each page's view is a struct under `#[view]` holding a `Layout` and
dereferencing to it, so the layout's fields are declared once and askama's generated
`self.locale` reaches them through `Deref`.

## i18n

`crates/blit/locales/{locale}/messages.po` are the source of truth. A template passes the
English source text — `__("change language")` — so the English is visible where it's
used rather than behind a key, and that text is the `msgid` a translator reads.
Untranslated messages fall back to `en-GB` rather than rendering blank, so a new
string is live everywhere the moment it's added.

Plurals are written the way gettext writes them — one `msgstr[n]` per form the
language has, which is what makes Poedit and Weblate show one input box per
form:

```po
msgid "# locale"
msgid_plural "# locales"
msgstr[0] "# język"
msgstr[1] "# języki"
msgstr[2] "# języków"
```

Three boxes for Polish, two for French, one for Japanese. Which one a count selects
comes from CLDR rather than from evaluating the `Plural-Forms` expression — but the
header is checked against CLDR both ways, so a catalogue that disagrees fails the
build instead of leaving a slot nobody will translate.

Both halves of it, because the count alone isn't enough. French and English both have
two forms, and French puts zero in the singular where English doesn't; a header with
the right `nplurals` and the wrong expression numbers a translator's boxes one way
while the site selects them another. So the expression is parsed and evaluated
against CLDR for every count up to a thousand, and the build names the smallest one
they differ on.

Adding a locale is a line in `[i18n].locales` in `Sando.toml` and `mise run i18n-sync`, which
writes the catalogue. The build fails while a listed locale has no catalogue, or a
catalogue's locale is not listed. The `Plural-Forms` header it needs is found rather than looked up:
known gettext expressions are offered to CLDR one at a time and the first it confirms
is kept, so what's written has been checked against the same source that decides
which form renders. A language none of them fits is an error rather than a guess.

`mise run i18n-sync` extracts from the templates into every catalogue and reports what's
outstanding. Extraction walks Askama's own AST, so it recognises no template syntax
of its own and can't drift from what Askama accepts. Translations, translator
comments, flags and header metadata all survive a round trip.

Reword a string and its translations follow it. A message that's left the templates
is offered to one that's arrived, and if they're the same sentence with a few words
changed the translation moves across and is flagged `fuzzy` — reworded English is
the same message with a new id, and the alternative is asking 36 languages for a
string they already have. What finds nowhere to go is deleted. Both are named in the
output, because between them they're everything extraction does to a translator's
work. `mise run dev` does not run it, so CI fails (`mise run i18n-check`) when a
change to the templates' messages has not reached the catalogues.

Which leaves `fuzzy` meaning only what a translator meant by it, so `[i18n].fuzzy` in
`Sando.toml` decides what to do with one. This site skips them, as `msgfmt`
does: the merge's own rewordings are the common source of the flag, and serving one
renders a translation of a sentence that no longer exists. Here a msgid is the English
rather than a key like `nav.close`, so skipping costs only what an untranslated string
already costs. `fuzzy = "serve"` shows a drifted translation anyway, on the argument that
most of a sentence in your own language beats all of one in someone else's.

## Assets

Every asset reaches a page through `asset('logo.png')`, which publishes it under a
content hash — `/logo.4d453d58.png` — and records that something wanted it. `dist/`
is built from what was referenced rather than copied wholesale, so a file nothing
points at stops shipping, a name nothing provides fails the build, and a path written
by hand instead of through the helper fails too.

The hashing is what makes the caching correct: nano-web chooses caching by MIME type
alone, so CSS, images and fonts are all served `immutable, max-age=1y`, and a stable
URL is a promise the build cannot keep. `favicon.ico` and `robots.txt` are exceptions
because their URLs are a convention, not ours to choose. `cv.pdf` is one because its
link gets pasted into application forms; nano-web serves a PDF for an hour, not a
year. The font is the last: the web kit names it with a hash in its query, which
renews it as a hashed name would. All four publish unhashed and unconditionally.

The stylesheet and the web app manifest name other assets, so both are rewritten
before their own hash is taken; otherwise the icons would also be fetched
at a second, unhashed URL that is cached just as hard.

The source locale is served at `/` and `/cv`; every other locale is prefixed
(`/fr-FR`, `/fr-FR/cv`). Pages are written as directory indexes — nano-web resolves
`/cv` to `/cv/index.html`, so URLs stay extensionless without a redirect.

## Commands

| Command             | Notes                                              |
| ------------------- | -------------------------------------------------- |
| `mise run dev`          | `sdo dev`: changes shown in the open page, on :3000 |
| `mise run build`        | `sdo build`: the site into `dist/`                 |
| `mise run check`        | Clippy, rustfmt, tests, actionlint, changelog      |
| `mise run ci`           | Everything CI checks: `check`, `audit`, `build`    |
| `mise run docker:build` | Build the site, then the container image           |
| `mise run i18n-sync`    | Sync locale catalogues against the source          |
| `mise run clean`        | Drop `dist/` and `target/`                         |

`mise tasks` shows the rest.

## The CV

`crates/blit/content/cv.typ` is the whole CV. Edit it and `mise run build` writes both `/cv` and
`/cv.pdf` from it. `crates/blit/src/cv.rs` compiles it twice in-process: as pages for a
tagged PDF/UA-1 document in one column, so an applicant tracking system reads it in
order, and as HTML whose `<body>` becomes the page's article. One source means the
two cannot drift apart.

The content says what each piece is and `crates/blit/templates/cv.typ` decides how it looks,
branching on `target()`:

- `cv.with(..)` takes the name, title and contact details, which become the
  masthead: beside a logo sized to match on paper, plain on the page.
- `=` is a section. `job(..)` is a role, taking its dates as data (`from: 2025,
  to: none` reads "2025–Present") and its key skills as an array. A role given a
  `label` can be linked to, so the Selected Work leads jump to the role they
  summarise in both the PDF and the page.
- `project(..)` is an open source entry; `stars: 240` reads "240+★" on the page and
  "240+ stars" on paper, where Geist Mono has no star.
- Skills are a terms list, and the PDF's keywords come from the same arrays.
- On paper a role and a list item each stay on one page, and a section starts only
  where its opening fits under the title, so an edit cannot strand a heading at the
  foot of a page. A role longer than a page breaks between its list items instead,
  with its title still beside the first.

Any warning from either compile fails the build, because each one is content that
one target dropped or set wrongly: an element HTML export ignores, a font that
isn't there. Typst's notice that HTML export is experimental is the one exception.
The page's article must also carry no inline style, embedded file or inline SVG,
since these would bypass the stylesheet or the asset pipeline, or draw text that
can't be selected.

The world is rooted at `crates/blit/` and reads no system fonts and no packages, so the CLI
and an editor preview compile exactly what the build does:

```sh
typst compile --root crates/blit --font-path crates/blit/fonts --ignore-system-fonts crates/blit/content/cv.typ
```

For tinymist, set `tinymist.rootPath` to `crates/blit`, `tinymist.fontPaths` to
`["crates/blit/fonts"]` and `tinymist.systemFonts` to `false`. Anything written with `html.*`
sits behind `target()`, so the paged preview needs no HTML feature enabled.

## Adding things

A **string**: write it in a template as `__("the english text")`, then run
`mise run i18n-sync`. A **page**: under `mise run dev`, add an
empty `src/routes/<name>.rs`, which `sdo` fills in and routes. Give its view a
`layout: Layout` with a `Deref` to it, as `cv.rs` has, and its template
`{% extends "__root/layout.html" %}`, and add `/{locale}/<name>` to `Sando.toml`'s
entries. An **asset**: drop it
in `crates/blit/assets/` and reference it with `asset("name.ext")`.

## Deployment

A container image on k3s on a Hetzner VPS, behind Traefik terminating Let's Encrypt
over DNS-01; Cloudflare serves DNS only. The cluster and this deployment are one Pulumi
program in [jaritanet](https://github.com/radiosilence/jaritanet). `dist/` is layered
onto [nano-web](https://github.com/radiosilence/nano-web), and the deployment pins
`sha-<short>`, which CD writes once `Checks` has passed and then asks jaritanet to pick
up.

The published tag is a manifest list for `linux/amd64` and `linux/arm64`, built in one
pass — the image is a `COPY` onto a base that already covers both, so there is nothing
to emulate. A local `mise run docker:build` loads the host's architecture only, since
`--load` takes a single image rather than a list.

GitHub Actions supplies the environment — a checkout, the mise toolchain, registry
credentials and a build cache — and decides what runs. Each step is a mise
task, so the same pipeline runs on a laptop:

```bash
mise run -j 1 lint ::: fmt:check ::: test ::: i18n-check  # what the Rust job runs
mise run changelog:check                   # what the Changelog job runs
mise run build                             # what the Site job runs
mise run docker:image                      # what the Container image job builds from dist/
mise run docker:promote                    # what CD tags once Checks has passed
mise run deploy-update                     # asks prod to pick the build up
```

Anything a runner has and a laptop doesn't arrives as environment rather than as
workflow logic: `CI` selects an optimised build over the fast debug one the watch loop
wants, `CACHE_FROM`/`CACHE_TO` select a shared buildx cache over the local one, and
`GH_TOKEN` authorises asking the deployment repository to update. Unset, each falls
back to the local equivalent.

### CI/CD

`.github/workflows/ci-cd.yml` is one run in two halves. Its first job, `changes`,
diffs the change (a pull request against its base, a push against the last main
commit whose run passed) and sets one flag per domain:

| Domain   | Paths | Job |
| -------- | ----- | --- |
| `rust`   | in `crates/blit/`, the `src/`, `templates/`, `content/`, `fonts/`, `locales/`, `assets/` and `Cargo.toml`, which the server tests load; `Cargo.*`, `mise-tasks/`, `mise.toml` | Rust |
| `site`   | the above and the rest of `crates/` | Site |
| `docker` | `Dockerfile` and anything in `site` | Container image |
| `deps`   | `Cargo.*`, `crates/*/Cargo.toml`, `deny.toml`, `mise-tasks/`, `mise.toml` | Audit |

A pull request is for review and runs only Rust, Changelog and the workflow lint; the site, the
image and the audit run on main, and nothing deploys until they pass.

Markdown outside `crates/blit/content/` is documentation and counts for nothing; a change under
`.github/` and a manual run count for everything. A job whose domain is untouched is
skipped, and a skipped job is a pass: the one required status is `Checks`, which fails
only when a job it needs failed or was cancelled. Changelog runs for every change. To
add a domain, add an output and a `touches` line to `changes`, gate the job on it with
`if:`, and add the job to `Checks`'s `needs`.

Advisories are published against code that has not changed, so `audit.yml`, which
`ci-cd.yml` calls for `deps`, also runs `mise run audit` against main weekly. Its ignores
are in `deny.toml`.

On main the container job pushes `ghcr.io/radiosilence/blit:<full sha>` alongside the
other checks; nothing deploys that tag. Once `Checks` passes, CD retags it as
`sha-<short>`, which jaritanet pins, and `latest`, then asks jaritanet to update.
