# Changelog

## sdvplotR (development version)

- The bundled team index (`0d431e68f6f8`, team data as of 2026-12-23)
  covers 94 leagues. Fourteen are new from ESPN, with 932 teams, their
  logos and colors: `"pll"` and `"nll"` (lacrosse), `"afl"` (Australian
  football), `"nrl"` (rugby league), `"rugby"` (rugby union, clubs and
  countries), `"tgl"` and `"wtgl"` (indoor golf), and the college
  leagues `"ncaa_mlacrosse"`, `"ncaa_wlacrosse"`, `"ncaa_mvolleyball"`,
  `"ncaa_wvolleyball"`, `"ncaa_fieldhockey"`, `"ncaa_mwaterpolo"` and
  `"ncaa_wwaterpolo"`. Ten international leagues (`"tpbl"`, `"cba"`,
  `"plg"`, `"nl"`, `"sihf"`, `"liiga"`, `"del"`, `"icehl"`, `"eihl"`,
  `"metal"`) add 127 teams with their logos and colors. Existing leagues
  gain new teams, names and colors; the former names and codes still
  resolve. Ten college names that ESPN misspells are corrected
  (“Massachusetts Minutewomen”, “Xavier Musketeers”, “Franklin Pierce”);
  the old spellings still resolve.
- Teams resolve by the names people and older data use. “Los Angeles
  Clippers”, “LA Lakers” and “NY Giants” draw the team’s logo, and so do
  more than 70 former names of today’s NFL, NBA, WNBA, MLB and NHL
  franchises: “Seattle SuperSonics”, “Oakland Athletics” and “Arizona
  Coyotes” go to the team their old codes already went to. “Washington
  Senators”, once the Twins and later the Rangers, resolves to neither.
- [`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
  takes a team for `"pll"`, `"nll"`, `"ncaa_mlacrosse"` and
  `"ncaa_wlacrosse"`, and `center_logo = TRUE` draws its logo at
  midfield. They drew only the plain field before.
- Headshots for golf, tennis, MMA, racing and F1 by ESPN athlete id:
  `sdv_headshot_url(9478, "golf")`, and every headshot helper with
  `league = "golf"`, `"tennis"`, `"mma"`, `"racing"` or `"f1"`. The
  individual sports are headshot leagues only, each covering every tour,
  promotion or series ESPN has: they have no teams, so
  [`sdv_leagues()`](https://sdvplotR.sportsdataverse.org/reference/sdv_leagues.md)
  does not list them (F1 excepted). F1, NASCAR and IndyCar drivers share
  one ESPN id space.
- `id_system = "auto"` no longer reads stats.ncaa.org ids, as sdvplot no
  longer does. ESPN uses many of the same numbers for schools outside
  the index, so `"auto"` returned another school:
  `sdv_resolve("513", "mbb")` was Notre Dame (its NCAA id) when 513 is
  Dakota Wesleyan at ESPN. Pass `id_system = "ncaa"` for NCAA ids; the
  warning for a value that does not resolve says so when the value is
  one. A data column of NCAA ids no longer matches
  [`scale_color_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md)
  and
  [`scale_fill_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md):
  resolve it to team ids first.
- The International Basketball and European Hockey articles each end
  with a recipe that answers a real question from past seasons: whether
  a good EuroLeague start is real, and when a top-six place in the SHL
  is safe.
- New article for sports that have players and no teams: *Golf, Tennis,
  UFC and NASCAR Visualizations*, with player photos for each and a
  recipe on how safe a 54-hole golf lead is.
- New article for the 14 newest leagues: *Lacrosse, Footy, Rugby and
  Volleyball Visualizations*, with a recipe on what home ground is worth
  in the AFL and NRL, and when it is worth nothing.
- New articles for three subjects that had none: *Formula 1*, *CFL* and
  *Junior Hockey Visualizations*. Each ends with a recipe: whether a
  circuit decides how much qualifying matters, whether a CFL lead is
  less safe than an NFL one, and what a second game in two nights costs.
- Every league in the index is now drawn in at least one article (65 of
  94 were). *International Basketball* gains 18 leagues and a recipe on
  which league is the most balanced, and *European Hockey* eight. Three
  articles are new, each with a recipe: *Women’s, Minor-League and
  College Hockey* (how much of an AHL season carries over), *Spring
  Football, the Minors and College Diamonds* (whether baseball’s run
  rule works in softball) and *Cricket and National Teams* (how many
  runs are enough in a T20).
- The README installs sdvplotR from CRAN.
- Round headshots: `geom_sdv_headshots(clip = "circle")` clips each
  photo to a circle whose diameter is `height`, framed as sdvplot-js
  frames it. Map `fill` to the team, with
  [`scale_fill_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md),
  for a tint behind the photo and a ring (`ring_width`) in the team’s
  color.
  [`geom_sdv_headshots_interactive()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_logos_interactive.md)
  takes the same arguments, and
  [`gt_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_headshots.md)
  and
  [`reactable_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/reactable_sdv_images.md)
  take `clip = "circle"`.
- **Changed default:**
  [`geom_sdv_bins()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_bins.md),
  [`geom_sdv_bins_interactive()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_bins_interactive.md),
  [`sdv_bins()`](https://sdvplotR.sportsdataverse.org/reference/sdv_bins.md)
  and
  [`sdv_bin_ids()`](https://sdvplotR.sportsdataverse.org/reference/sdv_bins.md)
  now bin into squares (`shape = "square"`), as do the next sdvplot and
  sdvplot-js. Size them with `side`. `radius` on its own used to draw
  hexagons; it now draws squares with the same area as that hexagon, and
  says so once a session. Pass `shape = "hex"` for the hexagons, which
  are unchanged. `equal_area = TRUE` is no longer needed to size squares
  by `radius`.

## sdvplotR 0.3.0

CRAN release: 2026-12-26

First CRAN release. Earlier development builds were published only on
r-universe, every one of them numbered 0.1.0 (no 0.1.0 or 0.2.0 was
released to CRAN or tagged), so this section describes the whole
package.

### What cfbplotR does

The cfbplotR features sdvplotR lacked; every other cfbplotR export
already had a counterpart with `league = "cfb"`:

- [`scale_color_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md),
  [`scale_colour_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md)
  and
  [`scale_fill_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md)
  take `alt_colors`, teams drawn in their other colour (cfbplotR’s
  `alt_colors`).
