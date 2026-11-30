## Release summary

This is the first CRAN submission of sdvplotR (version 0.3.0), a plotting
package for sports team logos, wordmarks, player headshots and team colors
across 70 leagues in 'ggplot2', 'gt' and 'reactable', and in 'plotly',
'ggiraph' and 'leaflet'. It is built on 'ggpath' (CRAN) and follows the
conventions of 'nflplotR' (CRAN). Earlier development builds, numbered 0.1.0,
were published only on r-universe.

## Test environments

* local: Windows 10 x64, R 4.6.0 (ucrt) with ggplot2 4.0.3, S7 0.2.2 and
  sportyR 2.4.5, with an empty user `.Renviron`. On 2026-11-25,
  `R CMD check --as-cran --run-donttest` gave Status: 1 NOTE (new
  submission). The examples, `\donttest{}` included, ran in 57 seconds. The
  full test suite with `NOT_CRAN=true` passed too (2,799 expectations, 0
  failures). sdvplotR#113 then changed documentation only: README.md, a
  NEWS.md paragraph, help text in two R files with their three help pages,
  and two new `sdv_resolve()` examples; no R code or data. On 2026-11-26 the
  same check ran on the tarball built from the sdvplotR#113 branch, whose
  package files are those of commit 40437009, with the remote incoming
  checks off (so without the new-submission NOTE): 0 errors, 0 warnings and
  one NOTE for example timing under machine load (`gt_grid()` at 5.7 seconds
  elapsed, 2.8 seconds CPU).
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
  below and differs from the uploaded commit only in this file.
* win-builder: not used (it could not be reached on 2026-11-24 or
  2026-11-25).

The uploaded commit differs from 40437009 in package files only by one word
in NEWS.md ("18 id systems" corrected to 25) and one sentence of help text in
`?sdv_court_coords` and its roxygen comment in `R/court_coords.R`
(`nba_shotchartdetail()` now written as `hoopR::nba_shotchartdetail()`, plain
code text, not a link), and by two test changes. One test in
`tests/testthat/test-resolve.R` resolved three Yahoo ids under "cfb" and
checked only the first; it now also checks that the other two are `NA` and
that the expected "did not resolve" warning is given, so the test run
reports no warnings. The 'sportyR' tests in `test-surface.R` and
`test-soccer.R` now skip unless 'sportyR' 2.4.5 or later is installed (the
version in Suggests), not only when it is missing. These test changes came
after the local check and the GitHub Actions runs on 40437009; the
eacfbe78 runs include them. No R code, data or example changed. Local
`R CMD check --as-cran` (R 4.6.0) will be re-run on the uploaded commit
before upload.

## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.

The incoming check can also report three README URLs as "Forbidden" (HTTP
403): <https://sportsdataverse.r-universe.dev/sdvplotR>,
<https://www.npmjs.com/package/@sportsdataverse/sdvplot> and
<https://www.npmjs.com/package/@sportsdataverse/sdvtables>. These sites
answer 403 to automated clients. All three open in a web browser.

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
