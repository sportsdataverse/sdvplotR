skip_on_cran()

golden <- function() {
  utils::read.csv(testthat::test_path("fixtures", "resolve_golden.csv"),
    colClasses = "character", na.strings = NULL, encoding = "UTF-8"
  )
}

test_that("the golden file was made from the same index as the snapshot", {
  expect_identical(unique(golden()$index_version), snapshot_meta$index_version)
})

test_that("sdv_resolve() gives Python's answer for every golden key", {
  local_snapshot_index()
  g <- golden()
  g <- g[g$kind == "resolve", ]
  got <- vapply(seq_len(nrow(g)), function(i) {
    v <- if (g$value_type[i] == "integer") as.integer(g$value[i]) else g$value[i]
    s <- if (nzchar(g$season[i])) as.integer(g$season[i]) else NULL
    suppressWarnings(sdv_resolve(v, g$league[i], season = s, id_system = g$id_system[i]))
  }, character(1))
  got[is.na(got)] <- ""
  bad <- g[got != g$expected, ]
  expect_identical(nrow(bad), 0L, info = paste(utils::capture.output(print(utils::head(cbind(bad, got = got[got != g$expected]), 20))), collapse = "\n"))
  # ok / none (normalizes to nothing, never reported) / unknown / ambiguous, as Python's _resolve_ids classifies it
  why <- vapply(seq_len(nrow(g)), function(i) {
    v <- if (g$value_type[i] == "integer") as.integer(g$value[i]) else g$value[i]
    s <- if (nzchar(g$season[i])) as.integer(g$season[i]) else NULL
    r <- resolve_ids(v, g$league[i], season = s, id_system = g$id_system[i])
    if (!is.na(r$ids)) "ok" else if (is.na(r$why)) "none" else sub(":.*", "", r$why)
  }, character(1))
  expect_identical(why, g$reason, info = paste(which(why != g$reason), collapse = ", "))
})

test_that("sdv_suggest() puts Python's top candidate first", {
  local_snapshot_index()
  g <- golden()
  g <- g[g$kind == "suggest", ]
  top <- vapply(seq_len(nrow(g)), function(i) {
    s <- sdv_suggest(g$value[i], g$league[i], n = 1)
    if (nrow(s)) s$team_id[[1]] else ""
  }, character(1))
  expect_identical(top, g$expected)
})

test_that("the mark functions read a conference's names as Python does", {
  local_snapshot_index()
  g <- golden()
  g <- g[g$kind == "mark", ]
  expect_gt(nrow(g), 0)
  got <- vapply(seq_len(nrow(g)), function(i) {
    suppressWarnings(resolve_ids(g$value[i], g$league[i], marks = TRUE)$ids)
  }, character(1))
  got[is.na(got)] <- ""
  expect_identical(got, g$expected, info = paste(g$league, g$value, sep = ":")[got != g$expected])
})

test_that("team values normalize as Python's norm_value does", {
  g <- golden()
  g <- g[g$kind == "norm", ]
  expect_gt(nrow(g), 0)
  got <- norm_value(g$value)
  got[is.na(got)] <- ""
  expect_identical(got, g$expected, info = paste(g$value, got, sep = " -> ")[got != g$expected])
  expect_identical(norm_value(c("Straße", "ﬁnal", "Køge")), c("strasse", "final", "koge"))
})

