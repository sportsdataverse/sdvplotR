# CLAUDE.md – sdvplotR Development Guide

## Package Overview

`sdvplotR` plots team logos, wordmarks, player headshots and team colors
for the 80 leagues of the SportsDataverse team index
([`sdv_leagues()`](https://sdvplotR.sportsdataverse.org/reference/sdv_leagues.md))
in ggplot2, gt, reactable, plotly, ggiraph and leaflet, and draws 59
team-styled playing surfaces through sportyR. It is the multi-league
successor to `nflplotR` / `cfbplotR` / `nbaplotR` / `mlbplotR`, built on
`ggpath`, with one `league` argument on every function instead of one
package per league.

- **Version**: 0.3.0.9000 (`DESCRIPTION`), development after 0.3.0, the
  first CRAN submission (earlier r-universe builds were all numbered
  0.1.0)
- **R**: \>= 4.1; `ggplot2 (>= 4.0.0)`, `ggpath (>= 1.1.0)`,
  `gt (>= 0.10.0)`
- **License**: MIT; **Branch**: `main`
- **Docs**: <https://sdvplotR.sportsdataverse.org> (pkgdown, deployed to
  `gh-pages` by `.github/workflows/pkgdown.yaml`)
- **Development toolchain**: R \>= 4.6 with roxygen2 8.1.0
  (`Config/roxygen2/version`); users need only the R \>= 4.1 that
  `Depends` sets.

## Architecture

    team id / name / code (any of 25 id systems, or id_system = "auto")
       -> resolve_ids()                 (R/resolve.R; behind sdv_resolve() and every helper)
       -> mark_url() -> select_mark()   (logo / wordmark by variant + season, from index_marks())
          headshot_from_id()            (player ids; id_system "espn" | "gsis" | "league" | a provider)
       -> image URL (the sdv-assets archive's content-addressed copy)
       -> ggpath renders:  GeomFromPath$draw_panel()  (geoms)
                           element_path S7 object     (theme elements)
          gt / reactable helpers emit <img> tags or inline CSS

- Team data comes from two shared artifacts, not from anything built
  here: sdvplot’s **team index** (teams + aliases; the same index
  sdvplot and the JS packages read) and the **sdv-assets logo manifest**
  (every archived mark, by team, variant and season). `R/index.R`
  fetches both from the SportsDataverse CDN and caches them on disk for
  a day (`tools::R_user_dir("sdvplotR", "cache")`); teams and aliases
  always load as one unit at one version. Nothing else in the package
  touches the network or the snapshot for team data: everything reads
  `index_teams()`, `index_aliases()` and `index_marks()`.
  [`sdv_versions()`](https://sdvplotR.sportsdataverse.org/reference/sdv_versions.md)
  reports what is loaded;
  [`sdv_clear_cache()`](https://sdvplotR.sportsdataverse.org/reference/sdv_clear_cache.md)
  drops it.

- `R/sysdata.rda` holds the offline / CRAN fallback (`snapshot_teams`,
  `snapshot_aliases`, `snapshot_marks`, `snapshot_meta`, plus the fold
  tables `fold_from` / `fold_to` and `fold_multi_from` /
  `fold_multi_to`, Python’s NFKD + casefold per character for
  `norm_value()`, and `combining_marks`, the PCRE class of every
  character it drops outright), used when
  `options(sdvplotR.offline = TRUE)` or the CDN read fails. Rebuild it
  with `data-raw/export_index.py`, then
  `Rscript data-raw/build_index_snapshot.R` from the package root. The
  export reads the sibling `../sdvplot` checkout, refuses one with
  uncommitted `src/` changes, and records its commit in
  `data-raw/sdvplot_commit.txt`; commit that file with the snapshot.
  **Never hand-edit the `.rda`.**

- Conferences and leagues are rows in the index too (`non_team_programs`
  in `R/resolve.R`);
  [`sdv_teams()`](https://sdvplotR.sportsdataverse.org/reference/sdv_teams.md)
  and
  [`sdv_team_colors()`](https://sdvplotR.sportsdataverse.org/reference/sdv_team_colors.md)
  list them only with `include_conferences = TRUE`, because users filter
  and loop over those frames as teams. A team’s code wins over a
  conference’s (cfb’s `"MAC"` is Macalester).

- [`sdv_resolve()`](https://sdvplotR.sportsdataverse.org/reference/sdv_resolve.md)
  turns team identifiers into canonical ids using `season` for codes
  reused across eras;
  [`sdv_suggest()`](https://sdvplotR.sportsdataverse.org/reference/sdv_suggest.md)
  proposes candidates for a value that doesn’t resolve. Helpers that
  take a team take `league` and `id_system`; those that draw marks or
  colours also take `season`; `strict` raises instead of warning on an
  unresolved value. See NEWS.md (0.3.0) for exactly which helpers take
  which.

- Leagues come only from the index: a new league (as the 21
  international basketball and European hockey leagues of index
  `4ce85fb64837` and the ten of `c2040e5f2334` did) lands in sdvplot’s
  index first, then here as a snapshot PR (`data-raw/export_index.py`,
  `build_index_snapshot.R`), with no R code change. Those 31 leagues
  carry only the `team_id` (each league’s own source id: EuroLeague club
  codes, DataCore UUIDs for `nbl_au` / `wnbl`, StatNet codes for `shl`)
  and `name` id systems (plus the archive’s `mark` keys). When leagues
  or id systems change, update `vignettes/leagues-and-identifiers.Rmd`
  (its id-system table is generated, its `team_id` table is not), the
  README league families, and every hard-coded league count
  (`grep -rn "80 leagues"`: README.Rmd, DESCRIPTION, `_pkgdown.yml`,
  getting-started.Rmd, leagues-and-identifiers.Rmd, cran-comments.md,
  this file and `.github/copilot-instructions.md`). User-facing fixes
  for a value that does not resolve, a missing image or stale data go in
  `vignettes/troubleshooting.Rmd`.

- NFL headshots follow nflplotR: `load_headshot_map()` reads
  `headshot_gsis_map.rds` from this repo’s `sdvplotr_infrastructure`
  pre-release (never “Latest”, so `@*release` installs are unaffected)
  through the internal `read_rds_url()` (`R/utils.R`), cached for the
  session. A failed read (empty map) is not cached, so the next call
  retries, and
  [`sdv_clear_cache()`](https://sdvplotR.sportsdataverse.org/reference/sdv_clear_cache.md)
  drops the cached map. `data-raw/update_headshot_gsis_map.R` builds it
  from
  [`nflreadr::load_rosters()`](https://nflreadr.nflverse.com/reference/load_rosters.html)
  1999 onward (one file per season; a combined map at each player’s
  latest season with an NFL.com image, else their latest row;
  `nfl_player_id_crosswalk.rds/csv`), checks everything, then uploads;
  `.github/workflows/update-headshot-map.yaml` reruns the current season
  weekly. NFL.com image ids are opaque (not the GSIS digits).
  Divergences from nflplotR: URLs use the sized `t_headshot_desktop`
  transform (nflplotR the full-size image) plus `.png` as nflplotR does
  (gridtext needs it); unknown GSIS ids resolve to NA so each helper
  falls back as for every sport (nflplotR draws a silhouette); players
  with no NFL.com image use their ESPN headshot. Headshot helpers read
  ESPN athlete ids in every league by default; NFL GSIS ids need
  `id_system = "gsis"` (nflverse’s numeric id systems collide with ESPN
  ids, so the two are never guessed between). Offline, the map is empty
  and NFL ids resolve to NA; tests mock `load_headshot_map()`
  (`tests/testthat/helper-headshots.R`).

- Other ID systems go through `id_system` on every headshot helper
  (`check_id_system()` validates it, `headshot_from_id()` resolves it).
  `"espn"` (the default) takes ESPN athlete ids for any league; `"gsis"`
  nflverse NFL ids; `"league"` builds the league CDN URL from
  `league_headshot_url` (NBA / WNBA Stats `PERSON_ID`, MLBAM, NHL API
  id, as hoopR, wehoop, mlbplotR and the NHL API build them; the NHL’s
  `mugs/nhl/latest` path needs no season or team). Those CDNs are keyed
  by the league id, so no map is needed; they serve a silhouette for
  unknown ids, and cdn.nba.com / cdn.wnba.com return 403 to datacenter
  IPs (the droplet, likely CI), so tests assert URLs only. College
  sports have no league option. Provider player ids (`"fox"`, `"yahoo"`,
  `"cbs"`, `"kenpom"`, `"ncaa"`, `"nba_stats"`, `"wnba_stats"`;
  `player_alias_sources` by league) map to ESPN athletes through
  `load_player_alias_map()`: one `player_aliases_<league>_<source>.rds`
  per pair on `sdvplotr_infrastructure`, built from sdv-reference-data’s
  `{league}_player_aliases` by `data-raw/update_player_alias_maps.R`,
  read and cached like the gsis map; tests mock it
  (`helper-headshots.R`). ID systems can’t be told apart by shape, so
  never guess.

- When nflverse / nflplotR already does something (data, headshots,
  caching), follow their approach and document any divergence.

- Canonical keys: nflverse abbreviations for the NFL (`LA`, `LV`,
  `WAS`), ESPN abbreviations everywhere else (`GS`, `NY`, `UTAH`, `ATH`,
  `CON`). Aliases from other providers and relocated franchises’ codes
  are rows of the team index (`index_aliases()`, `snapshot_aliases`);
  fix them upstream in the index, not here.

- Wordmarks exist where the logo manifest has them (the NFL, MLB, MiLB,
  the PHF and, from cfbplotR’s archived set, college football in the
  bundled snapshot). Teams without one resolve to `NA` and the helpers
  fall back gracefully.

- **gtUtils port**: the generic `gt` table toolkit (themes, legends, cut
  lines, save/crop helpers; `R/gt_*.R` other than `gt_sdv.R`,
  `R/utils-*.R`, `R/data.R`, `data/theme_bg.rda`) is copied from Andrew
  Weatherman’s [gtUtils](https://github.com/andreweatherman/gtUtils)
  v1.0.0 (MIT). These functions work on any table, so they take no
  `league` argument and skip the team resolver. The port has been
  restyled (styler, `|>`, lintr), so sync upstream changes by diffing
  gtUtils against commit `619c64a` (the v1.0.0 the port was taken from;
  upstream has no tags) and applying the hunks, never by copying files
  over; keep `"sdvplotR"` in the namespace string in
  [`gt_theme_preview()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_preview.md).
  `theme_bg` is built by `data-raw/theme_bg.R`; rerun it after adding or
  recoloring a theme.

- **SportsDataverse themes**:
  [`gt_theme_sdv()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_sdv.md)
  /
  [`gt_theme_sdv_team()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_sdv_team.md)
  (`R/gt_theme_sdv.R`) share `.sdv_theme_build()`; a palette list
  decides the look. Their `man/figures` previews, and
  [`gt_theme_tier()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_tier.md)’s,
  come from `data-raw/theme_previews.R` (real 2023 NFL data, saved with
  [`gt_save_crop()`](https://sdvplotR.sportsdataverse.org/reference/gt_save_crop.md));
  rerun it after changing any of those themes. Help-page figures ship in
  the package, so they show no team logos or headshots.

## Golden rules

1.  **Delegate rendering to ggpath.** Geoms set `data$path` then call
    `ggpath::GeomFromPath$draw_panel()`.
2.  **[`ggpath::element_path`](https://mrcaseb.github.io/ggpath/reference/element_path.html)
    is S7.**
    [`element_sdv_logo()`](https://sdvplotR.sportsdataverse.org/reference/element_sdv.md)
    / `_wordmark()` / `_headshot()` are S7 subclasses of it
    (`R/theme_elements.R`) that also carry ggplot2’s S3 classes
    `"element_text"` / `"element"`: ggplot2 4 lets a parent
    (`axis.text.x`) replace a plain child a complete theme sets
    (`theme_minimal()`’s `axis.text.x.bottom`) only for such a subclass.
    Their `element_grob()` methods map the labels to URLs and call
    [`NextMethod()`](https://rdrr.io/r/base/UseMethod.html). Never
    re-class a plain list as `element_path`.
3.  **One resolver path.** All team lookups go through `resolve_ids()`
    so aliases, id systems and season-reused codes apply everywhere
    (geoms, elements, gt, reactable). Don’t add per-function cleaning.
4.  Never hand-edit `NAMESPACE`, `man/`, `README.md` (edit `README.Rmd`)
    or `R/sysdata.rda`.
5.  Tests are offline: assert on resolved URLs / HTML. Anything that
    renders an image uses `skip_on_cran()` + `skip_if_offline()`.
6.  No AI co-author trailers on commits.

## Build & check

``` r

devtools::document()
devtools::test()
devtools::check(args = "--as-cran")   # must be 0 / 0 / 0
pkgdown::check_pkgdown(); pkgdown::build_site()
devtools::build_readme()
```

A check NOTE “Found the following files/directories: ‘’NULL’’” is not
this package. R CMD check starts R with `R_LIBS_USER='NULL'`, and on
Windows the quotes reach R. An R installed by rig 0.8.1 (the local R
4.6.1) has a `## rig R_LIBS_USER` block in `library/base/R/Rprofile`
that skips only an unquoted `NULL`, so it runs `dir.create("'NULL'")` in
the check directory as the examples start. R without that block (the
local R 4.6.0, CRAN, GitHub Actions) gives no such NOTE.

`python data-raw/export_index.py` then
`Rscript data-raw/build_index_snapshot.R` refresh the offline team-data
snapshot; `Rscript data-raw/hex_logo.R` regenerates
`man/figures/logo.png`. It and `data-raw/theme_previews.R` end by
sourcing `data-raw/shrink_figures.R`, which stores `man/figures` as
palette PNGs at most 1000 px wide to keep the installed size under 5 MB;
run it after adding or replacing any other figure there.

## CRAN packaging notes

- The package ships no vignettes. Every article is a pkgdown-only
  article in `vignettes/<slug>.Rmd` (named `<slug>` in `_pkgdown.yml`,
  published at `articles/<slug>.html`), with its fixtures and images
  beside it in `vignettes/fixtures/` and `vignettes/images/`, as in
  cfbfastR. `.Rbuildignore` drops the whole `^vignettes$` directory, and
  DESCRIPTION has no `VignetteBuilder` (and no knitr / rmarkdown), so R
  CMD check and CRAN never build them. Front matter follows the
  SportsDataverse vignette template: `title`, `description`, `author`
  (Saiem Gilani with the X and GitHub follow badges), `opengraph` (the
  image is the article’s gallery picture, else the site’s social card,
  `pkgdown/assets/sdvplotR-social-card.png`;
  `twitter: site "@SportsDataverse", card summary_large_image, creator "@saiemgilani"`)
  and `output: html_document`, never a `vignette:` block. Every article
  ends with **Our Authors**, **Citation** and **Related SportsDataverse
  packages** sections; copy them from an existing article. They need the
  companion packages listed under `Config/Needs/website`; build one with
  `pkgdown::build_article("<slug>")`. Paths inside an article are
  relative to `vignettes/` (the repo root is `../`).
- Examples that download images are wrapped in `\donttest{}`. Never use
  `\dontrun{}`: examples that save images through a headless Chrome put
  their code inside
  `\donttest{ if (interactive() && <webshot2 + Chrome available>) { ... } }`
  (see `R/gt_save_crop.R`; not `@examplesIf`, whose FALSE condition
  pkgdown reports as a warning on every build) and write to
  [`tempfile()`](https://rdrr.io/r/base/tempfile.html) /
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html), never to the
  working directory.
  [`interactive()`](https://rdrr.io/r/base/interactive.html) is
  required: chromote starts Chrome through processx’s supervisor, whose
  fifo connections stay open for the session, and R CMD check’s
  `cleanEx()` then fails with “connections left open”.
- `\figure{}` options use `style="width:100\%"`, not `width=100\%`;
  checkRd wants width/height attributes in pixels.
- `Suggests` holds only what exported functions or tests call (chromote,
  ggiraph, ggsoccer, ggtext, gridtext, leaflet, paletteer, plotly,
  reactable, rstudioapi, rsvg, sportyR, testthat, webshot2, withr), each
  behind
  [`rlang::check_installed()`](https://rlang.r-lib.org/reference/is_installed.html)
  or [`requireNamespace()`](https://rdrr.io/r/base/ns-load.html);
  companion data packages are website / development needs, not package
  dependencies.
- [`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
  calls ‘sportyR’ (GPL-3) through its exported functions only
  (`get_surface_dimensions()`, the `geom_*()` functions,
  `convert_units()`, `rotate_coords()`), after
  `rlang::check_installed("sportyR", version = "2.4.5")`; `Suggests`
  carries the same `sportyR (>= 2.4.5)` floor. sdvplotR is MIT: never
  copy, vendor or translate sportyR source.

## Formatting

- Run `styler` only on files a change adds. styler 1.11 rewrites this
  repo’s double-indent function signatures
  (`f <- function(\n arg,\n arg) {`) in existing files, which turns a
  small fix into a diff across every signature; lintr’s
  indentation_linter also disagrees with that style. To apply styler’s
  other fixes across the package (as on 2026-10-12), style a copy of
  `R/` and `tests/` and keep every hunk except the whitespace-only ones,
  which are the signature re-indents.
- `lintr::lint_package()` is at 0. Roxygen lines that cannot wrap
  (markdown table rows, `\figure{}` macros) sit inside
  `# nolint start: line_length_linter.` / `# nolint end` placed outside
  the `#'` block.

## Commit convention

Conventional Commits: `feat(geom):`, `fix(gt):`, `data(nhl):`, `docs:`,
`test:`, `chore:`, `ci:`.
