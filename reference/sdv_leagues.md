# Leagues sdvplotR knows

The SportsDataverse league keys every `league` argument takes: the
leagues of the shared team index sdvplot (Python) and sdvplot-js use.
The Leagues and Identifiers article on the package site
(<https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.html>)
names each league and lists the id systems it carries.

## Usage

``` r
sdv_leagues()
```

## Value

A sorted character vector.

## See also

[`sdv_teams()`](https://sdvplotR.sportsdataverse.org/reference/sdv_teams.md)
for each league's teams,
[`sdv_aliases()`](https://sdvplotR.sportsdataverse.org/reference/sdv_aliases.md)
for the identifiers each league carries.

## Examples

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