test_that("the Latin letters NFKD leaves whole fold too (#70)", {
  local_snapshot_index()
  expect_identical(
    norm_value(c("Køge", "KØGE", "Malmö FF", "Łódź", "ŁÓDŹ", "Æbeltoft", "Sherbrooke, Phœnix", "ŒUVRE")),
    c("koge", "koge", "malmo ff", "lodz", "lodz", "aebeltoft", "sherbrooke, phoenix", "oeuvre")
  )
  expect_identical(
    norm_value(c("Đakovo", "Ðakovo", "Þór", "Iğdır", "ǿ", "ǣ", "Weißenfels")),
    c("dakovo", "dakovo", "thor", "igdir", "o", "ae", "weissenfels")
  )
  # compatibility forms whose NFKD is a folded letter or dash: small em dash, modifier ae, modifier oe
  expect_identical(norm_value(c("a﹘b", "ᴭ", "ꟹ")), c("a-b", "ae", "oe"))
  # sdvplot.resolve()'s answers (sdvplot 17cc01e8): the index spells these clubs with ø, æ and œ
  expect_identical(
    sdv_resolve(c("HB Koge", "HB Køge", "Brondby IF", "F.C. Kobenhavn", "FC Nordsjaelland"), "soccer"),
    c("21127", "21127", "575", "909", "3101")
  )
  expect_identical(sdv_resolve("Sherbrooke, Phoenix", "qmjhl"), "60")
})

test_that("decomposed input drops every combining mark, as Python's NFKD does", {
  local_snapshot_index()
  # marks outside U+0300-036F: U+1DC4, U+20D7, U+FE20, U+0483, U+1D167 (outside the BMP);
  # U+FF9E has combining class 0 but NFKD makes it U+3099, so Python drops it;
  # U+034F (combining grapheme joiner) has class 0 and no decomposition, so Python keeps it
  expect_identical(
    norm_value(c("Montre\u0301\u1dc4al", "Ko\u20d7ge\ufe20", "Malmo\u0483\U0001d167", "Ko\uff9ege", "a\u034fb")),
    c("montreal", "koge", "malmo", "koge", "a\u034fb")
  )
  # sdvplot.resolve()'s answers for the same inputs (sdvplot 2bf4e9ad)
  expect_identical(sdv_resolve("Kansas\u1dc4 City\u20d7 Chiefs\ufe20", "nfl"), "12")
  expect_identical(sdv_resolve("CF Montre\u0301\u1dc4al", "soccer"), "9720")
})

test_that("factors, numbers and padded strings resolve like the plain string", {
  local_snapshot_index()
  kc <- sdv_resolve("KC", "nfl")
  expect_identical(sdv_resolve(factor(c("KC", "KC")), "nfl"), c(kc, kc))
  expect_identical(sdv_resolve(c(12, 12.0), "nfl"), sdv_resolve(c("12", "12.0"), "nfl"))
  expect_identical(sdv_resolve(" 12 ", "nfl"), sdv_resolve("12", "nfl"))
  expect_no_warning(out <- sdv_resolve(c(NA, "", "KC"), "nfl"))
  expect_identical(out, c(NA, NA, kc))
})

test_that("Unicode spaces fold like Python's strip() and NFKD", {
  local_snapshot_index()
  kc <- sdv_resolve("Kansas City Chiefs", "nfl")
  expect_false(is.na(kc))
  expect_identical(sdv_resolve("Kansas\u00a0City Chiefs", "nfl"), kc)
  expect_identical(sdv_resolve("Kansas City Chiefs\u00a0", "nfl"), kc)
})

test_that("sdv_suggest() keeps its columns when nothing is close", {
  local_snapshot_index()
  s <- sdv_suggest("zzzzzzzz", "nfl")
  expect_named(s, c("team_id", "name"))
  expect_identical(nrow(s), 0L)
})

test_that("unknown values warn once and strict errors", {
  local_snapshot_index()
  expect_warning(out <- sdv_resolve(c("nope", "nope", "KC"), "nfl"), class = "sdvplotR_unresolved_warning")
  expect_identical(is.na(out), c(TRUE, TRUE, FALSE))
  expect_error(sdv_resolve("nope", "nfl", strict = TRUE), class = "sdvplotR_unresolved")
})

test_that("season picks the team that used a reused code", {
  local_snapshot_index()
  expect_identical(sdv_resolve("OAK", "nfl"), sdv_resolve("LV", "nfl"))
  # whether the Nordiques are their own team_id or the Avalanche's is the index's call; the golden file pins it
  expect_false(is.na(sdv_resolve("QUE", "nhl", season = 1990)))
})

