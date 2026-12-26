# Leagues and Identifiers

On this page

``` r

library(sdvplotR)
library(ggplot2)
```

Every team-aware sdvplotR function takes a `league` and a team
identifier. This article lists the leagues, the identifiers each one
understands, and how to tell sdvplotR which provider’s ids you have.

## The leagues

[`sdv_leagues()`](https://sdvplotR.sportsdataverse.org/reference/sdv_leagues.md)
returns the 94 league keys of the SportsDataverse team index, the same
index sdvplot (Python) and sdvplot-js read:

``` r

sdv_leagues()
#>  [1] "aaf"              "aba"              "acb"              "afl"             
#>  [5] "ahl"              "ajhl"             "bbl"              "bchl"            
#>  [9] "bleague"          "bnxt"             "cba"              "cchl"            
#> [13] "cebl"             "cfb"              "cfl"              "chl"             
#> [17] "cricket"          "dbbl"             "dbl"              "del"             
#> [21] "easl"             "echl"             "eihl"             "elh"             
#> [25] "euroleague"       "f1"               "feb"              "fiba"            
#> [29] "gojhl"            "ha"               "ibba"             "icehl"           
#> [33] "iihf"             "kbl"              "kijhl"            "kzs"             
#> [37] "lba"              "liiga"            "lkl"              "magnus"          
#> [41] "mbb"              "metal"            "mhl"              "milb"            
#> [45] "mjhl"             "mlb"              "nba"              "nbagl"           
#> [49] "nbl"              "nbl_au"           "ncaa_baseball"    "ncaa_fieldhockey"
#> [53] "ncaa_mhockey"     "ncaa_mlacrosse"   "ncaa_mvolleyball" "ncaa_mwaterpolo" 
#> [57] "ncaa_softball"    "ncaa_whockey"     "ncaa_wlacrosse"   "ncaa_wvolleyball"
#> [61] "ncaa_wwaterpolo"  "nfl"              "nhl"              "nl"              
#> [65] "nll"              "nojhl"            "nrl"              "ohl"             
#> [69] "ojhl"             "phf"              "plg"              "pll"             
#> [73] "pwhl"             "qmjhl"            "rugby"            "shl"             
#> [77] "sihf"             "sjhl"             "soccer"           "sphl"            
#> [81] "tgl"              "tpbl"             "ufl"              "usfl"            
#> [85] "ushl"             "vijhl"            "vtb"              "wbb"             
#> [89] "whl"              "wjbl"             "wnba"             "wnbl"            
#> [93] "wtgl"             "xfl"
```

They fall into a few families:

- **US major leagues and college sports:** `"nfl"`, `"nba"`, `"wnba"`,
  `"mlb"`, `"nhl"`, `"cfb"`, `"mbb"`, `"wbb"`, the NCAA baseball,
  softball and hockey leagues, the NBA G League (`"nbagl"`), Minor
  League Baseball (`"milb"`), and the spring football leagues (`"ufl"`,
  `"usfl"`, `"xfl"`, `"aaf"`).
- **More college sports:** lacrosse (`"ncaa_mlacrosse"`,
  `"ncaa_wlacrosse"`), volleyball (`"ncaa_mvolleyball"`,
  `"ncaa_wvolleyball"`), field hockey (`"ncaa_fieldhockey"`) and water
  polo (`"ncaa_mwaterpolo"`, `"ncaa_wwaterpolo"`).
- **Lacrosse, rugby, Australian football and indoor golf:** `"pll"`,
  `"nll"`, `"afl"`, `"nrl"` (rugby league), `"rugby"` (rugby union:
  every ESPN competition’s clubs and countries), `"tgl"` and `"wtgl"`.
  These and the college sports above use ESPN’s team ids.
- **Other North American leagues:** `"cfl"`, `"cebl"`, the women’s
  hockey leagues (`"pwhl"`, `"phf"`), and the minor-pro and junior
  hockey leagues the HockeyTech feeds cover (`"ahl"`, `"echl"`,
  `"sphl"`, `"chl"`, `"ohl"`, `"whl"`, `"qmjhl"`, `"ushl"` and the
  Junior A leagues).
- **Soccer, cricket and motorsport:** `"soccer"` (every ESPN
  competition), `"cricket"`, `"f1"`.
- **International basketball and hockey:** the national teams of
  `"fiba"` and `"iihf"`, `"easl"`, `"lba"`, ESPN’s NBL (`"nbl"`), and 31
  more international basketball and European hockey leagues, listed
  below with the ids they use.

## The id systems each league carries

A team can be named many ways. The index keeps each provider’s spelling
as an *id system*, and
[`sdv_aliases()`](https://sdvplotR.sportsdataverse.org/reference/sdv_aliases.md)
returns every one of them. This table lists the id systems each league
carries. `mark`, `conference` and `competition` keys are left out,
because they only key the logo archive and are never read when resolving
a team.

``` r

a <- sdv_aliases()
a <- a[!a$id_system %in% c("mark", "conference", "competition"), ]
systems <- tapply(a$id_system, a$league, function(v) paste(sort(unique(v)), collapse = ", "))
teams <- table(sdv_teams()$league)
knitr::kable(data.frame(
  league = names(systems),
  teams = as.integer(teams[names(systems)]),
  id_systems = unname(systems)
))
```

| league | teams | id_systems |
|:---|---:|:---|
| aaf | 8 | name, pff, team_id |
| aba | 30 | name, team_id |
| acb | 25 | name, team_id |
| afl | 18 | espn, espn_abbr, name, team_id |
| ahl | 61 | hockeytech, name, team_id |
| ajhl | 17 | hockeytech, name, team_id |
| bbl | 55 | name, team_id |
| bchl | 23 | hockeytech, name, team_id |
| bleague | 58 | name, team_id |
| bnxt | 23 | name, team_id |
| cba | 20 | name, team_id |
| cchl | 13 | hockeytech, name, team_id |
| cebl | 15 | name, team_id |
| cfb | 688 | cbs, cfbd, espn, espn_abbr, fox, name, ncaa, on3, sdvplotr, sports247, team_id, yahoo |
| cfl | 9 | espn, espn_abbr, name, team_id |
| chl | 41 | hockeytech, name, team_id |
| cricket | 111 | cricinfo, name, team_id |
| dbbl | 12 | name, team_id |
| dbl | 12 | name, team_id |
| del | 14 | name, team_id |
| easl | 12 | name, team_id |
| echl | 59 | hockeytech, name, team_id |
| eihl | 10 | name, team_id |
| elh | 14 | name, team_id |
| euroleague | 89 | name, team_id |
| f1 | 31 | name, team_id |
| feb | 327 | name, team_id |
| fiba | 30 | espn, espn_abbr, name, team_id |
| gojhl | 45 | hockeytech, name, team_id |
| ha | 40 | name, team_id |
| ibba | 21 | name, team_id |
| icehl | 14 | name, team_id |
| iihf | 16 | espn, espn_abbr, name, team_id |
| kbl | 10 | name, team_id |
| kijhl | 23 | hockeytech, name, team_id |
| kzs | 11 | name, team_id |
| lba | 24 | name, team_id |
| liiga | 17 | name, team_id |
| lkl | 10 | name, team_id |
| magnus | 23 | name, team_id |
| mbb | 366 | espn, espn_abbr, fox, kenpom, name, ncaa, on3, sdvplotr, sports247, team_id, torvik, yahoo |
| metal | 9 | name, team_id |
| mhl | 13 | hockeytech, name, team_id |
| milb | 286 | mlbstats, name, team_id |
| mjhl | 19 | hockeytech, name, team_id |
| mlb | 30 | bref, cbs, espn, espn_abbr, fangraphs, fox, mlbstats, name, sdvplotr, sportsipy, team_id, yahoo |
| nba | 30 | bref, cbs, espn, espn_abbr, fox, name, nba_api, sdvplotr, sportsipy, team_id, yahoo |
| nbagl | 32 | espn, espn_abbr, name, team_id |
| nbl | 10 | espn, espn_abbr, name, team_id |
| nbl_au | 26 | name, team_id |
| ncaa_baseball | 414 | espn, espn_abbr, name, ncaa, team_id |
| ncaa_fieldhockey | 84 | espn, espn_abbr, name, team_id |
| ncaa_mhockey | 110 | espn, espn_abbr, name, team_id |
| ncaa_mlacrosse | 77 | espn, espn_abbr, name, team_id |
| ncaa_mvolleyball | 55 | espn, espn_abbr, name, team_id |
| ncaa_mwaterpolo | 8 | espn, espn_abbr, name, team_id |
| ncaa_softball | 415 | espn, espn_abbr, name, ncaa, team_id |
| ncaa_whockey | 48 | espn, espn_abbr, name, team_id |
| ncaa_wlacrosse | 134 | espn, espn_abbr, name, team_id |
| ncaa_wvolleyball | 347 | espn, espn_abbr, name, team_id |
| ncaa_wwaterpolo | 9 | espn, espn_abbr, name, team_id |
| nfl | 32 | bref, cbs, espn, espn_abbr, fox, name, nflverse, sdvplotr, sportsipy, team_id, yahoo |
| nhl | 32 | cbs, espn, espn_abbr, fox, name, nhl, nhl_id, sdvplotr, team_id, yahoo |
| nl | 14 | name, team_id |
| nll | 14 | espn, espn_abbr, name, team_id |
| nojhl | 27 | hockeytech, name, team_id |
| nrl | 19 | espn, espn_abbr, name, team_id |
| ohl | 27 | hockeytech, name, team_id |
| ojhl | 28 | hockeytech, name, team_id |
| phf | 8 | name, team_id |
| plg | 8 | name, team_id |
| pll | 20 | espn, espn_abbr, name, team_id |
| pwhl | 12 | hockeytech, name, team_id |
| qmjhl | 26 | hockeytech, name, team_id |
| rugby | 135 | espn, espn_abbr, name, team_id |
| shl | 25 | name, team_id |
| sihf | 14 | name, team_id |
| sjhl | 13 | hockeytech, name, team_id |
| soccer | 2709 | name, team_id |
| sphl | 16 | hockeytech, name, team_id |
| tgl | 7 | espn, espn_abbr, name, team_id |
| tpbl | 7 | name, team_id |
| ufl | 11 | espn, espn_abbr, name, team_id |
| usfl | 9 | name, team_id |
| ushl | 17 | hockeytech, name, team_id |
| vijhl | 12 | hockeytech, name, team_id |
| vtb | 11 | name, team_id |
| wbb | 364 | espn, espn_abbr, fox, name, ncaa, on3, sdvplotr, sports247, team_id, torvik, yahoo |
| whl | 23 | hockeytech, name, team_id |
| wjbl | 15 | name, team_id |
| wnba | 15 | bref, espn, espn_abbr, fox, name, nba_api, sdvplotr, sportsipy, team_id, yahoo |
| wnbl | 11 | name, team_id |
| wtgl | 5 | espn, espn_abbr, name, team_id |
| xfl | 11 | espn_abbr, name, team_id |

Every league has `team_id` (the index’s own id) and `name` (team names,
nicknames and abbreviations). The richest leagues have many more id
systems. For example, men’s college basketball carries ESPN, NCAA,
KenPom, Torvik, Fox, Yahoo, 247Sports and On3 ids.

## The international basketball and European hockey leagues

These 31 leagues carry only `team_id` and `name` (plus the logo
archive’s `mark` keys), as a few others do (`"easl"`, `"lba"`,
`"soccer"`). Their `team_id` is the id the league’s own data source
uses, so a team id taken from that source resolves as it is. Names work
everywhere.

| `league` | League | `team_id` is |
|----|----|----|
| `"euroleague"` | EuroLeague | the club `code` of the EuroLeague API (`"MAD"`, `"ULK"`) |
| `"acb"` | Liga ACB (Liga Endesa, Spain) | api2.acb.com’s `club_id` |
| `"feb"` | Primera FEB, Segunda FEB and Liga Femenina (Spain) | the FEB team id, which is a team-season id (one per season) |
| `"bbl"`, `"dbbl"` | Basketball Bundesliga and Damen-Basketball-Bundesliga (Germany) | the SCB team id behind easycredit-bbl.de and toyota-dbbl.de |
| `"bnxt"` | BNXT League (Belgium and the Netherlands) | the stable `uu_team_id` |
| `"aba"` | ABA League (Adriatic) | aba-liga.com’s club id |
| `"ibba"` | Israeli Basketball Premier League | basket.co.il’s `team_uid` |
| `"kzs"` | Slovenian men’s first league (KZS) | api.kzs.si’s `club_id` |
| `"lkl"` | Lithuanian Basketball League (LKL) | lkl.lt’s team id |
| `"dbl"` | Basketligaen (Denmark) | the Genius Sports team id |
| `"vtb"` | VTB United League | Infobasket’s `TeamID` |
| `"bleague"` | B.League (Japan) | the club `TeamID` of the B.League standings |
| `"kbl"` | Korean Basketball League | the club `team_code` |
| `"wjbl"` | W League (Japan) | the franchise `team_id` |
| `"cba"` | Chinese Basketball Association | the CBA’s `teamId` |
| `"plg"` | P. LEAGUE+ (Taiwan) | the league site’s club id |
| `"tpbl"` | Taiwan Professional Basketball League | the TPBL team id |
| `"nbl_au"`, `"wnbl"` | NBL and WNBL (Australia) | the DataCore team UUID (ESPN’s NBL stays league `"nbl"`, with ESPN ids) |
| `"shl"` | SHL (Sweden) | the StatNet team code (`"FBK"`, `"DIF"`) |
| `"ha"` | HockeyAllsvenskan (Sweden) | the StatNet team id (`team_statnet_id`) |
| `"elh"` | Czech Extraliga | hokej.cz’s team id |
| `"magnus"` | Ligue Magnus (France) | the French federation’s team id |
| `"nl"`, `"sihf"` | National League (Switzerland), the same clubs under both keys | the Swiss federation’s (SIHF) team id |
| `"liiga"` | Liiga (Finland) | the number in the Liiga team id (`"168761288"` of `"168761288:hifk"`) |
| `"del"` | Deutsche Eishockey Liga (Germany) | the DEL team id |
| `"icehl"` | ICE Hockey League (Austria and its neighbors) | the league’s team id |
| `"eihl"` | Elite Ice Hockey League (United Kingdom) | the league’s team id |
| `"metal"` | Metal Ligaen (Denmark) | the league’s team id |

``` r

sdv_teams("euroleague")[1:5, c("team_id", "name")]
#>   team_id                    name
#> 1     AEK              AEK Athens
#> 2     ARI            Aris TT Bank
#> 3     ASV LDLC ASVEL Villeurbanne
#> 4     AVE            Air Avellino
#> 5     BAM           Brose Bamberg
sdv_teams("shl")[1:5, c("team_id", "name")]
#>   team_id           name
#> 1     AIK            AIK
#> 2     BIF      Brynäs IF
#> 3     DIF Djurgårdens IF
#> 4     FBK   Färjestad BK
#> 5     FHC    Frölunda HC
```

A name or a `team_id` resolves the same team. Names match regardless of
case, accents and punctuation, and Japanese kana fold as sdvplot folds
them, so B.League and W League names resolve alike in R and Python:

``` r

sdv_resolve(c("Real Madrid", "MAD", "real madrid"), league = "euroleague")
#> [1] "MAD" "MAD" "MAD"
sdv_resolve("A千葉", league = "bleague")
#> [1] "2486"
```

Their logos draw like any other league’s:

``` r

leagues <- c("euroleague", "acb", "bleague", "lkl", "shl", "elh")
logos <- do.call(rbind, lapply(leagues, function(lg) {
  t <- sdv_teams(lg)
  # keep five teams with an archived logo (sdv_logo_url() warns for the rest)
  t <- head(t[!is.na(suppressWarnings(sdv_logo_url(t$team_id, lg))), ], 5)
  data.frame(league = lg, team = t$team_id, x = seq_len(nrow(t)))
}))
logos$league <- factor(logos$league, levels = leagues)
# geom_sdv_logos() takes one league per layer: one layer per league
layers <- lapply(split(logos, logos$league), function(d) {
  geom_sdv_logos(aes(x = x, y = 0, team = team), data = d, league = as.character(d$league[1]), width = 0.14)
})
ggplot() +
  layers +
  facet_wrap(~league, ncol = 2) +
  scale_x_continuous(limits = c(0.5, 5.5)) +
  theme_void() +
  theme(
    strip.text = element_text(face = "bold", hjust = 0),
    plot.background = element_rect(fill = "white", colour = NA)
  )
```

![Five team logos from each of six leagues added in sdvplotR 0.3.0: the
EuroLeague, Liga ACB, the B.League, the Lithuanian Basketball League,
the SHL and the Czech Extraliga, one labelled row per
league.](leagues-and-identifiers_files/figure-html/international-logos-1.png)

## Switching between id systems

By default (`id_system = "auto"`), sdvplotR tries every id system in
priority order and stops at the first that knows the value. So one call
can mix spellings:

``` r

# an ESPN id, a KenPom name, a Yahoo id and a nickname: one team (UConn)
sdv_resolve(c("41", "Connecticut", "ncaab.t.129", "UConn Huskies"), league = "mbb")
#> [1] "41" "41" "41" "41"

# an nba_api id, an ESPN id and an abbreviation: the Lakers
sdv_resolve(c(1610612747, 13, "LAL"), league = "nba")
#> [1] "13" "13" "13"
```

Pass `id_system` when you know which provider your values come from.
That is needed for the id systems `"auto"` never tries, because their
numbers overlap ESPN’s: `"nhl_id"` (NHL stats API ids), `"ncaa"`
(stats.ncaa.org ids), `"fox"`, `"cbs"`, `"sports247"` and `"on3"`. Fox’s
id for UConn is `54`, which `"auto"` reads as an ESPN id and does not
find:

``` r

sdv_resolve("54", league = "mbb", id_system = "fox")
#> [1] "41"
```

NCAA ids are the ones most easily taken for ESPN’s. `513` is Notre Dame
at the NCAA, but at ESPN it is Dakota Wesleyan, a school outside
Division I that the index does not carry. So `"auto"` returns `NA` with
a warning that names `id_system = "ncaa"`, instead of the wrong school:

``` r

sdv_resolve("513", league = "mbb")
#> Warning in sdv_resolve("513", league = "mbb"): 1 value did not resolve to a "mbb" team: '513' (unknown).
#> ℹ If they are NCAA ids, pass `id_system = "ncaa"`.
#> ℹ Use `sdv_suggest()` for candidates, or `strict = TRUE` to error.
#> [1] NA
sdv_resolve("513", league = "mbb", id_system = "ncaa")
#> [1] "87"
```

Naming the id system also stops a value matching by accident under
another system. Every helper takes the same argument, so a column of Fox
ids can go straight into a plot:

``` r

ggplot(df, aes(x, y)) +
  geom_sdv_logos(aes(team = fox_id), league = "mbb", id_system = "fox", width = 0.06)
```

To see the values one team carries in each id system, filter
[`sdv_aliases()`](https://sdvplotR.sportsdataverse.org/reference/sdv_aliases.md):

``` r

a <- sdv_aliases("mbb")
a[a$team_id == "41" & a$id_system %in% c("espn", "kenpom", "torvik", "fox", "yahoo"), ]
#>       league id_system       value team_id valid_from valid_to
#> 421      mbb      espn          41      41         NA       NA
#> 1151     mbb       fox          54      41         NA       NA
#> 1285     mbb    kenpom Connecticut      41         NA       NA
#> 12495    mbb    torvik Connecticut      41         NA       NA
#> 12908    mbb     yahoo ncaab.t.129      41       2004     2007
#> 12909    mbb     yahoo ncaab.t.129      41       2014       NA
#> 12910    mbb     yahoo ncaab.t.129      41         NA     2002
```

Some aliases carry `valid_from` / `valid_to` seasons, for a code reused
by another team or an id a provider changed. Pass `season` to pick the
team that held the code that season (split seasons take their ending
year, 2021 for 2020-21):

``` r

# the Quebec Nordiques: the franchise's team_id, today the Colorado Avalanche
sdv_resolve("QUE", league = "nhl", season = 1990)
#> [1] "17"
```

Values that do not resolve become `NA` with one warning per call. See
[Troubleshooting](https://sdvplotR.sportsdataverse.org/articles/troubleshooting.md)
for what to do next.

For the international leagues at work, with real standings joined by
these ids, see [International
Basketball](https://sdvplotR.sportsdataverse.org/articles/intl-basketball-viz.md)
and [European
Hockey](https://sdvplotR.sportsdataverse.org/articles/euro-hockey-viz.md).

Golf, tennis, MMA and racing have players and no teams, so
[`sdv_leagues()`](https://sdvplotR.sportsdataverse.org/reference/sdv_leagues.md)
does not list them. The headshot helpers take them by ESPN athlete id:
see [Golf, Tennis, UFC and
NASCAR](https://sdvplotR.sportsdataverse.org/articles/individual-sports-viz.md).
Lacrosse, Australian football, rugby and college volleyball charts are
in [Lacrosse, Footy, Rugby and
Volleyball](https://sdvplotR.sportsdataverse.org/articles/new-team-sports-viz.md).
[Formula
1](https://sdvplotR.sportsdataverse.org/articles/formula-1-viz.md), the
[CFL](https://sdvplotR.sportsdataverse.org/articles/cfl-viz.md) and
[Junior
Hockey](https://sdvplotR.sportsdataverse.org/articles/junior-hockey-viz.md)
have articles of their own. The PWHL, the AHL, the ECHL, the SPHL and
college hockey share
[one](https://sdvplotR.sportsdataverse.org/articles/minor-hockey-viz.md),
the UFL, the XFL, the USFL, the AAF, the G League, the minor leagues,
college baseball and softball
[another](https://sdvplotR.sportsdataverse.org/articles/spring-minor-leagues-viz.md),
and `"cricket"`, `"fiba"` and `"iihf"` [a
third](https://sdvplotR.sportsdataverse.org/articles/cricket-national-teams-viz.md).

## **Our Authors**

- [Saiem Gilani](https://x.com/saiemgilani)  
  [![@saiemgilani](https://img.shields.io/twitter/follow/saiemgilani?color=blue&label=%40saiemgilani&logo=x&style=for-the-badge)](https://x.com/saiemgilani)
  [![@saiemgilani](https://img.shields.io/github/followers/saiemgilani?color=eee&logo=Github&style=for-the-badge)](https://github.com/saiemgilani)
- [Sebastian Carl](https://x.com/mrcaseb)  
  [![@mrcaseb](https://img.shields.io/twitter/follow/mrcaseb?color=blue&label=%40mrcaseb&logo=x&style=for-the-badge)](https://x.com/mrcaseb)
  [![@mrcaseb](https://img.shields.io/github/followers/mrcaseb?color=eee&logo=Github&style=for-the-badge)](https://github.com/mrcaseb)
- [Jared Lee](https://github.com/Kazink36)  
  [![@Kazink36](https://img.shields.io/github/followers/Kazink36?color=eee&logo=Github&style=for-the-badge)](https://github.com/Kazink36)
- [Camden Kay](https://x.com/camdenkay)  
  [![@camdenkay](https://img.shields.io/twitter/follow/camdenkay?color=blue&label=%40camdenkay&logo=x&style=for-the-badge)](https://x.com/camdenkay)
  [![@camdenk](https://img.shields.io/github/followers/camdenk?color=eee&logo=Github&style=for-the-badge)](https://github.com/camdenk)
- [Andrew Weatherman](https://github.com/andreweatherman) (gtUtils)  
  [![@andreweatherman](https://img.shields.io/github/followers/andreweatherman?color=eee&logo=Github&style=for-the-badge)](https://github.com/andreweatherman)

## **Citation**

To cite the [**`sdvplotR`**](https://sdvplotR.sportsdataverse.org/) R
package in publications, use:

BibTeX Citation

``` bibtex
@misc{gilani_carl_lee_kay_weatherman_sdvplotR,
  author = {Gilani, Saiem and Carl, Sebastian and Lee, Jared and Kay, Camden and Weatherman, Andrew},
  title = {sdvplotR: The SportsDataverse's R Package for Multi-League Sports Plotting.},
  url = {https://sdvplotR.sportsdataverse.org},
  year = {2026}
}
```

## **Related SportsDataverse packages**

- [**sdvplot**](https://sdvplot.sportsdataverse.org/) - the Python
  plotting package
- [**sdvplot-js**](https://plot.sportsdataverse.org/) - the JavaScript /
  TypeScript plotting packages
- [**cfbfastR**](https://cfbfastR.sportsdataverse.org/) - college
  football
- [**hoopR**](https://hoopR.sportsdataverse.org/) - men’s basketball
- [**wehoop**](https://wehoop.sportsdataverse.org/) - women’s basketball
- [**baseballr**](https://baseballr.sportsdataverse.org/) - baseball
- [**fastRhockey**](https://fastRhockey.sportsdataverse.org/) - hockey
- [**oddsapiR**](https://oddsapiR.sportsdataverse.org/) - betting odds
- [**sportyR**](https://sportyR.sportsdataverse.org/) - playing surfaces
- [**sportsdataverse-py**](https://py.sportsdataverse.org/) - the Python
  package
- [**sportsdataverse-R**](https://r.sportsdataverse.org/) - the R
  meta-package
