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
#>  [1] "aaf"           "aba"           "acb"           "ahl"          
#>  [5] "ajhl"          "bbl"           "bchl"          "bleague"      
#>  [9] "bnxt"          "cba"           "cchl"          "cebl"         
#> [13] "cfb"           "cfl"           "chl"           "cricket"      
#> [17] "dbbl"          "dbl"           "del"           "easl"         
#> [21] "echl"          "eihl"          "elh"           "euroleague"   
#> [25] "f1"            "feb"           "fiba"          "gojhl"        
#> [29] "ha"            "ibba"          "icehl"         "iihf"         
#> [33] "kbl"           "kijhl"         "kzs"           "lba"          
#> [37] "liiga"         "lkl"           "magnus"        "mbb"          
#> [41] "metal"         "mhl"           "milb"          "mjhl"         
#> [45] "mlb"           "nba"           "nbagl"         "nbl"          
#> [49] "nbl_au"        "ncaa_baseball" "ncaa_mhockey"  "ncaa_softball"
#> [53] "ncaa_whockey"  "nfl"           "nhl"           "nl"           
#> [57] "nojhl"         "ohl"           "ojhl"          "phf"          
#> [61] "plg"           "pwhl"          "qmjhl"         "shl"          
#> [65] "sihf"          "sjhl"          "soccer"        "sphl"         
#> [69] "tpbl"          "ufl"           "usfl"          "ushl"         
#> [73] "vijhl"         "vtb"           "wbb"           "whl"          
#> [77] "wjbl"          "wnba"          "wnbl"          "xfl"          
```