- [`sdv_teams()`](https://sdvplotR.sportsdataverse.org/reference/sdv_teams.md)
  takes `division`: `"P4"`, `"P5"` and `"G5"` from each college football
  team’s conference in the index, `"FBS"`, `"FCS"`, `"DI"`, `"DII"` and
  `"DIII"` from the index’s new `division` column, and `"Conference"`
  (cfbplotR’s division filter).
  [`sdv_teams()`](https://sdvplotR.sportsdataverse.org/reference/sdv_teams.md)
  has a `division` column; the bundled snapshot carries it, so the
  division filters work offline, and it is `NA` only in an older cached
  index.
- [`sdv_clean_names()`](https://sdvplotR.sportsdataverse.org/reference/sdv_clean_names.md)
  cleans names, abbreviations and ids to one display name per team,
  keeping values that do not resolve unless `keep_non_matches = FALSE`
  (cfbplotR’s `clean_school_names()` and its alias).
- [`sdv_aliases()`](https://sdvplotR.sportsdataverse.org/reference/sdv_aliases.md)
  returns the index’s alias table (cfbplotR’s `team_name_mapping`);
  [`sdv_teams()`](https://sdvplotR.sportsdataverse.org/reference/sdv_teams.md)
  with
  [`sdv_logo_url()`](https://sdvplotR.sportsdataverse.org/reference/sdv_logo_url.md)
  stands in for `logo_ref` (its examples show how).
- [`sdv_add_athlete_id()`](https://sdvplotR.sportsdataverse.org/reference/sdv_add_athlete_id.md)
  adds ESPN athlete ids to a data frame of college football player
  names, matched on name, team and season to cfbfastR-data’s rosters
  (cfbplotR’s `add_athlete_id_col()`). A name that matches more than one
  athlete is left `NA`; offline it warns and returns `NA` ids.
- cfbplotR’s wordmarks, archived in sdv-assets as source
  `"cfbplotr-legacy"`, rank after every other source when a team has
  more than one wordmark. The bundled team index (`abd1a34c1550`) maps
  360 of those 362 college wordmarks, so
  `geom_sdv_wordmarks(league = "cfb")`,
  [`gt_sdv_wordmarks()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_wordmarks.md)
  and
  [`element_sdv_wordmark()`](https://sdvplotR.sportsdataverse.org/reference/element_sdv.md)
  draw most FBS and FCS teams, and it carries the `division` column
  `sdv_teams(division = "FBS")` reads.
- [`sdv_ggpreview()`](https://sdvplotR.sportsdataverse.org/reference/sdv_ggpreview.md)
  previews a plot at the size it will be saved (nflplotR’s and
  cfbplotR’s `ggpreview()`; ‘rstudioapi’ in RStudio, now in `Suggests`).

### Provider ids and unreadable images

- The team index carries Fox, Yahoo, CBS, 247Sports, On3, KenPom and
  Torvik team ids, from sdv-reference-data’s `{league}_team_aliases`
  tables (NFL, college football, NBA, WNBA, men’s and women’s college
  basketball, MLB, NHL). Yahoo ids resolve under `"auto"`
  (`sdv_resolve("ncaaf.t.1", "cfb")`); Fox, CBS, 247Sports and On3
  numbers are other teams’ ESPN ids, so they resolve only with an
  explicit `id_system`: `sdv_resolve("25", "cfb")` is ESPN’s California
  and `sdv_resolve("25", "cfb", id_system = "fox")` is Ohio State.
  KenPom and Torvik team names come before `"name"` under `"auto"`.
- The headshot helpers
  ([`sdv_headshot_url()`](https://sdvplotR.sportsdataverse.org/reference/sdv_headshot_url.md),
  [`geom_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_headshots.md),
  [`gt_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_headshots.md)
  and the rest) take other providers’ player ids: `id_system = "fox"`,
  `"yahoo"`, `"cbs"`, `"kenpom"`, `"ncaa"`, `"nba_stats"` or
  `"wnba_stats"` (by league, as
  [`sdv_headshot_url()`](https://sdvplotR.sportsdataverse.org/reference/sdv_headshot_url.md)
  lists) draw the ESPN headshot of the athlete sdv-reference-data’s
  `{league}_player_aliases` matches the id to. Each league and
  provider’s map is downloaded when first needed and kept for the
  session.
- The team index carries more provider team ids, from the
  sportsdataverse-data crosswalk releases: stats.ncaa.org org (school)
  ids and season team ids as `id_system = "ncaa"` for men’s and women’s
  college basketball and college baseball, org ids for college softball
  (`sdv_resolve(193, "mbb", id_system = "ncaa")` is Duke), and WNBA
  Stats team ids and tricodes as `"nba_api"`
  (`sdv_resolve(1611661319, "wnba", id_system = "nba_api")` is the
  Aces). Under `"auto"` an ESPN id wins over an equal NCAA id, so pass
  `id_system = "ncaa"` for NCAA ids.
- The bundled team index (`abd1a34c1550`) covers 70 leagues: 21 new
  international basketball and European hockey leagues (`"euroleague"`,
  `"acb"`, `"feb"`, `"bbl"`, `"dbbl"`, `"bnxt"`, `"aba"`, `"ibba"`,
  `"kzs"`, `"lkl"`, `"dbl"`, `"vtb"`, `"bleague"`, `"kbl"`, `"wjbl"`,
  `"nbl_au"`, `"wnbl"`, `"shl"`, `"ha"`, `"elh"`, `"magnus"`) add 848
  teams with their logos and logo colors. It also takes
  sdv-reference-data’s 2026-11-25 `{league}_team_aliases`: 238 new Fox,
  Yahoo and Torvik team ids for college football (now back to 2004) and
  men’s and women’s college basketball, most of them Yahoo’s, plus
  season windows on existing ids. It adds KenPom’s 2027 names
  `"LSU New Orleans"` (New Orleans) and `"West Florida"`. It dates
  current NBA, WNBA, NFL, MLB and college basketball marks from Sports
  Reference’s logo history.
  [`sdv_resolve()`](https://sdvplotR.sportsdataverse.org/reference/sdv_resolve.md)
  folds Japanese kana as sdvplot does (a voiced kana compares as its
  base kana), so the B.League and WJBL names resolve alike in R and
  Python.
- The soccer article’s ESPN shot map keeps penalties (`Penalty - Scored`
  / `Penalty - Missed`), and its StatsBomb map notes why a 4-2 final
  shows five goals: the own goal is its own event type (sdvplot#101).
- [`theme_title_image()`](https://sdvplotR.sportsdataverse.org/reference/ggtitle_image.md)
  and the image axis scales
  ([`scale_x_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_axes_sdv.md)
  and the rest) read each image before ‘gridtext’ draws it. An image
  that cannot be read (an unreachable host, offline) is left out with a
  warning, and an axis label falls back to its text, where ‘gridtext’
  used to stop the plot with an error. A failed read is not tried again
  in the session until
  [`sdv_clear_cache()`](https://sdvplotR.sportsdataverse.org/reference/sdv_clear_cache.md).
  SVG paths are passed through unchanged: ‘gridtext’ never reads one,
  and draws it blank.
- The logo manifest is cached gzipped (about 2 MB instead of 18.7 MB in
  `tools::R_user_dir("sdvplotR", "cache")`).

### sportyR 2.4.5 and the CRAN submission

- [`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
  needs ‘sportyR’ 2.4.5 or later, which is on CRAN
  (`install.packages("sportyR")`); `Suggests` declares the floor and
  [`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
  checks it with
  [`rlang::check_installed()`](https://rlang.r-lib.org/reference/is_installed.html).
  It reads a field’s parameters through
  [`sportyR::get_surface_dimensions()`](https://sportyR.sportsdataverse.org/reference/get_surface_dimensions.html)
  and no longer reads anything internal to ‘sportyR’.
- Surfaces follow sportyR 2.4.5’s geometry. Feature positions and the
  display range scale with the unit arguments, so a surface drawn in
  meters and its center logo agree. NFL, college and NFHS football
  fields have a white border outline (change it with
  `color_updates = list(field_border_outline = ...)`); a team’s end
  zones are painted inside it. The lacrosse markings (neutral zones,
  penalty boxes, goal fans, goal mouths, face-off markers) and the
  `nhl92` hockey goal crease are drawn correctly.
- The installed package is smaller: the bundled team-data snapshot is
  stored xz-compressed and the help-page figures are palette PNGs at
  most 1000 px wide. The code no longer declares global variables for R
  CMD check.
- The table-theme previews on the help pages show no team logos: the
  [`gt_theme_sdv()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_sdv.md)
  previews drop their logo column, and
  [`?gt_theme_tier`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_tier.md)
  previews the theme on a standings table instead of a tier list of
  logos.
- A new hex logo: the package name across a muted wall of team logos
  from all eight leagues of the original bar chart, on the
  SportsDataverse starfield.
- Team names are matched exactly as sdvplot matches them: the sharp s
  folds to “ss” and ligatures, full-width letters and fractions fold as
  Unicode’s NFKD does
  ([\#70](https://github.com/sportsdataverse/sdvplotR/issues/70)). A
  golden file of sdvplot’s answers for every non-ASCII team alias checks
  it.
- The Latin letters NFKD leaves whole fold as well, as in sdvplot: ø to
  o, æ to ae, œ to oe, đ and ð to d, ł to l, þ to th and the dotless ı
  to i, so `sdv_resolve("HB Koge", "soccer")` finds HB Køge
  ([\#70](https://github.com/sportsdataverse/sdvplotR/issues/70)).

### Overview

Team logos, wordmarks, player headshots and team colours for ggplot2, gt
and reactable, and for interactive plotly, ggiraph and leaflet charts,
across the 70 leagues of the SportsDataverse team index
([`sdv_leagues()`](https://sdvplotR.sportsdataverse.org/reference/sdv_leagues.md)),
built on ‘ggpath’. It shares its team index, logo archive and argument
names with the Python package sdvplot and the JavaScript packages
`@sportsdataverse/sdvplot` and `@sportsdataverse/sdvtables`.

Two articles on the package site cover the leagues and their
identifiers. “Leagues and Identifiers” lists the id systems each league
carries and what `team_id` is in the international basketball and
European hockey leagues, and shows how to switch with `id_system`.
“Troubleshooting” covers values that do not resolve, missing logos and
headshots, stale data, saving images and ‘sportyR’. Two per-sport
articles draw the new leagues from hoopR’s and fastRhockey’s readers:
“International Basketball” (the EuroLeague, Liga ACB, the ABA League,
the KBL and the B.League) and “European Hockey” (the SHL and Ligue
Magnus).

### Teams and identifiers

- [`sdv_resolve()`](https://sdvplotR.sportsdataverse.org/reference/sdv_resolve.md)
  turns team identifiers from any of 25 id systems (ESPN, nflverse, MLB
  Stats, nba_api, NHL, HockeyTech, CFBD, NCAA, PFF, Sports Reference,
  FanGraphs, names, …) into canonical team ids, using `season` for codes
  reused across eras;
  [`sdv_suggest()`](https://sdvplotR.sportsdataverse.org/reference/sdv_suggest.md)
  proposes candidates for a value that does not resolve. The helpers
  that take a team take `league` and `id_system`. Those that draw team
  marks or colours also take `season` (the `geom_sdv_*` layers read it
  as an aesthetic or a constant). `strict` (raise instead of warn when a
  value does not resolve) is taken by
  [`sdv_resolve()`](https://sdvplotR.sportsdataverse.org/reference/sdv_resolve.md),
  [`sdv_logo_url()`](https://sdvplotR.sportsdataverse.org/reference/sdv_logo_url.md),
  [`sdv_team_colors()`](https://sdvplotR.sportsdataverse.org/reference/sdv_team_colors.md),
  [`sdv_color_palette()`](https://sdvplotR.sportsdataverse.org/reference/sdv_color_palette.md),
  [`sdv_team_tiers()`](https://sdvplotR.sportsdataverse.org/reference/sdv_team_tiers.md)
  and the logo, wordmark, label and colour-bar helpers
  ([`geom_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_logos.md),
  [`geom_sdv_wordmarks()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_wordmarks.md),
  [`add_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/add_sdv_logos.md),
  [`add_sdv_wordmarks()`](https://sdvplotR.sportsdataverse.org/reference/add_sdv_logos.md),
  [`addSdvLogoMarkers()`](https://sdvplotR.sportsdataverse.org/reference/addSdvLogoMarkers.md),
  [`sdv_axis_logos()`](https://sdvplotR.sportsdataverse.org/reference/sdv_axis_logos.md)
  and the `gt_sdv_*` and `reactable_sdv_*` helpers that draw them), but
  not by
  [`sdv_marks()`](https://sdvplotR.sportsdataverse.org/reference/sdv_marks.md),
  [`element_sdv_logo()`](https://sdvplotR.sportsdataverse.org/reference/element_sdv.md),
  [`element_sdv_wordmark()`](https://sdvplotR.sportsdataverse.org/reference/element_sdv.md),
  [`scale_x_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_axes_sdv.md),
  [`scale_y_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_axes_sdv.md),
  [`sdv_colorway()`](https://sdvplotR.sportsdataverse.org/reference/sdv_colorway.md)
  or
  [`sdv_team_factor()`](https://sdvplotR.sportsdataverse.org/reference/sdv_team_factor.md).
  Headshot helpers take no `season`;
  [`ggtitle_image()`](https://sdvplotR.sportsdataverse.org/reference/ggtitle_image.md),
  [`scale_colour_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md),
  [`scale_color_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md)
  and
  [`scale_fill_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md)
  take neither `season` nor `id_system`;
  [`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
  takes `league` and `season` but no `id_system`.
- [`sdv_teams()`](https://sdvplotR.sportsdataverse.org/reference/sdv_teams.md),
  [`sdv_leagues()`](https://sdvplotR.sportsdataverse.org/reference/sdv_leagues.md),
  [`sdv_team_colors()`](https://sdvplotR.sportsdataverse.org/reference/sdv_team_colors.md),
  [`sdv_color_palette()`](https://sdvplotR.sportsdataverse.org/reference/sdv_color_palette.md)
  and
  [`sdv_team_factor()`](https://sdvplotR.sportsdataverse.org/reference/sdv_team_factor.md)
  list and colour teams.
- The team index and the logo manifest are read from the SportsDataverse
  CDN and cached for a day
  ([`sdv_versions()`](https://sdvplotR.sportsdataverse.org/reference/sdv_versions.md),
  [`sdv_clear_cache()`](https://sdvplotR.sportsdataverse.org/reference/sdv_clear_cache.md));
  a copy is bundled for offline use
  (`options(sdvplotR.offline = TRUE)`).

### Logos, wordmarks and headshots

- [`sdv_logo_url()`](https://sdvplotR.sportsdataverse.org/reference/sdv_logo_url.md)
  and
  [`sdv_marks()`](https://sdvplotR.sportsdataverse.org/reference/sdv_marks.md)
  choose a team’s archived mark by variant (`"default"`, `"dark"`, or a
  named variant) and season.
- [`sdv_headshot_url()`](https://sdvplotR.sportsdataverse.org/reference/sdv_headshot_url.md)
  and the headshot helpers read ESPN athlete ids in every league by
  default; `id_system = "gsis"` reads nflverse NFL ids and
  `id_system = "league"` the league’s own player ids.
- Headshots for more leagues: G League (`"nbagl"`, ESPN files its photos
  with the NBA’s) and soccer by ESPN athlete id, and the 20 HockeyTech
  leagues by HockeyTech player id with `id_system = "league"`
  (`assets.leaguestat.com`): the PWHL, AHL, ECHL, OHL, WHL, QMJHL and
  USHL, and the junior and minor leagues `"sphl"`, `"chl"`, `"bchl"`,
  `"ajhl"`, `"sjhl"`, `"ojhl"`, `"cchl"`, `"gojhl"`, `"mhl"`, `"nojhl"`,
  `"vijhl"`, `"kijhl"` and `"mjhl"` (each league’s key is its leaguestat
  client code). F1 driver headshots are not covered: formula1.com keys
  them by its own driver reference (`MAXVER01`), not a driver number or
  Jolpica `driver_id`.

### Hexagonal and square bins

- [`sdv_bins()`](https://sdvplotR.sportsdataverse.org/reference/sdv_bins.md)
  bins x/y points into hexagons (`shape = "hex"`, the default) or
  squares (`shape = "square"`), sized in data units by `radius` (a
  hexagon’s circumradius), `side` (a square’s) or, with
  `equal_area = TRUE`, squares of a radius-`radius` hexagon’s area. It
  returns one row per cell (`cell_id`, centre, `count` and the `rows` it
  holds, in first-seen order);
  [`sdv_bin_ids()`](https://sdvplotR.sportsdataverse.org/reference/sdv_bins.md)
  gives each point’s cell id. The lattice, argument names and ids are
  sdvplot-js’s `binner()` and sdvplot’s: on 2000 real NBA shots every
  cell id matches sdvplot-js byte for byte under six lattices,
  d3-hexbin’s nearest-centre quirk included.
- [`geom_sdv_bins()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_bins.md)
  draws those cells as true hexagons or squares in data space, filled by
  `after_stat(count)` (also `density` and `cell_id`), on any plot or an
  [`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
  court.
- [`geom_sdv_bins_interactive()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_bins_interactive.md)
  is its ggiraph twin: each cell’s `data_id` is its cell id, so points
  given
  [`sdv_bin_ids()`](https://sdvplotR.sportsdataverse.org/reference/sdv_bins.md)
  link to their cell for hover and selection in one
  [`girafe()`](https://davidgohel.github.io/ggiraph/reference/girafe.html).
  Ids are strings, `"x,y"`, as in sdvplot-js’s linked interactivity.
  [`plotly::ggplotly()`](https://rdrr.io/pkg/plotly/man/ggplotly.html)
  draws the cells too.
- The bins take `origin = c(x, y)`, the point a cell is centred on (a
  hoop-centred lattice: `origin` = the basket’s coordinates; ids stay
  the absolute centres), and weights: `sdv_bins(weights = )` and a
  `weight` aesthetic on the geoms add each cell’s `weight` (the sum of
  its points’ weights, its count without them; `after_stat(weight)`, and
  `density` is a share of it).
  [`geom_sdv_bins()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_bins.md)
  and
  [`geom_sdv_bins_interactive()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_bins_interactive.md)
  draw each cell at `cell_fill` of the lattice cell (by default 0.88 for
  squares, so they no longer touch, and 1 for hexagons; sdvplot’s
  `fill`) and leave out cells under `min_count` points (`min_count = 2`
  draws no single attempts). In
  [`ggplotly()`](https://rdrr.io/pkg/plotly/man/ggplotly.html) each cell
  is its own trace, with its tooltip on the fill; with the data as a
  [`plotly::highlight_key()`](https://rdrr.io/pkg/plotly/man/highlight_key.html)
  on
  [`sdv_bin_ids()`](https://sdvplotR.sportsdataverse.org/reference/sdv_bins.md),
  [`plotly::highlight()`](https://rdrr.io/pkg/plotly/man/highlight.html)
  links cells and points without Shiny.

### Interactive plots and maps

- plotly:
  [`add_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/add_sdv_logos.md),
  [`add_sdv_wordmarks()`](https://sdvplotR.sportsdataverse.org/reference/add_sdv_logos.md),
  [`add_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/add_sdv_logos.md),
  [`sdv_axis_logos()`](https://sdvplotR.sportsdataverse.org/reference/sdv_axis_logos.md)
  and
  [`sdv_colorway()`](https://sdvplotR.sportsdataverse.org/reference/sdv_colorway.md).
- ggiraph:
  [`geom_sdv_logos_interactive()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_logos_interactive.md),
  [`geom_sdv_wordmarks_interactive()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_logos_interactive.md)
  and
  [`geom_sdv_headshots_interactive()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_logos_interactive.md),
  which embed images at most `max_px`
  160. pixels a side, so 32 logos add about half a megabyte to the page.
- leaflet:
  [`addSdvLogoMarkers()`](https://sdvplotR.sportsdataverse.org/reference/addSdvLogoMarkers.md).

### Plots, surfaces and tables

- [`geom_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_logos.md),
  [`geom_sdv_wordmarks()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_wordmarks.md)
  and
  [`geom_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_headshots.md)
  draw images at x / y positions;
  [`geom_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_logos.md)
  takes a `season` aesthetic, so a team is drawn with the mark it wore
  that season.
- [`element_sdv_logo()`](https://sdvplotR.sportsdataverse.org/reference/element_sdv.md),
  [`element_sdv_wordmark()`](https://sdvplotR.sportsdataverse.org/reference/element_sdv.md)
  and
  [`element_sdv_headshot()`](https://sdvplotR.sportsdataverse.org/reference/element_sdv.md)
  replace axis text with images;
  [`scale_x_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_axes_sdv.md),
  [`scale_y_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_axes_sdv.md)
  and the headshot variants do the same through
  [`ggtext::element_markdown()`](https://wilkelab.org/ggtext/reference/element_markdown.html)
  with
  [`theme_x_sdv()`](https://sdvplotR.sportsdataverse.org/reference/theme_sdv.md)
  /
  [`theme_y_sdv()`](https://sdvplotR.sportsdataverse.org/reference/theme_sdv.md).
  Both draw a copy of each image at most four times its drawn size
  (sharp in a 300 dpi export, and a few KB a logo in an SVG or ggiraph
  widget). All of them work after a complete theme such as
  [`theme_minimal()`](https://ggplot2.tidyverse.org/reference/ggtheme.html)
  on ‘ggplot2’ 4, which sdvplotR requires.
- [`gt_theme_source()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_source.md)
  and
  [`reactable_sdv_theme()`](https://sdvplotR.sportsdataverse.org/reference/reactable_sdv_theme.md)
  apply any of 122 surveyed table styles, named for their source
  (`"datagolf"`, `"wikipedia"`, `"nejm"`, …);
  [`sdv_table_themes()`](https://sdvplotR.sportsdataverse.org/reference/sdv_table_themes.md)
  lists them and
  [`table_theme_spec()`](https://sdvplotR.sportsdataverse.org/reference/table_theme_spec.md)
  resolves one. The registry is shared with sdvplot and sdvtables.
  Twenty shortcuts such as
  [`gt_theme_datagolf()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_datagolf.md)
  and
  [`gt_theme_wikipedia()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_wikipedia.md)
  name the most useful.
- [`scale_color_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md)
  and
  [`scale_fill_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md)
  map teams to their primary or secondary colours.
- Conference rows (the college conferences, and the AFC, NFC and NFL)
  have logos and colours: `sdv_teams(include_conferences = TRUE)` lists
  them and the image helpers draw them from their short keys (`"SEC"`,
  `"Big Ten"`, `"Pac-12"`) or their other names
  (`"Southeastern Conference"`, `"B1G"`). A team’s code wins over a
  conference’s: cfb’s `"MAC"` is Macalester.
- League, pro-conference and division rows draw too: `"MLB"`, `"AL"`,
  `"NL"`, `"NBA"`, `"East"`, `"West"`, `"WNBA"`, `"NHL"`, the NHL’s
  divisions (`"Atlantic"`, `"Metropolitan"`, `"Central"`, `"Pacific"`),
  `"AAF"` and `"NCAA"` in each college league (team index 387c6729bd3f).
  An NHL division’s mark is archived at level `"division"`, which the
  mark lookup now reads as non-team.
- 21 more leagues (49 in all): the CFL, CEBL, EASL, LBA, NBL, Formula 1
  constructors (`"f1"`, by Jolpica constructor id), national teams
  pooled as `"fiba"` and `"iihf"`, and 13 junior and minor hockey
  leagues (SPHL, CHL, BCHL, AJHL, SJHL, OJHL, CCHL, GOJHL, MHL, NOJHL,
  VIJHL, KIJHL, MJHL).
  [`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
  takes a team on `"cfl"`, `"fiba"` and `"iihf"`.
- The NHL’s `"Eastern"` and `"Western"` conferences draw their
  Conference Final wordmarks as their logos (a conference or league row
  with no logo takes its wordmark; a team never does). Division II and
  III football conferences have logos too.
- College baseball, softball and men’s and women’s hockey teams carry a
  `conference`; a soccer club’s `conference` is its domestic league
  (“eng.1”).
- Every college conference a team carries has a logo, including the
  hockey conferences (Hockey East, NCHC, ECAC, CCHA, Atlantic Hockey
  America, WCHA, CHA, NEWHA); softball conferences run through 2026; the
  CFL has a league mark; F1 constructors reach back to 2002. A team’s
  `conference` value draws its conference’s logo (“Hockey East
  Association”), not only the short key (team index b2f30ebdd911).
- Soccer has 50 more clubs (Liga MX Femenil, the Women’s FA Cup, Copa
  del Rey and more) and ESPN’s current names for 16 others. Three
  women’s basketball teams take ESPN’s names for them (Central Arkansas
  Sugar Bears, East Tennessee State Buccaneers, Hawai’i Rainbow Wahine).
  College baseball and softball take ESPN’s current abbreviations.
  HockeyTech’s interleague opponents (six OHL teams in the QMJHL, three
  in the MJHL) are no longer teams of those leagues. A name a women’s
  club shares with a men’s club (“Cruz Azul”) now matches both, so use
  the team id (team index b677a2088576).
- [`sdv_team_tiers()`](https://sdvplotR.sportsdataverse.org/reference/sdv_team_tiers.md)
  builds tier charts, with dark marks on its dark theme
  (`variant = "auto"`) and a `theme = "light"` option;
  [`ggtitle_image()`](https://sdvplotR.sportsdataverse.org/reference/ggtitle_image.md)
  with
  [`theme_title_image()`](https://sdvplotR.sportsdataverse.org/reference/ggtitle_image.md)
  places a logo next to a plot title.
- [`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
  draws a court, field, rink, pitch or sheet through ‘sportyR’ for 59
  surface keys (the table sdvplot-js uses; sdvplot, the Python package,
  is moving to it), as a ggplot to plot data on: every sport ‘sportyR’
  draws (basketball, football, baseball, softball, hockey, soccer,
  lacrosse, tennis, volleyball, curling) and its leagues, from the NFL
  to NFHS, Little League, the ATP and the WCF. Leagues without a surface
  of their own use their sport’s (the WHL, for one, uses the NHL rink);
  the PWHL draws its own rink. Given a team, a few features take its
  colours, and `center_logo = TRUE` puts its logo at the center; on a
  baseball or softball field, whose origin is home plate, it goes in
  shallow center field instead, midway between second base and the
  center-field fence and 0.15 x the center-field distance across (it
  used to warn and draw no logo). These are stylized surfaces built from
  team colours, not the teams’ real floor, field or rink designs. Keys
  that are not team leagues (`"fifa"`, `"atp"`, `"nll"`, `"epl"`, …)
  take no `team`. `"ncaa_softball"` is both a team league and a surface.
- [`sdv_court_coords()`](https://sdvplotR.sportsdataverse.org/reference/sdv_court_coords.md)
  converts stats.nba.com / stats.wnba.com legacy shot locations
  (`x_legacy`/`y_legacy`, or `LOC_X`/`LOC_Y` from the
  `Shot_Chart_Detail` element of
  [`hoopR::nba_shotchartdetail()`](https://hoopR.sportsdataverse.org/reference/nba_shotchartdetail.html))
  into the `sportyR::geom_basketball("nba")` court frame; the converted
  points also fit sportyR’s `"wnba"` and `"ncaa"` courts.
  `sdv_court_coords(provider = "euroleague")` converts the Euroleague
  shot frame of hoopR’s `euroleague_game_points()` (`coord_x`/`coord_y`:
  integer centimeters, hoop at the origin, both teams on one basket,
  free throws as `-1,-1`) onto the FIBA court `sdv_surface("fiba")`
  draws, in meters, with the `-1,-1` free throws as `NA`.
- [`sdv_pitch_coords()`](https://sdvplotR.sportsdataverse.org/reference/sdv_pitch_coords.md)
  converts soccer event coordinates from Opta / Stats Perform, Wyscout,
  StatsBomb, UEFA, Impect, ESPN and the tracking providers (Tracab,
  SkillCorner, Second Spectrum, Metrica) to one regulation 105 x 68 m
  frame, piecewise-linearly between pitch landmarks.
- [`gt_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_logos.md),
  [`gt_sdv_wordmarks()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_wordmarks.md),
  [`gt_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_headshots.md),
  [`gt_sdv_cols_label()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_cols_label.md)
  and
  [`gt_merge_stack_team_color()`](https://sdvplotR.sportsdataverse.org/reference/gt_merge_stack_team_color.md)
  render images and team-coloured text inside ‘gt’ tables.
  `gt_sdv_logos(include_name = TRUE)` keeps the cell’s text after the
  logo.
  [`gt_merge_stack_team_color()`](https://sdvplotR.sportsdataverse.org/reference/gt_merge_stack_team_color.md)
  keeps its text readable: a primary colour under 4.5:1 contrast against
  the cell background gives way to the secondary colour, or is darkened
  until it passes.
- [`reactable_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/reactable_sdv_images.md),
  [`reactable_sdv_wordmarks()`](https://sdvplotR.sportsdataverse.org/reference/reactable_sdv_images.md),
  [`reactable_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/reactable_sdv_images.md),
  [`reactable_sdv_cols_label()`](https://sdvplotR.sportsdataverse.org/reference/reactable_sdv_cols_label.md),
  [`reactable_sdv_team_color_bar()`](https://sdvplotR.sportsdataverse.org/reference/reactable_sdv_team_color.md)
  and
  [`reactable_sdv_team_color_bg()`](https://sdvplotR.sportsdataverse.org/reference/reactable_sdv_team_color.md)
  do the same for ‘reactable’ tables; a logo or wordmark swaps to the
  default image in the browser if a variant fails to load.
- [`gt_theme_sdv()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_sdv.md)
  is the SportsDataverse house table theme, in light and
  `style = "dark"`, and
  [`gt_theme_sdv_team()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_sdv_team.md)
  dresses a table in one team’s colours from
  [`sdv_team_colors()`](https://sdvplotR.sportsdataverse.org/reference/sdv_team_colors.md),
  picking title text and line colours by contrast.
- The ‘gtUtils’ table toolkit by Andrew Weatherman ships in sdvplotR: 18
  `gt_theme_*()` table themes plus
  [`gt_theme_preview()`](https://sdvplotR.sportsdataverse.org/reference/gt_theme_preview.md),
  continuous and discrete colour legends,
  [`gt_cutline()`](https://sdvplotR.sportsdataverse.org/reference/gt_cutline.md),
  [`gt_significance()`](https://sdvplotR.sportsdataverse.org/reference/gt_significance.md),
  [`gt_outliers()`](https://sdvplotR.sportsdataverse.org/reference/gt_outliers.md),
  colour pills / ranks / results, percentile bars, border bars,
  [`gt_grid()`](https://sdvplotR.sportsdataverse.org/reference/gt_grid.md),
  [`gt_snake()`](https://sdvplotR.sportsdataverse.org/reference/gt_snake.md)
  and
  [`gt_stack_tables()`](https://sdvplotR.sportsdataverse.org/reference/gt_stack_tables.md)
  layouts,
  [`gt_save_crop()`](https://sdvplotR.sportsdataverse.org/reference/gt_save_crop.md),
  [`gt_save_batch()`](https://sdvplotR.sportsdataverse.org/reference/gt_save_batch.md)
  and
  [`gt_social_crop()`](https://sdvplotR.sportsdataverse.org/reference/gt_social_crop.md),
  and the `theme_bg` background lookup. The eight gtUtils articles are
  on the website under “Tables cookbook”.
- Every `gt_theme_*()` keeps its own row colours on a Bootstrap page
  (pkgdown, Quarto) in either colour mode.
  [`gt_color_pills()`](https://sdvplotR.sportsdataverse.org/reference/gt_color_pills.md),
  [`gt_percentile_bar()`](https://sdvplotR.sportsdataverse.org/reference/gt_percentile_bar.md),
  [`gt_fmt_tally()`](https://sdvplotR.sportsdataverse.org/reference/gt_fmt_tally.md),
  [`gt_significance()`](https://sdvplotR.sportsdataverse.org/reference/gt_significance.md)
  and
  [`gt_merge_stack_team_color()`](https://sdvplotR.sportsdataverse.org/reference/gt_merge_stack_team_color.md)
  decorate each cell from its own row when row groups reorder the table.
  [`gt_grid()`](https://sdvplotR.sportsdataverse.org/reference/gt_grid.md)
  and
  [`gt_stack_tables()`](https://sdvplotR.sportsdataverse.org/reference/gt_stack_tables.md)
  scroll inside their own box when they are wider than the screen.
- [`gt_spotlight()`](https://sdvplotR.sportsdataverse.org/reference/gt_spotlight.md)
  dims the other rows to a readable tone: with `dim_color = "auto"` it
  blends the table’s text toward its background until it sits just above
  4.5:1 contrast.
  [`gt_tiers()`](https://sdvplotR.sportsdataverse.org/reference/gt_tiers.md)
  gives each image its own alt text, and takes an `alt` argument for
  your own text.
- Saving a table to an image
  ([`gt_save_crop()`](https://sdvplotR.sportsdataverse.org/reference/gt_save_crop.md),
  [`gt_social_crop()`](https://sdvplotR.sportsdataverse.org/reference/gt_social_crop.md),
  [`gt_save_batch()`](https://sdvplotR.sportsdataverse.org/reference/gt_save_batch.md),
  [`gt_grid()`](https://sdvplotR.sportsdataverse.org/reference/gt_grid.md),
  [`gt_stack_tables()`](https://sdvplotR.sportsdataverse.org/reference/gt_stack_tables.md))
  gives headless Chrome 60 seconds to start; a longer
  `options(chromote.timeout = )` of your own is kept.
  [`gt_save_batch()`](https://sdvplotR.sportsdataverse.org/reference/gt_save_batch.md)
  needs an explicit `dir`.
- A table styled by a helper that sets the table’s id (the
  `gt_theme_*()` themes,
  [`gt_cutline()`](https://sdvplotR.sportsdataverse.org/reference/gt_cutline.md),
  [`gt_watermark()`](https://sdvplotR.sportsdataverse.org/reference/gt_watermark.md),
  [`gt_538_caption()`](https://sdvplotR.sportsdataverse.org/reference/gt_538_caption.md),
  [`gt_border_grid()`](https://sdvplotR.sportsdataverse.org/reference/gt_border_grid.md),
  `gt_border_bars_*()`) after a call that reorders gt’s options, such as
  [`gt::opt_row_striping()`](https://gt.rstudio.com/reference/opt_row_striping.html),
  keeps its id and its options. The id used to be written over the first
  option instead, so the table lost the id its CSS is scoped to and,
  after
  [`opt_row_striping()`](https://gt.rstudio.com/reference/opt_row_striping.html),
  failed to render.
- [`gt_grid()`](https://sdvplotR.sportsdataverse.org/reference/gt_grid.md)
  and
  [`gt_stack_tables()`](https://sdvplotR.sportsdataverse.org/reference/gt_stack_tables.md)
  given a single table rather than a list of them, or a list with more
  than one item that is not a table, and
  [`gt_cutline()`](https://sdvplotR.sportsdataverse.org/reference/gt_cutline.md)
  given a non-numeric `after`, now raise their own error messages. They
  used to fail inside cli’s pluralization instead.
- Every example runs: examples that only build tables run as plain
  examples, and those that save images through a headless Chrome are
  `\donttest{}` blocks that run in an interactive session with
  `webshot2` and Chrome available. The reference examples use real
  SportsDataverse data: `sdv_example_standings` holds the final 2025 NFL
  and 2025-26 NBA regular-season standings, built by
  `data-raw/sdv_examples.R` from the nflreadr / nflseedR and hoopR
  release loaders.
- The package ships no vignettes. Every article, “Getting Started”
  included, is on the pkgdown site
  (<https://sdvplotR.sportsdataverse.org/articles/>), among them
  “SportsDataverse Table Themes”, “Team Tables with the gt Toolkit” and
  a “Recipes” group that rebuilds SportsDataverse web visuals as static
  tables and plots on real data.

## sdvplotR 0.1.0

Development version number of the builds published on r-universe before
the first CRAN release; never released to CRAN or tagged. Its changes
are described under 0.3.0.