test_that("bad seasons and lengths say what to pass", {
  local_snapshot_index()
  expect_error(sdv_resolve("KC", "nfl", season = "2020-21"), "2021")
  expect_error(sdv_resolve(c("KC", "BUF", "SF"), "nfl", season = c(2020, 2021)), "3 teams")
  expect_error(sdv_resolve("KC", "nfl", season = 20042005), "outside")
  # too big for an integer, or not finite: an error, never a silently dropped season
  expect_no_warning(expect_error(sdv_resolve("KC", "nfl", season = 1e10), "must be a year"))
  expect_no_warning(expect_error(sdv_resolve("KC", "nfl", season = Inf), "must be a year"))
})

test_that("league and id_system are checked", {
  local_snapshot_index()
  expect_error(sdv_resolve("KC", "nfll"), "Unknown league")
  expect_error(sdv_resolve("KC", c("nfl", "nba")), "one league key")
  expect_error(sdv_resolve("KC", "nfl", id_system = "gsis"), "id_system")
  expect_length(sdv_leagues(), 94L)
})

test_that("sdv_teams() lists teams, and conferences on request", {
  local_snapshot_index()
  t <- sdv_teams("cfb")
  ct <- sdv_teams("cfb", include_conferences = TRUE)
  expect_named(t, c(
    "league", "team_id", "abbr", "name", "short_name", "location", "program",
    "conference_id", "conference", "color_primary", "color_secondary", "color_source", "division"
  ))
  expect_false(any(t$program %in% c("conference", "league")))
  expect_true("SEC" %in% ct$team_id)
  expect_identical(nrow(sdv_teams("nfl")), 32L)
})

test_that("an ambiguous value's warning names every candidate", {
  local_snapshot_index()
  expect_warning(
    out <- sdv_resolve("Manchester City", "soccer"),
    "ambiguous: 19257[[:space:]]+Manchester City[[:space:]]+or[[:space:]]+382[[:space:]]+Manchester City",
    class = "sdvplotR_unresolved_warning"
  )
  expect_identical(out, NA_character_)
})

test_that("NCAA and WNBA Stats team ids resolve through the crosswalk aliases", {
  local_snapshot_index()
  expect_identical(sdv_resolve(c(193, 193), "mbb", id_system = "ncaa"), c("150", "150")) # Duke's org id
  expect_identical(sdv_resolve("193", "wbb", id_system = "ncaa"), "150")
  expect_identical(sdv_resolve(365, "ncaa_baseball", id_system = "ncaa"), "85") # LSU, ESPN's baseball id
  expect_identical(sdv_resolve(365, "ncaa_softball", id_system = "ncaa"), "497")
  expect_identical(sdv_resolve(c(1611661319, "LVA"), "wnba", id_system = "nba_api"), c("17", "17")) # the Aces
  expect_identical(sdv_resolve("1611661319", "wnba"), "17")
})

test_that("auto never reads an NCAA id, and the warning names the id system", {
  local_snapshot_index()
  hint <- "If they are NCAA ids, pass `id_system = \"ncaa\"`"
  # 513 is Notre Dame at the NCAA, and at ESPN Dakota Wesleyan, which the index does not carry
  for (league in c("mbb", "wbb")) {
    for (value in list("513", 513, factor("513"))) {
      expect_warning(id <- sdv_resolve(value, league), hint, fixed = TRUE, class = "sdvplotR_unresolved_warning")
      expect_identical(id, NA_character_)
    }
    expect_identical(sdv_resolve("513", league, id_system = "ncaa"), "87")
    expect_error(sdv_resolve("513", league, strict = TRUE), hint, fixed = TRUE, class = "sdvplotR_unresolved")
  }
  expect_identical(sdv_resolve("87", "mbb"), "87")
  # every helper resolves the same way
  expect_warning(url <- sdv_logo_url("513", "mbb"), hint, fixed = TRUE, class = "sdvplotR_unresolved_warning")
  expect_identical(url, NA_character_)
  # a value that is no NCAA id gets no such advice
  w <- expect_warning(sdv_resolve("nobody", "mbb"), class = "sdvplotR_unresolved_warning")
  expect_no_match(conditionMessage(w), "NCAA")
})

