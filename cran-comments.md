## Resubmission

This is a resubmission. The pre-test of the first submission (2026-11-30)
gave two NOTEs, which are fixed:

* Possibly misspelled words in DESCRIPTION ("SportsDataverse", "wordmarks",
  "headshots"): the project name is now in single quotes, and the two
  words are written as "word marks" and "head shots".
* Detritus in the temp directory ('calibre-*' on Debian), from examples
  opening a web browser in a non-interactive session. The examples of
  `gt_grid()`, `gt_spotlight()`, `gt_stack_tables()` and
  `gt_theme_preview()` printed an `htmltools::browsable()` object, which
  sends the page to the browser. They now store the result and print it
  only in an interactive session or a 'pkgdown' site build (which sets
  `IN_PKGDOWN=true`). Running every example (`\donttest{}` included) with
  the browser option replaced by a logger, no example calls the browser
  any more; before the fix those four did. In an Ubuntu R-devel
  `R CMD check --as-cran` with `R_BROWSER` set to a stand-in that leaves a
  'calibre-*' folder in the temp directory, the first submission gave the
  detritus NOTE and the fixed examples gave `Status: OK` (the run used the
  `if (interactive())` form; `IN_PKGDOWN` is not set there, so the final
  form behaves the same). No other code changed.

## Release summary

This is the first CRAN submission of sdvplotR (version 0.3.0), a plotting
package for sports team logos, word marks, player head shots and team colors
across 70 leagues in 'ggplot2', 'gt' and 'reactable', and in 'plotly',
'ggiraph' and 'leaflet'. It is built on 'ggpath' (CRAN) and follows the
conventions of 'nflplotR' (CRAN). Earlier development builds, numbered 0.1.0,
were published only on r-universe.

## Test environments

* local: Windows 10 x64, R 4.6.0 (ucrt) with ggplot2 4.0.3, S7 0.2.2 and
  sportyR 2.4.5, with an empty user `.Renviron` and NOT_CRAN unset. On
  2026-11-30, `R CMD check --as-cran --run-donttest --timings` on the
  resubmitted tarball (built from a clean `git archive` of 0df63015, whose
  package files are those of the uploaded commit): Status: 1 NOTE (new
  submission; see below); the detritus check is OK. The examples,
  `\donttest{}` included, ran in 72 seconds; the slowest was
  `element_sdv()` at 2.4 seconds elapsed, and none opens a browser. The PDF
  and HTML manuals build. Tests: 0 failures, 31 skips, 133 passes. They
  report 1 warning, "package 'ggplot2' was built under R version 4.6.1",
  from `library(ggplot2)` in a test file: that machine's
  library is shared with R 4.6.1, so it is not raised by the package.
  This check replaces the earlier local checks of 2026-11-25 and
  2026-11-26, on and before 40437009.
* GitHub Actions (R-CMD-check workflow), commit 40437009: push run
  45771589234 (ubuntu-latest and macos-latest, R release) and weekly run
  46070673166 (also windows-latest R release and ubuntu-latest R-devel): all
  jobs passed. Commit eacfbe78 (below): push run 46348646373, ubuntu-latest
  and macos-latest (R release), Status: OK, tests 0 failures, 0 warnings,
  2,796 passes.
* R-hub v2 (R-devel), commit eacfbe78, run 46417641278 (2026-11-30): linux,
  windows, macos (x86_64) and macos-arm64: Status: OK. The tests run there
  with `NOT_CRAN=true`: 0 failures, 0 warnings, 2,796 passes (2,794 on
  Windows, with one more skip). eacfbe78 includes every change described
  below; the uploaded commit differs from it only in this file and in the
  resubmission fixes (the DESCRIPTION wording and four examples).
* win-builder: not used (it could not be reached on 2026-11-24 or
  2026-11-25).

The uploaded commit differs from 40437009 in package files only by one word
in NEWS.md ("18 id systems" corrected to 25) and one sentence of help text in
`?sdv_court_coords` and its roxygen comment in `R/court_coords.R`
(`nba_shotchartdetail()` now written as `hoopR::nba_shotchartdetail()`, plain
code text, not a link), by the resubmission fixes (the DESCRIPTION wording
and four examples, see Resubmission), and by two test changes. One test in
`tests/testthat/test-resolve.R` resolved three Yahoo ids under "cfb" and
checked only the first; it now also checks that the other two are `NA` and
that the expected "did not resolve" warning is given, so the test run
reports no warnings. The 'sportyR' tests in `test-surface.R` and
`test-soccer.R` now skip unless 'sportyR' 2.4.5 or later is installed (the
version in Suggests), not only when it is missing. These test changes came
after the GitHub Actions runs on 40437009; the eacfbe78 runs and the
2026-11-30 local check include them. No R code or data changed.

## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.

The incoming check can also report three README URLs as "Forbidden" (HTTP
403): <https://sportsdataverse.r-universe.dev/sdvplotR>,
<https://www.npmjs.com/package/@sportsdataverse/sdvplot> and
<https://www.npmjs.com/package/@sportsdataverse/sdvtables>. These sites
answer 403 to automated clients. All three open in a web browser. The
local checks of 2026-11-30 instead listed one or two github.com file links
(a different one each run) with HTTP 503; each file exists and its URL
answered 200 right after the check. The CRAN pre-test reported no URL
problem.

The installed size is about 3.5 Mb (help 1.5 Mb, R 1.5 Mb, extdata 0.35 Mb).
The tarball is 2.2 Mb.

## Reverse dependencies

There are none: this is a new package (checked against CRAN on 2026-11-29).

## Notes for the CRAN team

* The package reads the SportsDataverse CDN at runtime for its team index
  and logo manifest, and caches them under `tools::R_user_dir()` for a day,
  keeping only the current version. Under `R CMD check`, on CRAN
  and with `options(sdvplotR.offline = TRUE)`, it uses the copy bundled in
  the package instead and writes nothing outside `tempdir()`. When the CDN
  cannot be reached it falls back to the same bundled copy.
* Team logos and player headshots are fetched at plot time from the
  SportsDataverse logo archive and the league CDNs through 'ggpath' and
  cached for the session. The images in `man/figures` are the package logo
  and the table-theme previews used in the help pages. The previews show no
  team logos or headshots; the package logo shows muted team logos behind the
  package name, as the logo of 'nflplotR' (CRAN) does. Examples that
  download images are wrapped in `\donttest{}` (as 'nflplotR' and 'ggpath'
  do); they pass under `--run-donttest` (all examples, 57 seconds locally).
  Examples that save images through a headless Chrome run only in
  interactive sessions.
* 'sportyR' (>= 2.4.5, CRAN) is in Suggests: `sdv_surface()` checks for it
  with `rlang::check_installed()` and calls only its exported functions.
* Most test files need network access, headless Chrome or image rendering,
  so they start with `skip_on_cran()`. Most tests in `test-cfbplotr-coverage.R`
  and `test-cfbplotr-parity.R` run on CRAN and read only the bundled index;
  the few that write images, render a 'gt' table or read the network skip on
  CRAN.
* Rendering a 'gt' table compiles its CSS through 'sass', which caches it
  under `tools::R_user_dir("sass", "cache")`. During a CRAN check the package
  turns that cache off (unless the user has set `sass.cache`), so the check
  writes nothing outside its own directory.
* The package ships no vignettes: its long-form documentation is articles on
  the pkgdown site, which need the companion data packages and network
  access.
* There are no published references describing the methods in this package;
  it provides plotting utilities rather than a statistical method.