test_that("auto and the id systems it never tries are sdvplot's, and cover the index", {
  expect_setequal(resolve_explicit_only, c("nhl_id", "ncaa", "fox", "cbs", "sports247", "on3"))
  expect_length(intersect(resolve_priority, resolve_explicit_only), 0)
  local_snapshot_index()
  expect_in(unique(index_aliases()$id_system), c(resolve_priority, resolve_explicit_only, marks_only_systems))
})

test_that("team_aliases ids: Fox / CBS / 247 / On3 only when named, Yahoo under auto", {
  local_snapshot_index()
  expect_identical(sdv_resolve("25", "cfb"), "25") # ESPN's California
  expect_identical(sdv_resolve(25, "cfb", id_system = "fox"), "194") # Fox 25: Ohio State
  # Yahoo prefixes are league-specific: under "cfb" only the ncaaf key resolves, the other two are NA with a warning
  expect_warning(
    yahoo <- sdv_resolve(c("ncaaf.t.1", "nba.t.1", "ncaab.t.10"), "cfb"),
    "2 values did not resolve to a \"cfb\" team: 'nba.t.1' \\(unknown\\) and 'ncaab.t.10'",
    class = "sdvplotR_unresolved_warning"
  )
  expect_identical(yahoo, c("228", NA, NA))
  expect_identical(sdv_resolve("nba.t.1", "nba"), "1")
  expect_identical(sdv_resolve("ncaab.t.10", "mbb"), "2016")
  expect_identical(sdv_resolve("Boston College", "mbb", id_system = "kenpom"), "103")
})

test_that("ESPN's newer leagues resolve by name and code, and a shared code does not", {
  expect_identical(sdv_resolve("Archers", "pll"), sdv_resolve("Utah Archers", "pll"))
  for (lg in c(
    "pll", "nll", "afl", "nrl", "tgl", "wtgl", "rugby", "ncaa_mlacrosse", "ncaa_wlacrosse", "ncaa_mvolleyball",
    "ncaa_wvolleyball", "ncaa_fieldhockey", "ncaa_mwaterpolo", "ncaa_wwaterpolo"
  )) {
    t <- sdv_teams(lg)
    expect_identical(sdv_resolve(t$team_id, lg), t$team_id, info = lg)
    expect_false(anyNA(sdv_team_colors(lg, t$team_id)), info = lg)
  }
  # the NRL's Knights and Warriors share NEW
  expect_warning(expect_true(is.na(sdv_resolve("NEW", "nrl"))))
})

test_that("a team's usual spellings and a franchise's former names resolve", {
  local_snapshot_index()
  cases <- list(
    nba = c("Los Angeles Clippers" = "LAC", "LA Lakers" = "LAL", "Seattle SuperSonics" = "SEA", "New Jersey Nets" = "NJN"),
    nfl = c("NY Giants" = "NYG", "Oakland Raiders" = "OAK", "Washington Redskins" = "WAS"),
    mlb = c("Oakland Athletics" = "OAK", "Montreal Expos" = "MON"),
    nhl = c("Arizona Coyotes" = "ARI", "Hartford Whalers" = "HFD"),
    wnba = c("Tulsa Shock" = "TUL", "LA Sparks" = "LA")
  )
  for (lg in names(cases)) {
    ids <- sdv_resolve(names(cases[[lg]]), lg)
    expect_false(anyNA(ids), info = lg)
    expect_identical(unname(ids), unname(sdv_resolve(unname(cases[[lg]]), lg)), info = lg)
  }
  expect_warning(expect_identical(unname(sdv_resolve("Washington Senators", "mlb")), NA_character_))
})
