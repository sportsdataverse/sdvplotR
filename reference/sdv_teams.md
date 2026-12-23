# Teams in the sdvplotR index

One row per team: its canonical `team_id` (the key every helper resolves
to), names, abbreviation, conference and colours. The R counterpart of
sdvplot's `teams()`, and of cfbplotR's team lists by division and its
`logo_ref` (see the examples).

## Usage

``` r
sdv_teams(league = NULL, include_conferences = FALSE, division = NULL)
```

## Arguments

- league:

  A league key from
  [`sdv_leagues()`](https://sdvplotR.sportsdataverse.org/reference/sdv_leagues.md),
  or `NULL` for every league.

- include_conferences:

  Also list the conference and league rows (the college conferences, and
  the AFC, NFC and NFL). Their `program` is `"conference"` or `"league"`
  and their `team_id` is the short name (`"SEC"`, `"AFC"`). The logo
  helpers draw them by that key; colour helpers and
  [`sdv_resolve()`](https://sdvplotR.sportsdataverse.org/reference/sdv_resolve.md)
  never answer one.

- division:

  `NULL` (every team), or one or more of `"FBS"`, `"FCS"`, `"DI"`,
  `"DII"`, `"DIII"`, `"P4"`, `"P5"`, `"G5"` and `"Conference"`: only the
  teams in any of them, as cfbplotR's division filter keeps. `"FBS"`,
  `"FCS"`, `"DI"`, `"DII"` and `"DIII"` read the index's `division`
  column (FBS, FCS, DII and DIII in college football, DI, DII and DIII
  in the other college leagues); an index that has no divisions for the
  league (one built before they were added) is an error naming it.
  `"P4"`, `"P5"` and `"G5"` are college football's, from each team's
  conference in the index, so they follow realignment as the index does:

  - `"P4"`: the ACC, Big Ten, Big 12 and SEC, and Notre Dame.

  - `"P5"`: the P4 and the Pac-12, with the Pac-12's members as the
    index lists them (the conference rebuilt for 2026 in the current
    index; cfbplotR's P5 keeps the Pac-12 of 2023).

  - `"G5"`: the American, Conference USA, the MAC, the Mountain West and
    the Sun Belt, and the FBS independents other than Notre Dame, so the
    P5 and the G5 together are the FBS, as in cfbplotR.

  `"Conference"` gives the conference and league rows. With `division`,
  `include_conferences` is not read. cfbplotR's `"hoopR"` schools are
  the `"mbb"` league here.

## Value

A data frame:

|  |  |  |
|----|----|----|
| col_name | type | description |
| league | character | League key |
| team_id | character | Canonical team id (the ESPN id where ESPN has the team) |
| abbr | character | Abbreviation (`NA` where the league has none) |
| name | character | Full name |
| short_name | character | Short display name |
| location | character | City or school |
| program | character | `NA` for a team; `"conference"` or `"league"` for those rows |
| conference_id | character | The team's conference row `team_id` |
| conference | character | Conference name |
| color_primary | character | Primary colour (hex) |
| color_secondary | character | Secondary colour (hex) |
| color_source | character | `"nflverse"`, `"espn"`, `"logo"`, `"cbbplotR"` or `"fallback"` |
| division | character | College division (`"FBS"`, `"DII"`, ...); `NA` elsewhere or in an older index |

## Examples

``` r
sdv_teams("nfl")
#>    league team_id abbr                  name short_name      location program
#> 1     nfl       1  ATL       Atlanta Falcons    Falcons       Atlanta     pro
#> 2     nfl      10  TEN      Tennessee Titans     Titans     Tennessee     pro
#> 3     nfl      11  IND    Indianapolis Colts      Colts  Indianapolis     pro
#> 4     nfl      12   KC    Kansas City Chiefs     Chiefs   Kansas City     pro
#> 5     nfl      13   LV     Las Vegas Raiders    Raiders     Las Vegas     pro
#> 6     nfl      14   LA      Los Angeles Rams       Rams   Los Angeles     pro
#> 7     nfl      15  MIA        Miami Dolphins   Dolphins         Miami     pro
#> 8     nfl      16  MIN     Minnesota Vikings    Vikings     Minnesota     pro
#> 9     nfl      17   NE  New England Patriots   Patriots   New England     pro
#> 10    nfl      18   NO    New Orleans Saints     Saints   New Orleans     pro
#> 11    nfl      19  NYG       New York Giants     Giants      New York     pro
#> 12    nfl       2  BUF         Buffalo Bills      Bills       Buffalo     pro
#> 13    nfl      20  NYJ         New York Jets       Jets      New York     pro
#> 14    nfl      21  PHI   Philadelphia Eagles     Eagles  Philadelphia     pro
#> 15    nfl      22  ARI     Arizona Cardinals  Cardinals       Arizona     pro
#> 16    nfl      23  PIT   Pittsburgh Steelers   Steelers    Pittsburgh     pro
#> 17    nfl      24  LAC  Los Angeles Chargers   Chargers   Los Angeles     pro
#> 18    nfl      25   SF   San Francisco 49ers      49ers San Francisco     pro
#> 19    nfl      26  SEA      Seattle Seahawks   Seahawks       Seattle     pro
#> 20    nfl      27   TB  Tampa Bay Buccaneers Buccaneers     Tampa Bay     pro
#> 21    nfl      28  WAS Washington Commanders Commanders    Washington     pro
#> 22    nfl      29  CAR     Carolina Panthers   Panthers      Carolina     pro
#> 23    nfl       3  CHI         Chicago Bears      Bears       Chicago     pro
#> 24    nfl      30  JAX  Jacksonville Jaguars    Jaguars  Jacksonville     pro
#> 25    nfl      33  BAL      Baltimore Ravens     Ravens     Baltimore     pro
#> 26    nfl      34  HOU        Houston Texans     Texans       Houston     pro
#> 27    nfl       4  CIN    Cincinnati Bengals    Bengals    Cincinnati     pro
#> 28    nfl       5  CLE      Cleveland Browns     Browns     Cleveland     pro
#> 29    nfl       6  DAL        Dallas Cowboys    Cowboys        Dallas     pro
#> 30    nfl       7  DEN        Denver Broncos    Broncos        Denver     pro
#> 31    nfl       8  DET         Detroit Lions      Lions       Detroit     pro
#> 32    nfl       9   GB     Green Bay Packers    Packers     Green Bay     pro
#>    conference_id                   conference color_primary color_secondary
#> 1        nfl:nfc National Football Conference       #a71930         #000000
#> 2        nfl:afc American Football Conference       #4495d2         #d50a0a
#> 3        nfl:afc American Football Conference       #002c5f         #a5acaf
#> 4        nfl:afc American Football Conference       #e31837         #ffb612
#> 5        nfl:afc American Football Conference       #000000         #a5acaf
#> 6        nfl:nfc National Football Conference       #003594         #ffd100
#> 7        nfl:afc American Football Conference       #008e97         #f58220
#> 8        nfl:nfc National Football Conference       #4f2683         #ffc62f
#> 9        nfl:afc American Football Conference       #002244         #c60c30
#> 10       nfl:nfc National Football Conference       #d3bc8d         #000000
#> 11       nfl:nfc National Football Conference       #0b2265         #a71930
#> 12       nfl:afc American Football Conference       #00338d         #c60c30
#> 13       nfl:afc American Football Conference       #003f2d         #000000
#> 14       nfl:nfc National Football Conference       #004c54         #a5acaf
#> 15       nfl:nfc National Football Conference       #97233f         #000000
#> 16       nfl:afc American Football Conference       #000000         #ffb612
#> 17       nfl:afc American Football Conference       #007bc7         #ffc20e
#> 18       nfl:nfc National Football Conference       #aa0000         #b3995d
#> 19       nfl:nfc National Football Conference       #002244         #69be28
#> 20       nfl:nfc National Football Conference       #a71930         #322f2b
#> 21       nfl:nfc National Football Conference       #5a1414         #ffb612
#> 22       nfl:nfc National Football Conference       #0085ca         #000000
#> 23       nfl:nfc National Football Conference       #0b162a         #e64100
#> 24       nfl:afc American Football Conference       #006778         #000000
#> 25       nfl:afc American Football Conference       #241773         #9e7c0c
#> 26       nfl:afc American Football Conference       #03202f         #a71930
#> 27       nfl:afc American Football Conference       #fb4f14         #000000
#> 28       nfl:afc American Football Conference       #ff3c00         #311d00
#> 29       nfl:nfc National Football Conference       #002244         #b0b7bc
#> 30       nfl:afc American Football Conference       #002244         #fb4f14
#> 31       nfl:nfc National Football Conference       #0076b6         #b0b7bc
#> 32       nfl:nfc National Football Conference       #203731         #ffb612
#>    color_source division
#> 1      nflverse     <NA>
#> 2      nflverse     <NA>
#> 3      nflverse     <NA>
#> 4      nflverse     <NA>
#> 5      nflverse     <NA>
#> 6      nflverse     <NA>
#> 7      nflverse     <NA>
#> 8      nflverse     <NA>
#> 9      nflverse     <NA>
#> 10     nflverse     <NA>
#> 11     nflverse     <NA>
#> 12     nflverse     <NA>
#> 13     nflverse     <NA>
#> 14     nflverse     <NA>
#> 15     nflverse     <NA>
#> 16     nflverse     <NA>
#> 17     nflverse     <NA>
#> 18     nflverse     <NA>
#> 19     nflverse     <NA>
#> 20     nflverse     <NA>
#> 21     nflverse     <NA>
#> 22     nflverse     <NA>
#> 23     nflverse     <NA>
#> 24     nflverse     <NA>
#> 25     nflverse     <NA>
#> 26     nflverse     <NA>
#> 27     nflverse     <NA>
#> 28     nflverse     <NA>
#> 29     nflverse     <NA>
#> 30     nflverse     <NA>
#> 31     nflverse     <NA>
#> 32     nflverse     <NA>
sdv_teams("cfb", include_conferences = TRUE)
#>     league            team_id               abbr
#> 1      cfb                101               ERKA
#> 2      cfb             101442               CTLA
#> 3      cfb             101784               ERSK
#> 4      cfb                103                 BC
#> 5      cfb                107                 HC
#> 6      cfb                108               HARV
#> 7      cfb                109                MIT
#> 8      cfb                 11               COMU
#> 9      cfb                110                MMT
#> 10     cfb             110242                UWF
#> 11     cfb             110243               UTPB
#> 12     cfb             110254               DVPT
#> 13     cfb             110438               DEAN
#> 14     cfb             111610               STAU
#> 15     cfb             111674               ALVR
#> 16     cfb             111675                UNE
#> 17     cfb                112               TUFT
#> 18     cfb             112334                 FP
#> 19     cfb             112335               WHLG
#> 20     cfb                113               MASS
#> 21     cfb                114               FBSU
#> 22     cfb                118                JHU
#> 23     cfb                119                TOW
#> 24     cfb                 12               ARIZ
#> 25     cfb                120                 MD
#> 26     cfb                121               BATE
#> 27     cfb             122666               BART
#> 28     cfb             122774               KYSN
#> 29     cfb             123086               NAMU
#> 30     cfb                124               AUGS
#> 31     cfb             124179               LNCA
#> 32     cfb             124180               BLUS
#> 33     cfb                125               GVSU
#> 34     cfb             125974               HLBT
#> 35     cfb                126               KALC
#> 36     cfb             126086               POST
#> 37     cfb                127                MSU
#> 38     cfb             127954                 EU
#> 39     cfb                128                NMI
#> 40     cfb                129               SVSU
#> 41     cfb             129469               ANSC
#> 42     cfb             129738               CALU
#> 43     cfb                 13                 CP
#> 44     cfb                130               MICH
#> 45     cfb                131               WSMI
#> 46     cfb                132                BST
#> 47     cfb                133               OLAF
#> 48     cfb                134                UMD
#> 49     cfb                135               MINN
#> 50     cfb                137               MOWE
#> 51     cfb                138               MWMO
#> 52     cfb                142                MIZ
#> 53     cfb                143               WUMO
#> 54     cfb                145               MISS
#> 55     cfb                146                GRO
#> 56     cfb                147               MTST
#> 57     cfb                149               MONT
#> 58     cfb                150               DUKE
#> 59     cfb                151                ECU
#> 60     cfb                152               NCSU
#> 61     cfb                153                UNC
#> 62     cfb                154               WAKE
#> 63     cfb                155                UND
#> 64     cfb                158                NEB
#> 65     cfb                159               DART
#> 66     cfb                 16                SAC
#> 67     cfb                160                UNH
#> 68     cfb                162               HMLN
#> 69     cfb                163               PRIN
#> 70     cfb                164               RUTG
#> 71     cfb                166               NMSU
#> 72     cfb                167                UNM
#> 73     cfb                 17                CMS
#> 74     cfb                171               COLU
#> 75     cfb                172                COR
#> 76     cfb                173               HRTW
#> 77     cfb                174               HBRT
#> 78     cfb                175                ITH
#> 79     cfb                 18               BRIS
#> 80     cfb                183                SYR
#> 81     cfb                184               URNY
#> 82     cfb                188                 BW
#> 83     cfb                189               BGSU
#> 84     cfb                190                DEF
#> 85     cfb                191               HDBG
#> 86     cfb                193               M-OH
#> 87     cfb                194                OSU
#> 88     cfb                195               OHIO
#> 89     cfb                196               NESU
#> 90     cfb                197               OKST
#> 91     cfb                199               SEOK
#> 92     cfb                  2                AUB
#> 93     cfb                200                SNU
#> 94     cfb               2000                ACU
#> 95     cfb               2001               ADSU
#> 96     cfb               2003                ADR
#> 97     cfb               2005                 AF
#> 98     cfb               2006                AKR
#> 99     cfb                201                 OU
#> 100    cfb               2010               AAMU
#> 101    cfb               2011               ALST
#> 102    cfb               2013               ABSU
#> 103    cfb               2015               ALBR
#> 104    cfb               2016               ALCN
#> 105    cfb               2018               ALLG
#> 106    cfb               2019               ALNU
#> 107    cfb                202               TLSA
#> 108    cfb               2022                AIC
#> 109    cfb               2023               ANIN
#> 110    cfb               2025               AGSU
#> 111    cfb               2026                APP
#> 112    cfb               2028                UAM
#> 113    cfb               2029               UAPB
#> 114    cfb                203               LINF
#> 115    cfb               2032               ARST
#> 116    cfb               2033               ARTE
#> 117    cfb               2038                ASP
#> 118    cfb                204               ORST
#> 119    cfb               2042               AUGC
#> 120    cfb               2043               AUSD
#> 121    cfb               2044                AUR
#> 122    cfb               2045                AUS
#> 123    cfb               2046               APSU
#> 124    cfb               2047               AVER
#> 125    cfb               2049                APU
#> 126    cfb                205               PCOR
#> 127    cfb               2050               BALL
#> 128    cfb               2056               BELH
#> 129    cfb               2060               BENT
#> 130    cfb               2062               BCWV
#> 131    cfb               2064               BTTN
#> 132    cfb               2065                BCU
#> 133    cfb               2069               BHSU
#> 134    cfb               2071                BBU
#> 135    cfb               2074                BLF
#> 136    cfb               2075               BOWE
#> 137    cfb               2079                BRI
#> 138    cfb               2083               BUCK
#> 139    cfb               2084                BUF
#> 140    cfb               2085                BSU
#> 141    cfb               2086               BTLR
#> 142    cfb                209                LHU
#> 143    cfb               2094                CLU
#> 144    cfb               2097                CAM
#> 145    cfb                 21               SDSU
#> 146    cfb                210               MILL
#> 147    cfb               2101                CAR
#> 148    cfb               2102               CGMU
#> 149    cfb               2105                 CN
#> 150    cfb               2106                CCW
#> 151    cfb               2107                CAT
#> 152    cfb               2108               CATH
#> 153    cfb               2110               CARK
#> 154    cfb               2115               CCSU
#> 155    cfb               2116                UCF
#> 156    cfb               2117                CMU
#> 157    cfb               2118                UCM
#> 158    cfb               2119               CNSU
#> 159    cfb               2120               CWAU
#> 160    cfb               2121                CCO
#> 161    cfb               2122                UCO
#> 162    cfb               2123               CHAD
#> 163    cfb               2127               CHSO
#> 164    cfb               2128               UCWV
#> 165    cfb                213                PSU
#> 166    cfb               2130               CHST
#> 167    cfb               2132                CIN
#> 168    cfb               2134               CLRN
#> 169    cfb               2141                COE
#> 170    cfb               2142               COLG
#> 171    cfb               2146               CMIN
#> 172    cfb               2148               CONC
#> 173    cfb                215                SRU
#> 174    cfb               2151                CUC
#> 175    cfb               2152               CCMN
#> 176    cfb               2155               CNIA
#> 177    cfb                216               SUSQ
#> 178    cfb               2166                DAV
#> 179    cfb               2168                DAY
#> 180    cfb               2169                DSU
#> 181    cfb               2170               DLST
#> 182    cfb               2171                DSN
#> 183    cfb               2175               DKSN
#> 184    cfb                218                TEM
#> 185    cfb               2181               DRKE
#> 186    cfb               2184                DUQ
#> 187    cfb               2188                ESU
#> 188    cfb                219               PENN
#> 189    cfb               2191               ECNU
#> 190    cfb               2193               ETSU
#> 191    cfb               2194               ETBU
#> 192    cfb               2197                EIU
#> 193    cfb               2198                EKU
#> 194    cfb               2199                EMU
#> 195    cfb               2201               ENMU
#> 196    cfb               2202                EOU
#> 197    cfb               2205               EDBR
#> 198    cfb               2206                EDW
#> 199    cfb               2207               ECSU
#> 200    cfb                221               PITT
#> 201    cfb               2210               ELON
#> 202    cfb               2213                EHC
#> 203    cfb               2214               EMSU
#> 204    cfb                222               VILL
#> 205    cfb               2220               FAYU
#> 206    cfb               2221               FDUF
#> 207    cfb               2222               FRST
#> 208    cfb               2224                 UF
#> 209    cfb               2226                FAU
#> 210    cfb               2229                FIU
#> 211    cfb                223               WCHT
#> 212    cfb               2230                FOR
#> 213    cfb               2231               FHSU
#> 214    cfb               2232               FVSU
#> 215    cfb               2233               FRKL
#> 216    cfb               2234                FMC
#> 217    cfb               2237               FLWC
#> 218    cfb               2241               GWEB
#> 219    cfb               2242                GEN
#> 220    cfb               2244                GMU
#> 221    cfb               2245               GTKY
#> 222    cfb               2247               GAST
#> 223    cfb               2248               GTYB
#> 224    cfb               2249               GVLS
#> 225    cfb                225               BRWN
#> 226    cfb               2254          GRANDVIEW
#> 227    cfb               2256               GRNB
#> 228    cfb               2257               GRNV
#> 229    cfb               2258               GLFD
#> 230    cfb               2261               HAMP
#> 231    cfb               2262               HNVR
#> 232    cfb               2264               HARD
#> 233    cfb                227                URI
#> 234    cfb               2271               HSTU
#> 235    cfb               2273               HLDL
#> 236    cfb               2274               HIRM
#> 237    cfb               2277                HCU
#> 238    cfb                228               CLEM
#> 239    cfb               2280               HUSS
#> 240    cfb               2283               BNIL
#> 241    cfb               2286               ILLC
#> 242    cfb               2287               ILST
#> 243    cfb               2291                IUP
#> 244    cfb               2292               INDY
#> 245    cfb               2294               IOWA
#> 246    cfb               2296               JKST
#> 247    cfb                 23               SJSU
#> 248    cfb               2302                JCU
#> 249    cfb               2304               JCSU
#> 250    cfb               2305                 KU
#> 251    cfb               2306                KSU
#> 252    cfb               2309               KENT
#> 253    cfb                231                FUR
#> 254    cfb               2310               KYSU
#> 255    cfb               2315               KUTZ
#> 256    cfb               2316                KWC
#> 257    cfb               2318                ULV
#> 258    cfb               2320                LAM
#> 259    cfb               2323               LANE
#> 260    cfb               2324               LNGT
#> 261    cfb               2329                LEH
#> 262    cfb                233               SDAK
#> 263    cfb               2331               LENR
#> 264    cfb               2333                 LC
#> 265    cfb               2335                LIB
#> 266    cfb               2339               LNPA
#> 267    cfb               2341                LIU
#> 268    cfb               2348                 LT
#> 269    cfb                235                MEM
#> 270    cfb               2354               LYCO
#> 271    cfb               2359                MAC
#> 272    cfb                236                UTC
#> 273    cfb               2362               MNCH
#> 274    cfb               2364               MNST
#> 275    cfb               2365               MNFD
#> 276    cfb               2368               MRST
#> 277    cfb               2369                MHU
#> 278    cfb                237               UNNY
#> 279    cfb               2371                MHB
#> 280    cfb               2373               MCTN
#> 281    cfb               2377                MCN
#> 282    cfb                238                VAN
#> 283    cfb               2382                MER
#> 284    cfb               2383                MMA
#> 285    cfb               2385               MERC
#> 286    cfb                239                BAY
#> 287    cfb               2390                MIA
#> 288    cfb               2392                MTU
#> 289    cfb               2393               MTSU
#> 290    cfb               2394               MIDB
#> 291    cfb               2396               MILE
#> 292    cfb               2398               MLSP
#> 293    cfb               2399               MNMO
#> 294    cfb                 24               STAN
#> 295    cfb               2400               MVSU
#> 296    cfb               2402               MS&T
#> 297    cfb               2403               MSSU
#> 298    cfb               2405               MONM
#> 299    cfb                241                MCM
#> 300    cfb               2413               MORE
#> 301    cfb               2415               MORG
#> 302    cfb               2416               MNGS
#> 303    cfb               2419                MSJ
#> 304    cfb                242               RICE
#> 305    cfb               2422               MUHL
#> 306    cfb               2424               NMHU
#> 307    cfb               2426               NAVY
#> 308    cfb               2428               NCCU
#> 309    cfb               2429                CLT
#> 310    cfb               2433                ULM
#> 311    cfb               2438               NEBK
#> 312    cfb               2439               UNLV
#> 313    cfb               2440                NEV
#> 314    cfb               2441               NHVN
#> 315    cfb               2442               TCNJ
#> 316    cfb               2444               NBRY
#> 317    cfb               2447               NICH
#> 318    cfb               2448               NCAT
#> 319    cfb               2449               NDSU
#> 320    cfb                245               TA&M
#> 321    cfb               2450               NORF
#> 322    cfb               2453                UNA
#> 323    cfb               2458               UNCO
#> 324    cfb               2459                NIU
#> 325    cfb                246                JUN
#> 326    cfb               2460                UNI
#> 327    cfb               2464                NAU
#> 328    cfb               2466               NWST
#> 329    cfb               2467               NWCH
#> 330    cfb                247               KNGS
#> 331    cfb               2477               OHDU
#> 332    cfb                248                HOU
#> 333    cfb               2483                ORE
#> 334    cfb               2486               PCLT
#> 335    cfb               2487               PACE
#> 336    cfb                249                UNT
#> 337    cfb                 25                CAL
#> 338    cfb               2502               PRST
#> 339    cfb               2504                 PV
#> 340    cfb               2506               PRES
#> 341    cfb               2508                PUG
#> 342    cfb               2509                PUR
#> 343    cfb                251                TEX
#> 344    cfb               2516                RMC
#> 345    cfb               2519               RHDS
#> 346    cfb                252                BYU
#> 347    cfb               2523                RMU
#> 348    cfb               2524                RFU
#> 349    cfb               2528                RPI
#> 350    cfb               2529                SHU
#> 351    cfb                253                SUU
#> 352    cfb               2532                SAL
#> 353    cfb               2534               SHSU
#> 354    cfb               2535                SAM
#> 355    cfb                254               UTAH
#> 356    cfb               2542                SAV
#> 357    cfb               2545               SELA
#> 358    cfb               2546               SEMO
#> 359    cfb                255               KNOX
#> 360    cfb               2551               SHAW
#> 361    cfb               2553               SEWA
#> 362    cfb               2557               USCG
#> 363    cfb               2559               SHIP
#> 364    cfb                256                JMU
#> 365    cfb               2560               SHOU
#> 366    cfb               2564               SCIA
#> 367    cfb               2567                SMU
#> 368    cfb               2568                SAR
#> 369    cfb               2569               SCST
#> 370    cfb                257               RICH
#> 371    cfb               2570               CSUP
#> 372    cfb               2571               SDST
#> 373    cfb               2572                USM
#> 374    cfb               2579                 SC
#> 375    cfb                258                UVA
#> 376    cfb               2582                SOU
#> 377    cfb               2583               SCTS
#> 378    cfb               2584                SOR
#> 379    cfb               2586               SWBU
#> 380    cfb               2587               SWMS
#> 381    cfb               2588                SWU
#> 382    cfb                259                 VT
#> 383    cfb               2591               STAM
#> 384    cfb               2595               SFIL
#> 385    cfb               2598               SFPA
#> 386    cfb                 26               UCLA
#> 387    cfb               2600               STJM
#> 388    cfb               2614                SVC
#> 389    cfb               2617                SFA
#> 390    cfb               2619               STBK
#> 391    cfb                262                LFC
#> 392    cfb               2623               MOST
#> 393    cfb               2627                TAR
#> 394    cfb               2628                TCU
#> 395    cfb                263                LOR
#> 396    cfb               2630                UTM
#> 397    cfb               2633               TENN
#> 398    cfb               2634               TNST
#> 399    cfb               2635               TNTC
#> 400    cfb               2636               UTSA
#> 401    cfb               2637               TXCL
#> 402    cfb               2638               UTEP
#> 403    cfb               2639               TXLU
#> 404    cfb                264               WASH
#> 405    cfb               2640               TXSO
#> 406    cfb               2641                TTU
#> 407    cfb               2643                CIT
#> 408    cfb               2644                THI
#> 409    cfb               2646               TMOR
#> 410    cfb               2649                TOL
#> 411    cfb                265                WSU
#> 412    cfb               2651               TRNE
#> 413    cfb               2653               TROY
#> 414    cfb               2654               TRST
#> 415    cfb               2655               TULN
#> 416    cfb               2657               TUSK
#> 417    cfb               2658               TAMK
#> 418    cfb                266               BELO
#> 419    cfb               2667               URSN
#> 420    cfb               2673               VALD
#> 421    cfb               2674                VAL
#> 422    cfb               2676                VUU
#> 423    cfb               2678                VMI
#> 424    cfb                268                LAW
#> 425    cfb               2681                WAG
#> 426    cfb               2682               WLSH
#> 427    cfb               2685               WTBG
#> 428    cfb               2686                W&J
#> 429    cfb               2687               WSBN
#> 430    cfb               2688                W&L
#> 431    cfb               2692                WEB
#> 432    cfb               2695                UWA
#> 433    cfb               2698                WGA
#> 434    cfb               2699                WLU
#> 435    cfb               2700                MCD
#> 436    cfb               2701                UMW
#> 437    cfb               2702                WNE
#> 438    cfb               2703               WNMU
#> 439    cfb               2704               WTAM
#> 440    cfb               2706               WVUT
#> 441    cfb               2707               WVSU
#> 442    cfb                271                UWO
#> 443    cfb               2710                WIU
#> 444    cfb               2711                WMU
#> 445    cfb               2714               WCOL
#> 446    cfb               2717                WCU
#> 447    cfb                272                UWP
#> 448    cfb               2721               WHIW
#> 449    cfb               2723               UWRF
#> 450    cfb               2725               WIDE
#> 451    cfb               2729                W&M
#> 452    cfb               2731                WLM
#> 453    cfb               2733               WCOH
#> 454    cfb               2736               WSSU
#> 455    cfb               2738               UWEC
#> 456    cfb                274               UMMA
#> 457    cfb               2740                UWL
#> 458    cfb               2741                WLC
#> 459    cfb               2743               UWSP
#> 460    cfb               2744               UWST
#> 461    cfb               2745                UWW
#> 462    cfb               2746               WITT
#> 463    cfb               2747                WOF
#> 464    cfb               2748                WOO
#> 465    cfb               2749                WPI
#> 466    cfb                275                WIS
#> 467    cfb               2751                WYO
#> 468    cfb               2754                YSU
#> 469    cfb               2755               GRAM
#> 470    cfb               2757               BERR
#> 471    cfb               2758               HWPU
#> 472    cfb                276               MRSH
#> 473    cfb                277                WVU
#> 474    cfb               2771               MRMK
#> 475    cfb               2776               SALV
#> 476    cfb               2779                USL
#> 477    cfb                278               FRES
#> 478    cfb               2781                BRO
#> 479    cfb               2782               NYCL
#> 480    cfb               2790               ALBI
#> 481    cfb               2800               ALMA
#> 482    cfb               2802               BUMN
#> 483    cfb               2803                BRY
#> 484    cfb               2804               CWAN
#> 485    cfb               2805               CKGA
#> 486    cfb               2808                DVU
#> 487    cfb               2810                HSU
#> 488    cfb               2812               HOPE
#> 489    cfb               2815                LIN
#> 490    cfb               2816                MCK
#> 491    cfb               2817               MSUM
#> 492    cfb               2818               MCST
#> 493    cfb                282               INST
#> 494    cfb               2822                NGU
#> 495    cfb               2823               NWOK
#> 496    cfb               2824               OPSU
#> 497    cfb               2825                QUI
#> 498    cfb               2827                ROW
#> 499    cfb               2828               SHEN
#> 500    cfb               2830               SANS
#> 501    cfb               2832               STNC
#> 502    cfb               2834               SRST
#> 503    cfb               2837               ETAM
#> 504    cfb               2838               TIFF
#> 505    cfb               2839               TUSC
#> 506    cfb                284                STO
#> 507    cfb               2842               UVAW
#> 508    cfb               2843               WCSU
#> 509    cfb               2844               WSNE
#> 510    cfb               2845               WAYN
#> 511    cfb               2848               WORU
#> 512    cfb               2849               WCPA
#> 513    cfb               2850               WHTR
#> 514    cfb               2851               WNST
#> 515    cfb               2858               CAPA
#> 516    cfb                286                NCW
#> 517    cfb               2871               KEAN
#> 518    cfb               2876               LNMO
#> 519    cfb               2880               MOBU
#> 520    cfb               2882               UNCP
#> 521    cfb               2884               NICC
#> 522    cfb               2886                NWD
#> 523    cfb               2888                OBU
#> 524    cfb               2891                RIP
#> 525    cfb               2894                SFU
#> 526    cfb               2896               SOVA
#> 527    cfb                 29               REDL
#> 528    cfb                290               GASO
#> 529    cfb               2900               STMN
#> 530    cfb               2909               WFST
#> 531    cfb                291                 MU
#> 532    cfb               2911                WJC
#> 533    cfb               2912               WPEN
#> 534    cfb               2913                BRE
#> 535    cfb               2916                UIW
#> 536    cfb               2919               MNIL
#> 537    cfb                292                RGV
#> 538    cfb               2923               POPI
#> 539    cfb               2927               SOSU
#> 540    cfb                293               VTSC
#> 541    cfb               2930               WLMT
#> 542    cfb               2938               HNTC
#> 543    cfb               2940                LIV
#> 544    cfb                295                ODU
#> 545    cfb               2951               NYMT
#> 546    cfb               2963               CWRU
#> 547    cfb               2964               CNTC
#> 548    cfb               2967               FRSU
#> 549    cfb               2968                GAC
#> 550    cfb               2969               MISE
#> 551    cfb                297                HSC
#> 552    cfb               2970                WPU
#> 553    cfb               2972               PLYM
#> 554    cfb               2974               SHEP
#> 555    cfb               2977               TCCT
#> 556    cfb               2980                OWU
#> 557    cfb               2986               FMSU
#> 558    cfb                 30                USC
#> 559    cfb                301                USD
#> 560    cfb                302                UCD
#> 561    cfb                304               IDST
#> 562    cfb                306               ILWU
#> 563    cfb               3066                CSP
#> 564    cfb               3071                NCC
#> 565    cfb                308                ASH
#> 566    cfb                309                 UL
#> 567    cfb               3101                UTU
#> 568    cfb                311                 ME
#> 569    cfb               3110               NYMS
#> 570    cfb               3112                CNU
#> 571    cfb               3162               AFST
#> 572    cfb                317               MRTT
#> 573    cfb                319               OKBU
#> 574    cfb                 32                CRU
#> 575    cfb                322                LAF
#> 576    cfb                323                MOR
#> 577    cfb               3237               HVCC
#> 578    cfb                324                CCU
#> 579    cfb               3253              COLLE
#> 580    cfb                326               TXST
#> 581    cfb                328                USU
#> 582    cfb                 33               CLBY
#> 583    cfb                330                VSU
#> 584    cfb                331                EWU
#> 585    cfb                332                MSK
#> 586    cfb                333                ALA
#> 587    cfb                336               WSCT
#> 588    cfb                338               KENN
#> 589    cfb                340                BOW
#> 590    cfb                341               FSTU
#> 591    cfb                344               MSST
#> 592    cfb                348                HAM
#> 593    cfb                349               ARMY
#> 594    cfb                351               WINU
#> 595    cfb                352                KNY
#> 596    cfb                354                UOO
#> 597    cfb                356                ILL
#> 598    cfb                359               OTTB
#> 599    cfb                 36                CSU
#> 600    cfb                365               ALFR
#> 601    cfb                366                 FC
#> 602    cfb                367               GANN
#> 603    cfb                374               STJF
#> 604    cfb                375                CSS
#> 605    cfb                379               MDAR
#> 606    cfb                 38               COLO
#> 607    cfb                386               TUTX
#> 608    cfb                388                LVC
#> 609    cfb                389                UIU
#> 610    cfb                390               UTIC
#> 611    cfb                391                OBE
#> 612    cfb                396               WCIL
#> 613    cfb                398               WILK
#> 614    cfb                399               UALB
#> 615    cfb                 40                 CC
#> 616    cfb                402               WORC
#> 617    cfb                409                CUW
#> 618    cfb                 41               CONN
#> 619    cfb                411               CHAP
#> 620    cfb                415                GFU
#> 621    cfb                417               GLDT
#> 622    cfb                418                HDX
#> 623    cfb                424               CAPU
#> 624    cfb                425                NSU
#> 625    cfb                426                UMU
#> 626    cfb                427               OHNU
#> 627    cfb                 43               YALE
#> 628    cfb                433               WCMO
#> 629    cfb                437               LKER
#> 630    cfb                446                MLC
#> 631    cfb                452               ENDC
#> 632    cfb                455               WVWC
#> 633    cfb                 46               GTWN
#> 634    cfb                 47                HOW
#> 635    cfb                471               STVS
#> 636    cfb                 48                DEL
#> 637    cfb                 49                DBQ
#> 638    cfb                490                BEN
#> 639    cfb                  5                UAB
#> 640    cfb                 50               FAMU
#> 641    cfb                509               CRWN
#> 642    cfb                512              DAKOT
#> 643    cfb                 52                FSU
#> 644    cfb                530                GRC
#> 645    cfb                548                LGC
#> 646    cfb                 55               JXST
#> 647    cfb                559               MARY
#> 648    cfb                 56               STET
#> 649    cfb                568               MINS
#> 650    cfb                 57                FLA
#> 651    cfb                 58                USF
#> 652    cfb                583                UNW
#> 653    cfb                 59                 GT
#> 654    cfb                  6                USA
#> 655    cfb                 60               MRHO
#> 656    cfb                 61                UGA
#> 657    cfb                611               SEHI
#> 658    cfb                613               SDMT
#> 659    cfb                 62                HAW
#> 660    cfb                 63                BVU
#> 661    cfb               6353               LKLD
#> 662    cfb                 65               GRNL
#> 663    cfb                 66                ISU
#> 664    cfb                 67               LUTH
#> 665    cfb                 68               BOIS
#> 666    cfb               6845                NWU
#> 667    cfb                  7                AMH
#> 668    cfb                 70               IDHO
#> 669    cfb                 72               ELMH
#> 670    cfb                 74               MILK
#> 671    cfb                 75                NPU
#> 672    cfb                 77                 NU
#> 673    cfb                 79                SIU
#> 674    cfb                  8                ARK
#> 675    cfb                 80                CHI
#> 676    cfb                 81                SPR
#> 677    cfb                 83                DPU
#> 678    cfb                 84                 IU
#> 679    cfb                 86               RHIT
#> 680    cfb                 87                 ND
#> 681    cfb                 89                WAB
#> 682    cfb                  9                ASU
#> 683    cfb                 90               PTSU
#> 684    cfb                 93                MUR
#> 685    cfb                 96                 UK
#> 686    cfb                 97                LOU
#> 687    cfb                 98                WKU
#> 688    cfb                 99                LSU
#> 689    cfb                AAC                AAC
#> 690    cfb                ACC                ACC
#> 691    cfb                ASC                ASC
#> 692    cfb    American Rivers    American Rivers
#> 693    cfb             Big 12             Big 12
#> 694    cfb            Big Sky            Big Sky
#> 695    cfb            Big Ten            Big Ten
#> 696    cfb                CAA                CAA
#> 697    cfb               CCIW               CCIW
#> 698    cfb               CIAA               CIAA
#> 699    cfb                CNE                CNE
#> 700    cfb               CUSA               CUSA
#> 701    cfb          Carolinas          Carolinas
#> 702    cfb         Centennial         Centennial
#> 703    cfb           Empire 8           Empire 8
#> 704    cfb         FBS Indep.         FBS Indep.
#> 705    cfb         FCS Indep.         FCS Indep.
#> 706    cfb              G-MAC              G-MAC
#> 707    cfb              GLIAC              GLIAC
#> 708    cfb               GLVC               GLVC
#> 709    cfb                GSC                GSC
#> 710    cfb     Great American     Great American
#> 711    cfb               HCAC               HCAC
#> 712    cfb                Ivy                Ivy
#> 713    cfb                LSC                LSC
#> 714    cfb           Landmark           Landmark
#> 715    cfb     Liberty League     Liberty League
#> 716    cfb                MAC                MAC
#> 717    cfb             MASCAC             MASCAC
#> 718    cfb               MEAC               MEAC
#> 719    cfb                MEC                MEC
#> 720    cfb               MIAA               MIAA
#> 721    cfb          MIAA (MI)          MIAA (MI)
#> 722    cfb               MIAC               MIAC
#> 723    cfb               MVFC               MVFC
#> 724    cfb    Middle Atlantic    Middle Atlantic
#> 725    cfb Midwest Conference Midwest Conference
#> 726    cfb      Mountain West      Mountain West
#> 727    cfb               NACC               NACC
#> 728    cfb               NCAA               NCAA
#> 729    cfb               NCAC               NCAC
#> 730    cfb               NE10               NE10
#> 731    cfb                NEC                NEC
#> 732    cfb             NESCAC             NESCAC
#> 733    cfb             NEWMAC             NEWMAC
#> 734    cfb               NJAC               NJAC
#> 735    cfb               NSIC               NSIC
#> 736    cfb                NWC                NWC
#> 737    cfb                OAC                OAC
#> 738    cfb               ODAC               ODAC
#> 739    cfb                OVC                OVC
#> 740    cfb                PAC                PAC
#> 741    cfb               PSAC               PSAC
#> 742    cfb             Pac-12             Pac-12
#> 743    cfb            Patriot            Patriot
#> 744    cfb            Pioneer            Pioneer
#> 745    cfb               RMAC               RMAC
#> 746    cfb                SAA                SAA
#> 747    cfb               SCAC               SCAC
#> 748    cfb              SCIAC              SCIAC
#> 749    cfb                SEC                SEC
#> 750    cfb               SIAC               SIAC
#> 751    cfb               SWAC               SWAC
#> 752    cfb              SoCon              SoCon
#> 753    cfb          Southland          Southland
#> 754    cfb           Sun Belt           Sun Belt
#> 755    cfb               UMAC               UMAC
#> 756    cfb          USA South          USA South
#> 757    cfb                WAC                WAC
#> 758    cfb               WIAC               WIAC
#>                                                        name         short_name
#> 1                                         Eureka Red Devils             Eureka
#> 2                                  Centenary (LA) Gentlemen     Centenary (LA)
#> 3                                      Erskine Flying Fleet            Erskine
#> 4                                     Boston College Eagles     Boston College
#> 5                                      Holy Cross Crusaders         Holy Cross
#> 6                                           Harvard Crimson            Harvard
#> 7                                             MIT Engineers                MIT
#> 8                                   Colorado Mesa Mavericks      Colorado Mesa
#> 9                                  Mass Maritime Buccaneers      Mass Maritime
#> 10                                   West Florida Argonauts       West Florida
#> 11                                 UT Permian Basin Falcons     UT Prmian Basn
#> 12                                       Davenport Panthers          Davenport
#> 13                                            Dean Bulldogs               Dean
#> 14                                      St. Andrews Knights         St Andrews
#> 15                                   Alvernia Golden Wolves           Alvernia
#> 16                                  New England Nor'easters        New England
#> 17                                             Tufts Jumbos              Tufts
#> 18                                   Franklin Pierce Ravens     Frnklin Pierce
#> 19                                       Wheeling Cardinals           Wheeling
#> 20                                  Massachusetts Minutemen              UMass
#> 21                                  Fitchburg State Falcons       Fitchburg St
#> 22                                  Johns Hopkins Blue Jays      Johns Hopkins
#> 23                                            Towson Tigers             Towson
#> 24                                         Arizona Wildcats            Arizona
#> 25                                       Maryland Terrapins           Maryland
#> 26                                            Bates Bobcats              Bates
#> 27                                          Barton Bulldogs             Barton
#> 28                                          Keystone Giants           Keystone
#> 29                                 North American Stallions         N American
#> 30                                         Augsburg Auggies           Augsburg
#> 31                                  Lincoln (CA) Oaklanders       Lincoln (CA)
#> 32                                 Bluefield State Big Blue       Bluefield St
#> 33                                Grand Valley State Lakers       Grand Val St
#> 34                                            Hilbert Hawks            Hilbert
#> 35                                        Kalamazoo Hornets          Kalamazoo
#> 36                                              Post Eagles               Post
#> 37                                  Michigan State Spartans        Michigan St
#> 38                                           Eastern Eagles            Eastern
#> 39                               Northern Michigan Wildcats         N Michigan
#> 40                           Saginaw Valley State Cardinals     Saginaw Valley
#> 41                                    Anderson (SC) Trojans      Anderson (SC)
#> 42                                           Calvin Knights             Calvin
#> 43                                        Cal Poly Mustangs           Cal Poly
#> 44                                      Michigan Wolverines           Michigan
#> 45                                Wayne State (MI) Warriors      Wayne St (MI)
#> 46                                    Bemidji State Beavers         Bemidji St
#> 47                                            St. Olaf Oles            St Olaf
#> 48                                Minnesota Duluth Bulldogs        Minn Duluth
#> 49                                 Minnesota Golden Gophers          Minnesota
#> 50                                Missouri Western Griffons         MO Western
#> 51                        Northwest Missouri State Bearcats     NW Missouri St
#> 52                                          Missouri Tigers           Missouri
#> 53                               Washington St. Louis Bears      Wash St Louis
#> 54                                          Ole Miss Rebels           Ole Miss
#> 55                                    Grove City Wolverines         Grove City
#> 56                                    Montana State Bobcats         Montana St
#> 57                                        Montana Grizzlies            Montana
#> 58                                         Duke Blue Devils               Duke
#> 59                                    East Carolina Pirates      East Carolina
#> 60                                        NC State Wolfpack           NC State
#> 61                                 North Carolina Tar Heels     North Carolina
#> 62                                Wake Forest Demon Deacons        Wake Forest
#> 63                              North Dakota Fighting Hawks       North Dakota
#> 64                                     Nebraska Cornhuskers           Nebraska
#> 65                                      Dartmouth Big Green          Dartmouth
#> 66                                 Sacramento State Hornets      Sacramento St
#> 67                                   New Hampshire Wildcats      New Hampshire
#> 68                                           Hamline Pipers            Hamline
#> 69                                         Princeton Tigers          Princeton
#> 70                                  Rutgers Scarlet Knights            Rutgers
#> 71                                  New Mexico State Aggies      New Mexico St
#> 72                                         New Mexico Lobos         New Mexico
#> 73                             Claremont Mudd Scripps Stags      Claremont-M-S
#> 74                                           Columbia Lions           Columbia
#> 75                                          Cornell Big Red            Cornell
#> 76                                           Hartwick Hawks           Hartwick
#> 77                                         Hobart Statesmen             Hobart
#> 78                                           Ithaca Bombers             Ithaca
#> 79                                  Bridgewater State Bears     Bridgewater St
#> 80                                          Syracuse Orange           Syracuse
#> 81                            Rochester (NY) Yellow Jackets     Rochester (NY)
#> 82                           Baldwin Wallace Yellow Jackets       Baldwin Wall
#> 83                                    Bowling Green Falcons      Bowling Green
#> 84                          Defiance College Yellow Jackets           Defiance
#> 85                               Heidelberg Student Princes         Heidelberg
#> 86                                      Miami (OH) RedHawks           Miami OH
#> 87                                      Ohio State Buckeyes         Ohio State
#> 88                                             Ohio Bobcats               Ohio
#> 89                            Northeastern State RiverHawks           NE State
#> 90                                   Oklahoma State Cowboys        Oklahoma St
#> 91                 Southeastern Oklahoma State Savage Storm     SE Oklahoma St
#> 92                                            Auburn Tigers             Auburn
#> 93                          Southern Nazarene Crimson Storm         S Nazarene
#> 94                               Abilene Christian Wildcats     Abilene Chrstn
#> 95                                    Adams State Grizzlies           Adams St
#> 96                                          Adrian Bulldogs             Adrian
#> 97                                        Air Force Falcons          Air Force
#> 98                                               Akron Zips              Akron
#> 99                                         Oklahoma Sooners           Oklahoma
#> 100                                    Alabama A&M Bulldogs        Alabama A&M
#> 101                                   Alabama State Hornets         Alabama St
#> 102                                Albany State Golden Rams          Albany St
#> 103                                          Albright Lions           Albright
#> 104                                     Alcorn State Braves          Alcorn St
#> 105                                        Allegheny Gators          Allegheny
#> 106                                    Allen Yellow Jackets              Allen
#> 107                                  Tulsa Golden Hurricane              Tulsa
#> 108                   American International Yellow Jackets     American Int'l
#> 109                                    Anderson (IN) Ravens      Anderson (IN)
#> 110                                       Angelo State Rams          Angelo St
#> 111                                  App State Mountaineers          App State
#> 112                        Arkansas Monticello Boll Weevils      UA Monticello
#> 113                        Arkansas-Pine Bluff Golden Lions      AR-Pine Bluff
#> 114                                       Linfield Wildcats           Linfield
#> 115                               Arkansas State Red Wolves        Arkansas St
#> 116                               Arkansas Tech Wonder Boys      Arkansas Tech
#> 117                                   Assumption Greyhounds         Assumption
#> 118                                    Oregon State Beavers          Oregon St
#> 119                                  Augustana (IL) Vikings     Augustana (IL)
#> 120                                  Augustana (SD) Vikings     Augustana (SD)
#> 121                                         Aurora Spartans             Aurora
#> 122                                            Austin 'Roos             Austin
#> 123                                   Austin Peay Governors        Austin Peay
#> 124                                         Averett Cougars            Averett
#> 125                                   Azusa Pacific Cougars      Azusa Pacific
#> 126                                     Pacific (OR) Boxers       Pacific (OR)
#> 127                                    Ball State Cardinals         Ball State
#> 128                                        Belhaven Blazers           Belhaven
#> 129                                         Bentley Falcons            Bentley
#> 130                                      Bethany (WV) Bison       Bethany (WV)
#> 131                                    Bethel (TN) Wildcats        Bethel (TN)
#> 132                                Bethune-Cookman Wildcats            Bethune
#> 133                        Black Hills State Yellow Jackets     Black Hills St
#> 134                                      Bloomsburg Huskies         Bloomsburg
#> 135                                        Bluffton Beavers           Bluffton
#> 136                                    Bowie State Bulldogs           Bowie St
#> 137                                      Bridgewater Eagles        Bridgewater
#> 138                                          Bucknell Bison           Bucknell
#> 139                                           Buffalo Bulls            Buffalo
#> 140                                   Buffalo State Bengals         Buffalo St
#> 141                                         Butler Bulldogs             Butler
#> 142                                  Lock Haven Bald Eagles         Lock Haven
#> 143                                   Cal Lutheran Kingsmen       Cal Lutheran
#> 144                                Campbell Fighting Camels           Campbell
#> 145                                  San Diego State Aztecs       San Diego St
#> 146                                  Millersville Marauders       Millersville
#> 147                                        Carleton Knights           Carleton
#> 148                                 Carnegie Mellon Tartans        Carn Mellon
#> 149                                    Carson Newman Eagles      Carson Newman
#> 150                                      Carthage Firebirds           Carthage
#> 151                                         Catawba Indians            Catawba
#> 152                                      Catholic Cardinals           Catholic
#> 153                                  Central Arkansas Bears         C Arkansas
#> 154                         Central Connecticut Blue Devils      C Connecticut
#> 155                                             UCF Knights                UCF
#> 156                              Central Michigan Chippewas         C Michigan
#> 157                                  Central Missouri Mules         C Missouri
#> 158                                 Central State Marauders         Central St
#> 159                             Central Washington Wildcats       C Washington
#> 160                                         Centre Colonels             Centre
#> 161                               Central Oklahoma Bronchos         C Oklahoma
#> 162                                    Chadron State Eagles         Chadron St
#> 163                          Charleston Southern Buccaneers      Charleston So
#> 164                           Charleston (WV) Golden Eagles      Charleston WV
#> 165                                Penn State Nittany Lions         Penn State
#> 166                                   Chicago State Cougars         Chicago St
#> 167                                     Cincinnati Bearcats         Cincinnati
#> 168                                   Clarion Golden Eagles            Clarion
#> 169                                             Coe Kohawks                Coe
#> 170                                         Colgate Raiders            Colgate
#> 171                     Colorado School of Mines Orediggers     Colorado Mines
#> 172                                  Concord Mountain Lions            Concord
#> 173                                  Slippery Rock The Rock      Slippery Rock
#> 174                               Concordia Chicago Cougars      Concordia Chi
#> 175                                  Concordia (MN) Cobbers     Concordia (MN)
#> 176                                       Cornell (IA) Rams       Cornell (IA)
#> 177                                 Susquehanna River Hawks        Susquehanna
#> 178                                       Davidson Wildcats           Davidson
#> 179                                           Dayton Flyers             Dayton
#> 180                                  Delaware State Hornets        Delaware St
#> 181                                   Delta State Statesmen           Delta St
#> 182                                         Denison Big Red            Denison
#> 183                                    Dickinson Red Devils          Dickinson
#> 184                                             Temple Owls             Temple
#> 185                                          Drake Bulldogs              Drake
#> 186                                          Duquesne Dukes           Duquesne
#> 187                               East Stroudsburg Warriors      E Stroudsburg
#> 188                                    Pennsylvania Quakers               Penn
#> 189                                     East Central Tigers       East Central
#> 190                         East Tennessee State Buccaneers               ETSU
#> 191                               East Texas Baptist Tigers       E TX Baptist
#> 192                               Eastern Illinois Panthers         E Illinois
#> 193                               Eastern Kentucky Colonels         E Kentucky
#> 194                                 Eastern Michigan Eagles         E Michigan
#> 195                           Eastern New Mexico Greyhounds         Eastern NM
#> 196                                          Eastern Oregon           E Oregon
#> 197                                 Edinboro Fighting Scots           Edinboro
#> 198                                    Edward Waters Tigers      Edward Waters
#> 199                            Elizabeth City State Vikings     Elizabeth City
#> 200                                     Pittsburgh Panthers               Pitt
#> 201                                            Elon Phoenix               Elon
#> 202                                     Emory & Henry Wasps      Emory & Henry
#> 203                                   Emporia State Hornets         Emporia St
#> 204                                      Villanova Wildcats          Villanova
#> 205                              Fayetteville State Broncos       Fay'ville St
#> 206                                      FDU Florham Devils        FDU Florham
#> 207                                   Ferris State Bulldogs          Ferris St
#> 208                                          Findlay Oilers            Findlay
#> 209                                   Florida Atlantic Owls                FAU
#> 210                          Florida International Panthers                FIU
#> 211                                West Chester Golden Rams       West Chester
#> 212                                            Fordham Rams            Fordham
#> 213                                        Fort Hays Tigers          Fort Hays
#> 214                              Fort Valley State Wildcats     Fort Valley St
#> 215                                      Franklin Grizzlies           Franklin
#> 216                           Franklin & Marshall Diplomats     Franklin Marsh
#> 217                                     Fort Lewis Skyhawks         Fort Lewis
#> 218                           Gardner-Webb Runnin' Bulldogs       Gardner-Webb
#> 219                                 Geneva Golden Tornadoes             Geneva
#> 220                        George Mason University Patriots       George Mason
#> 221                                  Georgetown (KY) Tigers      Georgetown KY
#> 222                                  Georgia State Panthers         Georgia St
#> 223                                      Gettysburg Bullets         Gettysburg
#> 224                                Glenville State Pioneers       Glenville St
#> 225                                             Brown Bears              Brown
#> 226                                      Des Moines Vikings         Grand View
#> 227                                        Greensboro Pride         Greensboro
#> 228                                     Greenville Panthers         Greenville
#> 229                                        Guilford Quakers           Guilford
#> 230                                         Hampton Pirates            Hampton
#> 231                                        Hanover Panthers            Hanover
#> 232                                          Harding Bisons            Harding
#> 233                                       Rhode Island Rams       Rhode Island
#> 234                                 Henderson State Reddies       Henderson St
#> 235                                      Hillsdale Chargers          Hillsdale
#> 236                                          Hiram Terriers              Hiram
#> 237                               Houston Christian Huskies      Hou Christian
#> 238                                          Clemson Tigers            Clemson
#> 239                                           Husson Eagles             Husson
#> 240                                 Benedictine (IL) Eagles     Benedictine IL
#> 241                               Illinois College Blueboys       Illinois Col
#> 242                                 Illinois State Redbirds        Illinois St
#> 243                           IU Pennsylvania Crimson Hawks            IU Penn
#> 244                                 Indianapolis Greyhounds       Indianapolis
#> 245                                           Iowa Hawkeyes               Iowa
#> 246                                    Jackson State Tigers         Jackson St
#> 247                                 San José State Spartans        San José St
#> 248                               John Carroll Blue Streaks       John Carroll
#> 249                           Johnson C. Smith Golden Bulls     Johnson C Smth
#> 250                                         Kansas Jayhawks             Kansas
#> 251                                   Kansas State Wildcats          Kansas St
#> 252                               Kent State Golden Flashes         Kent State
#> 253                                         Furman Paladins             Furman
#> 254                               Kentucky State Thorobreds        Kentucky St
#> 255                                   Kutztown Golden Bears           Kutztown
#> 256                              Kentucky Wesleyan Panthers        KY Wesleyan
#> 257                                       La Verne Leopards           La Verne
#> 258                                         Lamar Cardinals              Lamar
#> 259                                    Lane College Dragons       Lane College
#> 260                                          Langston Lions           Langston
#> 261                                   Lehigh Mountain Hawks             Lehigh
#> 262                                    South Dakota Coyotes       South Dakota
#> 263                                      Lenoir Rhyne Bears       Lenoir Rhyne
#> 264                              Lewis & Clark River Otters      Lewis & Clark
#> 265                                          Liberty Flames            Liberty
#> 266                                      Lincoln (PA) Lions       Lincoln (PA)
#> 267                           Long Island University Sharks        Long Island
#> 268                                 Louisiana Tech Bulldogs     Louisiana Tech
#> 269                                          Memphis Tigers            Memphis
#> 270                                       Lycoming Warriors           Lycoming
#> 271                                        Macalester Scots         Macalester
#> 272                                        Chattanooga Mocs        Chattanooga
#> 273                                     Manchester Spartans         Manchester
#> 274                               Minnesota State Mavericks       Minnesota St
#> 275                                  Mansfield Mountaineers          Mansfield
#> 276                                        Marist Red Foxes             Marist
#> 277                                         Mars Hill Lions          Mars Hill
#> 278                                   Union Garnet Chargers              Union
#> 279                            Mary Hardin Baylor Crusaders        Mary Hardin
#> 280                                    Maryville (TN) Scots     Maryville (TN)
#> 281                                         McNeese Cowboys            McNeese
#> 282                                   Vanderbilt Commodores         Vanderbilt
#> 283                                            Mercer Bears             Mercer
#> 284                                Merchant Marine Mariners       Merch Marine
#> 285                                       Mercyhurst Lakers         Mercyhurst
#> 286                                            Baylor Bears             Baylor
#> 287                                        Miami Hurricanes              Miami
#> 288                                   Michigan Tech Huskies      Michigan Tech
#> 289                           Middle Tennessee Blue Raiders               MTSU
#> 290                                     Middlebury Panthers         Middlebury
#> 291                                      Miles Golden Bears              Miles
#> 292                                         Millsaps Majors           Millsaps
#> 293                                Minnesota Morris Cougars        Minn Morris
#> 294                                       Stanford Cardinal           Stanford
#> 295                   Mississippi Valley State Delta Devils     Miss Valley St
#> 296                                     Missouri S&T Miners       Missouri S&T
#> 297                           Missouri Southern State Lions     Missouri So St
#> 298                                          Monmouth Hawks           Monmouth
#> 299                                       McMurry War Hawks            McMurry
#> 300                                   Morehead State Eagles        Morehead St
#> 301                                      Morgan State Bears          Morgan St
#> 302                                      Morningside Chiefs        Morningside
#> 303                                   Mount St Joseph Lions       Mt St Joseph
#> 304                                               Rice Owls               Rice
#> 305                                        Muhlenberg Mules         Muhlenberg
#> 306                            New Mexico Highlands Cowboys       NM Highlands
#> 307                                         Navy Midshipmen               Navy
#> 308                           North Carolina Central Eagles         NC Central
#> 309                                         Charlotte 49ers          Charlotte
#> 310                                      UL Monroe Warhawks          UL Monroe
#> 311                                 Nebraska Kearney Lopers         NE Kearney
#> 312                                             UNLV Rebels               UNLV
#> 313                                        Nevada Wolf Pack             Nevada
#> 314                                      New Haven Chargers          New Haven
#> 315                         The College of New Jersey Lions      College of NJ
#> 316                                         Newberry Wolves           Newberry
#> 317                                       Nicholls Colonels           Nicholls
#> 318                               North Carolina A&T Aggies             NC A&T
#> 319                                North Dakota State Bison        N Dakota St
#> 320                                        Texas A&M Aggies          Texas A&M
#> 321                                  Norfolk State Spartans         Norfolk St
#> 322                                     North Alabama Lions      North Alabama
#> 323                                 Northern Colorado Bears         N Colorado
#> 324                               Northern Illinois Huskies         N Illinois
#> 325                                          Juniata Eagles            Juniata
#> 326                                  Northern Iowa Panthers      Northern Iowa
#> 327                            Northern Arizona Lumberjacks          N Arizona
#> 328                               Northwestern State Demons       N'Western St
#> 329                                          Norwich Cadets            Norwich
#> 330                                         King's Monarchs             King's
#> 331                                 Ohio Dominican Panthers     Ohio Dominican
#> 332                                         Houston Cougars            Houston
#> 333                                            Oregon Ducks             Oregon
#> 334                                  Pacific Lutheran Lutes       Pac Lutheran
#> 335                                            Pace Setters               Pace
#> 336                                  North Texas Mean Green        North Texas
#> 337                                 California Golden Bears         California
#> 338                                  Portland State Vikings        Portland St
#> 339                               Prairie View A&M Panthers       Prairie View
#> 340                                  Presbyterian Blue Hose       Presbyterian
#> 341                                     Puget Sound Loggers        Puget Sound
#> 342                                     Purdue Boilermakers             Purdue
#> 343                                         Texas Longhorns              Texas
#> 344                           Randolph Macon Yellow Jackets     Randolph Macon
#> 345                                             Rhodes Lynx             Rhodes
#> 346                                             BYU Cougars                BYU
#> 347                                 Robert Morris Colonials      Robert Morris
#> 348                                        Rockford Regents           Rockford
#> 349                                    Rensselaer Engineers         Rensselaer
#> 350                                   Sacred Heart Pioneers       Sacred Heart
#> 351                              Southern Utah Thunderbirds      Southern Utah
#> 352                                     Salisbury Sea Gulls          Salisbury
#> 353                                    Sam Houston Bearkats        Sam Houston
#> 354                                        Samford Bulldogs            Samford
#> 355                                               Utah Utes               Utah
#> 356                                   Savannah State Tigers        Savannah St
#> 357                                      SE Louisiana Lions       SE Louisiana
#> 358                       Southeast Missouri State Redhawks        SE Missouri
#> 359                                       Knox Prairie Fire               Knox
#> 360                                              Shaw Bears               Shaw
#> 361                                          Sewanee Tigers            Sewanee
#> 362                                       Coast Guard Bears        Coast Guard
#> 363                                    Shippensburg Raiders       Shippensburg
#> 364                                     James Madison Dukes      James Madison
#> 365                                           Shorter Hawks            Shorter
#> 366                                      Simpson (IA) Storm       Simpson (IA)
#> 367                                            SMU Mustangs                SMU
#> 368                            Southern Arkansas Muleriders         S Arkansas
#> 369                           South Carolina State Bulldogs           SC State
#> 370                                        Richmond Spiders           Richmond
#> 371                                CSU Pueblo ThunderWolves         CSU Pueblo
#> 372                          South Dakota State Jackrabbits        S Dakota St
#> 373                             Southern Miss Golden Eagles      Southern Miss
#> 374                                South Carolina Gamecocks     South Carolina
#> 375                                      Virginia Cavaliers           Virginia
#> 376                                        Southern Jaguars           Southern
#> 377                         Southern Connecticut State Owls          S Conn St
#> 378                                 Southern Oregon Raiders           S Oregon
#> 379                              Southwest Baptist Bearcats         SW Baptist
#> 380                      Southwest Minnesota State Mustangs         SW Minn St
#> 381                                  Southwestern U Pirates       Southwestern
#> 382                                    Virginia Tech Hokies      Virginia Tech
#> 383                               St. Ambrose Fighting Bees         St Ambrose
#> 384                        St. Francis (IL) Fighting Saints      St Francis IL
#> 385                                 Saint Francis Red Flash      Saint Francis
#> 386                                             UCLA Bruins               UCLA
#> 387                              Saint John's (MN) Johnnies      St Johns (MN)
#> 388                                  Saint Vincent Bearcats      Saint Vincent
#> 389                           Stephen F. Austin Lumberjacks          SF Austin
#> 390                                   Stony Brook Seawolves        Stony Brook
#> 391                                   Lake Forest Foresters        Lake Forest
#> 392                                    Missouri State Bears        Missouri St
#> 393                                   Tarleton State Texans        Tarleton St
#> 394                                        TCU Horned Frogs                TCU
#> 395                                           Loras Duhawks              Loras
#> 396                                      UT Martin Skyhawks          UT Martin
#> 397                                    Tennessee Volunteers          Tennessee
#> 398                                  Tennessee State Tigers       Tennessee St
#> 399                            Tennessee Tech Golden Eagles     Tennessee Tech
#> 400                                        UTSA Roadrunners               UTSA
#> 401                                    Texas College Steers      Texas College
#> 402                                             UTEP Miners               UTEP
#> 403                                 Texas Lutheran Bulldogs     Texas Lutheran
#> 404                                      Washington Huskies         Washington
#> 405                                   Texas Southern Tigers     Texas Southern
#> 406                                  Texas Tech Red Raiders         Texas Tech
#> 407                                    The Citadel Bulldogs        The Citadel
#> 408                                           Thiel Tomcats              Thiel
#> 409                                      Thomas More Saints        Thomas More
#> 410                                          Toledo Rockets             Toledo
#> 411                                Washington State Cougars      Washington St
#> 412                                           Trine Thunder              Trine
#> 413                                            Troy Trojans               Troy
#> 414                                   Truman State Bulldogs          Truman St
#> 415                                       Tulane Green Wave             Tulane
#> 416                                  Tuskegee Golden Tigers           Tuskegee
#> 417                          Texas A&M-Kingsville Javelinas     TAMU-Kingsvlle
#> 418                                       Beloit Buccaneers             Beloit
#> 419                                           Ursinus Bears            Ursinus
#> 420                                  Valdosta State Blazers        Valdosta St
#> 421                                      Valparaiso Beacons         Valparaiso
#> 422                                 Virginia Union Panthers     Virginia Union
#> 423                                             VMI Keydets                VMI
#> 424                                        Lawrence Vikings           Lawrence
#> 425                                         Wagner Seahawks             Wagner
#> 426                                         Walsh Cavaliers              Walsh
#> 427                                        Wartburg Knights           Wartburg
#> 428                       Washington & Jefferson Presidents        Wash & Jeff
#> 429                                       Washburn Ichabods           Washburn
#> 430                             Washington and Lee Generals       Wash and Lee
#> 431                                    Weber State Wildcats           Weber St
#> 432                                     West Alabama Tigers       West Alabama
#> 433                                     West Georgia Wolves       West Georgia
#> 434                                West Liberty Hilltoppers       West Liberty
#> 435                                   McDaniel Green Terror           McDaniel
#> 436                                Montana Western Bulldogs         MT Western
#> 437                        Western New England Golden Bears      W New England
#> 438                             Western New Mexico Mustangs         Western NM
#> 439                                West Texas A&M Buffaloes     West Texas A&M
#> 440                                   WVU Tech Golden Bears           WVU Tech
#> 441                      West Virginia State Yellow Jackets      W Virginia St
#> 442                                Wisconsin Oshkosh Titans         UW-Oshkosh
#> 443                           Western Illinois Leathernecks         W Illinois
#> 444                                Western Michigan Broncos         W Michigan
#> 445                           Western Colorado Mountaineers         W Colorado
#> 446                             Western Carolina Catamounts         W Carolina
#> 447                          Wisconsin Platteville Pioneers     UW-Platteville
#> 448                                       Whitworth Pirates          Whitworth
#> 449                           Wisconsin River Falls Falcons     UW-River Falls
#> 450                                           Widener Pride            Widener
#> 451                                    William & Mary Tribe     William & Mary
#> 452                                           Williams Ephs           Williams
#> 453                        Wilmington (OH) Fightin' Quakers      Wilmington OH
#> 454                                Winston-Salem State Rams      Winston-Salem
#> 455                           Wisconsin Eau Claire Blugolds      UW-Eau Claire
#> 456                                 Maine Maritime Mariners     Maine Maritime
#> 457                              Wisconsin La Crosse Eagles       UW-La Crosse
#> 458                             Wisconsin Lutheran Warriors      Wisc Lutheran
#> 459                        Wisconsin Stevens Point Pointers      UW-Stevens Pt
#> 460                             Wisconsin Stout Blue Devils           UW-Stout
#> 461                           Wisconsin Whitewater Warhawks      UW-Whitewater
#> 462                                       Wittenberg Tigers         Wittenberg
#> 463                                        Wofford Terriers            Wofford
#> 464                                  Wooster Fighting Scots            Wooster
#> 465                                           WPI Engineers                WPI
#> 466                                       Wisconsin Badgers          Wisconsin
#> 467                                         Wyoming Cowboys            Wyoming
#> 468                               Youngstown State Penguins      Youngstown St
#> 469                                        Grambling Tigers          Grambling
#> 470                                           Berry Vikings              Berry
#> 471                             Howard Payne Yellow Jackets       Howard Payne
#> 472                                Marshall Thundering Herd           Marshall
#> 473                              West Virginia Mountaineers      West Virginia
#> 474                                      Merrimack Warriors          Merrimack
#> 475                                   Salve Regina Seahawks       Salve Regina
#> 476                                     St. Lawrence Saints        St Lawrence
#> 477                                   Fresno State Bulldogs          Fresno St
#> 478                                 Brockport Golden Eagles          Brockport
#> 479                               SUNY Cortland Red Dragons      SUNY Cortland
#> 480                                          Albion Britons             Albion
#> 481                                              Alma Scots               Alma
#> 482                                      Bethel (MN) Royals        Bethel (MN)
#> 483                                         Bryant Bulldogs             Bryant
#> 484                                            Chowan Hawks             Chowan
#> 485                                  Clark Atlanta Panthers         Clark (GA)
#> 486                                  Delaware Valley Aggies            Del Val
#> 487                                  Hardin Simmons Cowboys     Hardin Simmons
#> 488                                    Hope Flying Dutchmen               Hope
#> 489                                        Lindenwood Lions         Lindenwood
#> 490                                      McKendree Bearcats          McKendree
#> 491                           Minnesota St Moorhead Dragons      Minn Moorhead
#> 492                               Montclair State Red Hawks          Montclair
#> 493                                 Indiana State Sycamores         Indiana St
#> 494                           North Greenville Trailblazers       N Greenville
#> 495                               Northwestern (OK) Rangers     N'Western (OK)
#> 496                               Oklahoma Panhandle Aggies       OK Panhandle
#> 497                                            Quincy Hawks             Quincy
#> 498                                             Rowan Profs              Rowan
#> 499                                      Shenandoah Hornets         Shenandoah
#> 500                                      Saint Anselm Hawks       Saint Anselm
#> 501                               St. Norbert Green Knights         St Norbert
#> 502                                    Sul Ross State Lobos        Sul Ross St
#> 503                                    East Texas A&M Lions     East Texas A&M
#> 504                                          Tiffin Dragons             Tiffin
#> 505                                       Tusculum Pioneers           Tusculum
#> 506                                      Stonehill Skyhawks          Stonehill
#> 507                                      UVA Wise Cavaliers           UVA Wise
#> 508                        Western Connecticut State Wolves           WestConn
#> 509                               Wayne State (NE) Wildcats      Wayne St (NE)
#> 510                               Waynesburg Yellow Jackets         Waynesburg
#> 511                                   Western Oregon Wolves        West Oregon
#> 512                                 Westminster (PA) Titans     Westminster PA
#> 513                                          Whittier Poets           Whittier
#> 514                                   Winona State Warriors          Winona St
#> 515                                 California (PA) Vulcans           Cal (PA)
#> 516                North Carolina Wesleyan Battling Bishops        NC Wesleyan
#> 517                                            Kean Cougars               Kean
#> 518                                Lincoln (MO) Blue Tigers       Lincoln (MO)
#> 519                               Missouri Baptist Spartans      Missouri Bapt
#> 520                                     UNC Pembroke Braves       UNC Pembroke
#> 521                                           Nichols Bison            Nichols
#> 522                                  Northwood Timberwolves          Northwood
#> 523                                 Ouachita Baptist Tigers      Ouachita Bapt
#> 524                                         Ripon Red Hawks              Ripon
#> 525                                     Sioux Falls Cougars        Sioux Falls
#> 526                               Southern Virginia Knights         S Virginia
#> 527                                       Redlands Bulldogs           Redlands
#> 528                                 Georgia Southern Eagles        GA Southern
#> 529                                      St. Thomas Tommies          St Thomas
#> 530                                    Westfield State Owls       Westfield St
#> 531                                      Methodist Monarchs          Methodist
#> 532                                William Jewell Cardinals     William Jewell
#> 533                                  William Penn Statesmen       William Penn
#> 534                                        Brevard Tornados            Brevard
#> 535                                Incarnate Word Cardinals     Incarnate Word
#> 536                            Monmouth (IL) Fighting Scots      Monmouth (IL)
#> 537                           UT Rio Grande Valley Vaqueros               <NA>
#> 538                                  Pomona Pitzer Sagehens      Pomona Pitzer
#> 539                    Southwestern Oklahoma State Bulldogs     SW Oklahoma St
#> 540                        Vermont State Castleton Spartans     VTSU Castleton
#> 541                                     Willamette Bearcats         Willamette
#> 542                                        Huntingdon Hawks         Huntingdon
#> 543                                  Livingstone Blue Bears        Livingstone
#> 544                                   Old Dominion Monarchs       Old Dominion
#> 545                                SUNY Maritime Privateers      SUNY Maritime
#> 546                           Case Western Reserve Spartans       Case Western
#> 547                                   Central College Dutch        Central Col
#> 548                                   Framingham State Rams      Framingham St
#> 549                        Gustavus Adolphus Golden Gusties           Gustavus
#> 550                                    Misericordia Cougars       Misericordia
#> 551                                   Hampden Sydney Tigers     Hampden Sydney
#> 552                               William Paterson Pioneers        Wm Paterson
#> 553                                 Plymouth State Panthers        Plymouth St
#> 554                                           Shepherd Rams           Shepherd
#> 555                                    Trinity (CT) Bantams       Trinity (CT)
#> 556                          Ohio Wesleyan Battling Bishops      Ohio Wesleyan
#> 557                                  Fairmont State Falcons        Fairmont St
#> 558                                             USC Trojans                USC
#> 559                                       San Diego Toreros          San Diego
#> 560                                         UC Davis Aggies           UC Davis
#> 561                                     Idaho State Bengals           Idaho St
#> 562                                Illinois Wesleyan Titans        IL Wesleyan
#> 563                         Concordia St. Paul Golden Bears     Concordia St P
#> 564                            North Central (IL) Cardinals     N Central (IL)
#> 565                                          Ashland Eagles            Ashland
#> 566                                 Louisiana Ragin' Cajuns          Louisiana
#> 567                                  Utah Tech Trailblazers          Utah Tech
#> 568                                       Maine Black Bears              Maine
#> 569                               SUNY Morrisville Mustangs     SUNY Morrisvle
#> 570                            Christopher Newport Captains      Chris Newport
#> 571                                   Alfred State Pioneers          Alfred St
#> 572                                       Marietta Pioneers           Marietta
#> 573                                  Oklahoma Baptist Bison         OK Baptist
#> 574                                   Carroll (WI) Pioneers       Carroll (WI)
#> 575                                      Lafayette Leopards          Lafayette
#> 576                                     Moravian Greyhounds           Moravian
#> 577                                            Troy Vikings             Hudson
#> 578                           Coastal Carolina Chanticleers            Coastal
#> 579                                        Charlotte Saints           Faith NC
#> 580                                     Texas State Bobcats           Texas St
#> 581                                       Utah State Aggies         Utah State
#> 582                                       Colby White Mules              Colby
#> 583                                  Virginia State Trojans        Virginia St
#> 584                               Eastern Washington Eagles       E Washington
#> 585                              Muskingum Fighting Muskies          Muskingum
#> 586                                    Alabama Crimson Tide            Alabama
#> 587                                 Wesleyan (CT) Cardinals      Wesleyan (CT)
#> 588                                     Kennesaw State Owls        Kennesaw St
#> 589                                     Bowdoin Polar Bears            Bowdoin
#> 590                                 Frostburg State Bobcats       Frostburg St
#> 591                              Mississippi State Bulldogs     Mississippi St
#> 592                                   Hamilton Continentals           Hamilton
#> 593                                      Army Black Knights               Army
#> 594                                        Wingate Bulldogs            Wingate
#> 595                                             Kenyon Owls             Kenyon
#> 596                                           Olivet Comets             Olivet
#> 597                                Illinois Fighting Illini           Illinois
#> 598                                     Otterbein Cardinals          Otterbein
#> 599                                     Colorado State Rams        Colorado St
#> 600                                           Alfred Saxons             Alfred
#> 601                                         Ferrum Panthers             Ferrum
#> 602                                   Gannon Golden Knights             Gannon
#> 603                               St. John Fisher Cardinals     St John Fisher
#> 604                                  St. Scholastica Saints     St Scholastica
#> 605                                UMass Dartmouth Corsairs      UMass Dartmth
#> 606                                      Colorado Buffaloes           Colorado
#> 607                                     Trinity (TX) Tigers       Trinity (TX)
#> 608                          Lebanon Valley Flying Dutchmen     Lebanon Valley
#> 609                                     Upper Iowa Peacocks         Upper Iowa
#> 610                                          Utica Pioneers              Utica
#> 611                                          Oberlin Yeomen            Oberlin
#> 612                                    Wheaton (IL) Thunder       Wheaton (IL)
#> 613                                         Wilkes Colonels             Wilkes
#> 614                                     UAlbany Great Danes            UAlbany
#> 615                                          Curry Colonels              Curry
#> 616                                 Worcester State Lancers       Worcester St
#> 617                                  Concordia (WI) Falcons     Concordia (WI)
#> 618                                           UConn Huskies              UConn
#> 619                                        Chapman Panthers            Chapman
#> 620                                       George Fox Bruins         George Fox
#> 621                                         Gallaudet Bison          Gallaudet
#> 622                                        Hendrix Warriors            Hendrix
#> 623                                          Capital Comets            Capital
#> 624                                   Northern State Wolves        Northern St
#> 625                              Mount Union Purple Raiders           Mt Union
#> 626                               Ohio Northern Polar Bears      Ohio Northern
#> 627                                           Yale Bulldogs               Yale
#> 628                              Westminster (MO) Blue Jays     Westminster MO
#> 629                                         Lake Erie Storm          Lake Erie
#> 630                                   Martin Luther Knights      Martin Luther
#> 631                                          Endicott Gulls           Endicott
#> 632                          West Virginia Wesleyan Bobcats        WV Wesleyan
#> 633                                        Georgetown Hoyas         Georgetown
#> 634                                            Howard Bison             Howard
#> 635                                      Stevenson Mustangs          Stevenson
#> 636                                      Delaware Blue Hens           Delaware
#> 637                                        Dubuque Spartans            Dubuque
#> 638                                         Benedict Tigers           Benedict
#> 639                                             UAB Blazers                UAB
#> 640                                    Florida A&M Rattlers        Florida A&M
#> 641                                            Crown Polars              Crown
#> 642                         Dakota State University Trojans          Dakota St
#> 643                                 Florida State Seminoles         Florida St
#> 644                          Graceland University Graceland          Graceland
#> 645                                       LaGrange Panthers           LaGrange
#> 646                            Jacksonville State Gamecocks          Jax State
#> 647                            University of Mary Marauders              UMary
#> 648                                         Stetson Hatters            Stetson
#> 649                                     Minot State Beavers           Minot St
#> 650                                          Florida Gators            Florida
#> 651                                     South Florida Bulls      South Florida
#> 652                                Northwestern (MN) Eagles     N'Western (MN)
#> 653                             Georgia Tech Yellow Jackets       Georgia Tech
#> 654                                   South Alabama Jaguars      South Alabama
#> 655                                 Morehouse Maroon Tigers          Morehouse
#> 656                                        Georgia Bulldogs            Georgia
#> 657                                     Seton Hill Griffins         Seton Hill
#> 658                          South Dakota Mines Hardrockers           SD Mines
#> 659                                Hawai'i Rainbow Warriors            Hawai'i
#> 660                                     Buena Vista Beavers        Buena Vista
#> 661                                        Lakeland Muskies           Lakeland
#> 662                                       Grinnell Pioneers           Grinnell
#> 663                                     Iowa State Cyclones         Iowa State
#> 664                                            Luther Norse             Luther
#> 665                                     Boise State Broncos           Boise St
#> 666                        Nebraska Wesleyan Prairie Wolves        NE Wesleyan
#> 667                                        Amherst Mammoths            Amherst
#> 668                                           Idaho Vandals              Idaho
#> 669                                       Elmhurst Bluejays           Elmhurst
#> 670                                       Millikin Big Blue           Millikin
#> 671                                      North Park Vikings         North Park
#> 672                                   Northwestern Wildcats       Northwestern
#> 673                               Southern Illinois Salukis         S Illinois
#> 674                                     Arkansas Razorbacks           Arkansas
#> 675                                         Chicago Maroons            Chicago
#> 676                                       Springfield Pride        Springfield
#> 677                                           DePauw Tigers             DePauw
#> 678                                        Indiana Hoosiers            Indiana
#> 679                          Rose Hulman Fightin' Engineers        Rose Hulman
#> 680                               Notre Dame Fighting Irish         Notre Dame
#> 681                                    Wabash Little Giants             Wabash
#> 682                                Arizona State Sun Devils         Arizona St
#> 683                                Pittsburg State Gorillas       Pittsburg St
#> 684                                     Murray State Racers          Murray St
#> 685                                       Kentucky Wildcats           Kentucky
#> 686                                    Louisville Cardinals         Louisville
#> 687                            Western Kentucky Hilltoppers         Western KY
#> 688                                              LSU Tigers                LSU
#> 689                                     American Conference           American
#> 690                               Atlantic Coast Conference                ACC
#> 691                           American Southwest Conference American Southwest
#> 692                              American Rivers Conference    American Rivers
#> 693                                       Big 12 Conference             Big 12
#> 694                                      Big Sky Conference            Big Sky
#> 695                                      Big Ten Conference            Big Ten
#> 696                            Coastal Athletic Association                CAA
#> 697            College Conference of Illinois and Wisconsin               CCIW
#> 698            Central Intercollegiate Athletic Association               CIAA
#> 699                               Conference of New England                CNE
#> 700                                          Conference USA     Conference USA
#> 701                                    Conference Carolinas          Carolinas
#> 702                                   Centennial Conference         Centennial
#> 703                                                Empire 8           Empire 8
#> 704                                        FBS Independents   FBS Independents
#> 705                                        FCS Independents   FCS Independents
#> 706                       Great Midwest Athletic Conference              G-MAC
#> 707         Great Lakes Intercollegiate Athletic Conference              GLIAC
#> 708                           Great Lakes Valley Conference        Great Lakes
#> 709                                   Gulf South Conference         Gulf South
#> 710                               Great American Conference     Great American
#> 711                Heartland Collegiate Athletic Conference          Heartland
#> 712                                              Ivy League                Ivy
#> 713                                    Lone Star Conference          Lone Star
#> 714                                     Landmark Conference           Landmark
#> 715                                          Liberty League     Liberty League
#> 716                                 Mid-American Conference       Mid-American
#> 717      Massachusetts State Collegiate Athletic Conference             MASCAC
#> 718                         Mid-Eastern Athletic Conference               MEAC
#> 719                                Mountain East Conference      Mountain East
#> 720       Mid-America Intercollegiate Athletics Association        Mid-America
#> 721           Michigan Intercollegiate Athletic Association           Michigan
#> 722           Minnesota Intercollegiate Athletic Conference          Minnesota
#> 723                     Missouri Valley Football Conference    Missouri Valley
#> 724                             Middle Atlantic Conferences    Middle Atlantic
#> 725                                      Midwest Conference            Midwest
#> 726                                Mountain West Conference      Mountain West
#> 727                Northern Athletics Collegiate Conference               NACC
#> 728                National Collegiate Athletic Association               NCAA
#> 729                         North Coast Athletic Conference        North Coast
#> 730                                 Northeast-10 Conference       Northeast-10
#> 731                                    Northeast Conference          Northeast
#> 732           New England Small College Athletic Conference             NESCAC
#> 733       New England Women's and Men's Athletic Conference             NEWMAC
#> 734                          New Jersey Athletic Conference         New Jersey
#> 735                 Northern Sun Intercollegiate Conference       Northern Sun
#> 736                                    Northwest Conference          Northwest
#> 737                                Ohio Athletic Conference               Ohio
#> 738                        Old Dominion Athletic Conference       Old Dominion
#> 739                                  Ohio Valley Conference                OVC
#> 740                         Presidents' Athletic Conference        Presidents'
#> 741                  Pennsylvania State Athletic Conference               PSAC
#> 742                                       Pac-12 Conference             Pac-12
#> 743                                          Patriot League     Patriot League
#> 744                                 Pioneer Football League            Pioneer
#> 745                      Rocky Mountain Athletic Conference     Rocky Mountain
#> 746                           Southern Athletic Association                SAA
#> 747                 Southern Collegiate Athletic Conference               SCAC
#> 748 Southern California Intercollegiate Athletic Conference              SCIAC
#> 749                                 Southeastern Conference                SEC
#> 750            Southern Intercollegiate Athletic Conference               SIAC
#> 751                        Southwestern Athletic Conference               SWAC
#> 752                                     Southern Conference           Southern
#> 753                                    Southland Conference          Southland
#> 754                                     Sun Belt Conference           Sun Belt
#> 755                       Upper Midwest Athletic Conference      Upper Midwest
#> 756                           USA South Athletic Conference          USA South
#> 757                             Western Athletic Conference                WAC
#> 758           Wisconsin Intercollegiate Athletic Conference               WIAC
#>                        location    program                    conference_id
#> 1                        Eureka   football                         cfb:nacc
#> 2                Centenary (LA)   football cfb:southern-collegiate-athletic
#> 3                       Erskine   football                    cfb:carolinas
#> 4                Boston College   football                          cfb:acc
#> 5                    Holy Cross   football                      cfb:patriot
#> 6                       Harvard   football                          cfb:ivy
#> 7                           MIT   football                       cfb:newmac
#> 8                 Colorado Mesa   football               cfb:rocky-mountain
#> 9                 Mass Maritime   football                        cfb:mscac
#> 10                 West Florida   football                          cfb:uac
#> 11             UT Permian Basin   football                    cfb:lone-star
#> 12                    Davenport   football                        cfb:gliac
#> 13                         Dean   football                        cfb:mscac
#> 14                  St. Andrews   football                             <NA>
#> 15                     Alvernia   football                 cfb:mid-atlantic
#> 16                  New England   football           cfb:commonwealth-coast
#> 17                        Tufts   football                       cfb:nescac
#> 18              Franklin Pierce   football                 cfb:northeast-10
#> 19                     Wheeling   football                cfb:mountain-east
#> 20                Massachusetts   football                          cfb:mac
#> 21              Fitchburg State   football                        cfb:mscac
#> 22                Johns Hopkins   football                   cfb:centennial
#> 23                       Towson   football                          cfb:caa
#> 24                      Arizona   football                       cfb:big-12
#> 25                     Maryland   football                      cfb:big-ten
#> 26                        Bates   football                       cfb:nescac
#> 27                       Barton   football                    cfb:carolinas
#> 28                     Keystone   football              cfb:d3-independents
#> 29               North American   football                             <NA>
#> 30                     Augsburg   football                    cfb:minnesota
#> 31                 Lincoln (CA)   football              cfb:d2-independents
#> 32              Bluefield State   football                         cfb:ciaa
#> 33           Grand Valley State   football                        cfb:gliac
#> 34                      Hilbert   football                     cfb:empire-8
#> 35                    Kalamazoo   football                     cfb:michigan
#> 36                         Post   football                 cfb:northeast-10
#> 37               Michigan State   football                      cfb:big-ten
#> 38                      Eastern   football                 cfb:mid-atlantic
#> 39            Northern Michigan   football                        cfb:gliac
#> 40         Saginaw Valley State   football                        cfb:gliac
#> 41                Anderson (SC)   football               cfb:south-atlantic
#> 42                       Calvin   football                     cfb:michigan
#> 43                     Cal Poly   football                      cfb:big-sky
#> 44                     Michigan   football                      cfb:big-ten
#> 45             Wayne State (MI)   football                        cfb:gliac
#> 46                Bemidji State   football                 cfb:northern-sun
#> 47                     St. Olaf   football                    cfb:minnesota
#> 48             Minnesota Duluth   football                 cfb:northern-sun
#> 49                    Minnesota   football                      cfb:big-ten
#> 50             Missouri Western   football                  cfb:mid-america
#> 51     Northwest Missouri State   football                  cfb:mid-america
#> 52                     Missouri   football                          cfb:sec
#> 53         Washington St. Louis   football                  cfb:north-coast
#> 54                     Ole Miss   football                          cfb:sec
#> 55                   Grove City   football                   cfb:presidents
#> 56                Montana State   football                      cfb:big-sky
#> 57                      Montana   football                      cfb:big-sky
#> 58                         Duke   football                          cfb:acc
#> 59                East Carolina   football                     cfb:american
#> 60                     NC State   football                          cfb:acc
#> 61               North Carolina   football                          cfb:acc
#> 62                  Wake Forest   football                          cfb:acc
#> 63                 North Dakota   football                         cfb:mvfc
#> 64                     Nebraska   football                      cfb:big-ten
#> 65                    Dartmouth   football                          cfb:ivy
#> 66             Sacramento State   football                          cfb:mac
#> 67                New Hampshire   football                          cfb:caa
#> 68                      Hamline   football                    cfb:minnesota
#> 69                    Princeton   football                          cfb:ivy
#> 70                      Rutgers   football                      cfb:big-ten
#> 71             New Mexico State   football                         cfb:cusa
#> 72                   New Mexico   football                cfb:mountain-west
#> 73       Claremont Mudd Scripps   football                        cfb:sciac
#> 74                     Columbia   football                          cfb:ivy
#> 75                      Cornell   football                          cfb:ivy
#> 76                     Hartwick   football                     cfb:empire-8
#> 77                       Hobart   football               cfb:liberty-league
#> 78                       Ithaca   football               cfb:liberty-league
#> 79            Bridgewater State   football                        cfb:mscac
#> 80                     Syracuse   football                          cfb:acc
#> 81               Rochester (NY)   football               cfb:liberty-league
#> 82              Baldwin Wallace   football                         cfb:ohio
#> 83                Bowling Green   football                          cfb:mac
#> 84             Defiance College   football                    cfb:heartland
#> 85                   Heidelberg   football                         cfb:ohio
#> 86                   Miami (OH)   football                          cfb:mac
#> 87                   Ohio State   football                      cfb:big-ten
#> 88                         Ohio   football                          cfb:mac
#> 89           Northeastern State   football              cfb:d2-independents
#> 90               Oklahoma State   football                       cfb:big-12
#> 91  Southeastern Oklahoma State   football               cfb:great-american
#> 92                       Auburn   football                          cfb:sec
#> 93            Southern Nazarene   football               cfb:great-american
#> 94            Abilene Christian   football                          cfb:uac
#> 95                  Adams State   football               cfb:rocky-mountain
#> 96                       Adrian   football                     cfb:michigan
#> 97                    Air Force   football                cfb:mountain-west
#> 98                        Akron   football                          cfb:mac
#> 99                     Oklahoma   football                          cfb:sec
#> 100                 Alabama A&M   football                         cfb:swac
#> 101               Alabama State   football                         cfb:swac
#> 102                Albany State   football                         cfb:siac
#> 103                    Albright   football                 cfb:mid-atlantic
#> 104                Alcorn State   football                         cfb:swac
#> 105                   Allegheny   football                   cfb:presidents
#> 106                       Allen   football                         cfb:siac
#> 107                       Tulsa   football                     cfb:american
#> 108      American International   football                 cfb:northeast-10
#> 109               Anderson (IN)   football                    cfb:heartland
#> 110                Angelo State   football                    cfb:lone-star
#> 111                   App State   football                     cfb:sun-belt
#> 112         Arkansas Monticello   football               cfb:great-american
#> 113         Arkansas-Pine Bluff   football                         cfb:swac
#> 114                    Linfield   football                    cfb:northwest
#> 115              Arkansas State   football                     cfb:sun-belt
#> 116               Arkansas Tech   football               cfb:great-american
#> 117                  Assumption   football                 cfb:northeast-10
#> 118                Oregon State   football                       cfb:pac-12
#> 119              Augustana (IL)   football                         cfb:cciw
#> 120              Augustana (SD)   football                 cfb:northern-sun
#> 121                      Aurora   football                         cfb:nacc
#> 122                      Austin   football cfb:southern-collegiate-athletic
#> 123                 Austin Peay   football                          cfb:uac
#> 124                     Averett   football                 cfb:old-dominion
#> 125               Azusa Pacific   football                        cfb:sciac
#> 126                Pacific (OR)   football                    cfb:northwest
#> 127                  Ball State   football                          cfb:mac
#> 128                    Belhaven   football                    cfb:usa-south
#> 129                     Bentley   football                 cfb:northeast-10
#> 130                Bethany (WV)   football                   cfb:presidents
#> 131                 Bethel (TN)   football                             <NA>
#> 132             Bethune-Cookman   football                         cfb:swac
#> 133           Black Hills State   football               cfb:rocky-mountain
#> 134                  Bloomsburg   football  cfb:pennsylvania-state-athletic
#> 135                    Bluffton   football                    cfb:heartland
#> 136                 Bowie State   football                         cfb:ciaa
#> 137                 Bridgewater   football                 cfb:old-dominion
#> 138                    Bucknell   football                      cfb:patriot
#> 139                     Buffalo   football                          cfb:mac
#> 140               Buffalo State   football               cfb:liberty-league
#> 141                      Butler   football                      cfb:pioneer
#> 142                  Lock Haven   football  cfb:pennsylvania-state-athletic
#> 143                Cal Lutheran   football                        cfb:sciac
#> 144                    Campbell   football                          cfb:caa
#> 145             San Diego State   football                       cfb:pac-12
#> 146                Millersville   football  cfb:pennsylvania-state-athletic
#> 147                    Carleton   football                    cfb:minnesota
#> 148             Carnegie Mellon   football                   cfb:presidents
#> 149               Carson Newman   football               cfb:south-atlantic
#> 150                    Carthage   football                         cfb:cciw
#> 151                     Catawba   football               cfb:south-atlantic
#> 152                    Catholic   football          cfb:landmark-conference
#> 153            Central Arkansas   football                          cfb:uac
#> 154         Central Connecticut   football                          cfb:nec
#> 155                         UCF   football                       cfb:big-12
#> 156            Central Michigan   football                          cfb:mac
#> 157            Central Missouri   football                  cfb:mid-america
#> 158               Central State   football                         cfb:siac
#> 159          Central Washington   football                    cfb:lone-star
#> 160                      Centre   football            cfb:southern-athletic
#> 161            Central Oklahoma   football                  cfb:mid-america
#> 162               Chadron State   football               cfb:rocky-mountain
#> 163         Charleston Southern   football                          cfb:ovc
#> 164             Charleston (WV)   football                cfb:mountain-east
#> 165                  Penn State   football                      cfb:big-ten
#> 166               Chicago State   football             cfb:fcs-independents
#> 167                  Cincinnati   football                       cfb:big-12
#> 168                     Clarion   football  cfb:pennsylvania-state-athletic
#> 169                         Coe   football              cfb:american-rivers
#> 170                     Colgate   football                      cfb:patriot
#> 171    Colorado School of Mines   football               cfb:rocky-mountain
#> 172                     Concord   football                cfb:mountain-east
#> 173               Slippery Rock   football  cfb:pennsylvania-state-athletic
#> 174           Concordia Chicago   football                         cfb:nacc
#> 175              Concordia (MN)   football                    cfb:minnesota
#> 176                Cornell (IA)   football                      cfb:midwest
#> 177                 Susquehanna   football          cfb:landmark-conference
#> 178                    Davidson   football                      cfb:pioneer
#> 179                      Dayton   football                      cfb:pioneer
#> 180              Delaware State   football                         cfb:meac
#> 181                 Delta State   football                   cfb:gulf-south
#> 182                     Denison   football                  cfb:north-coast
#> 183                   Dickinson   football                   cfb:centennial
#> 184                      Temple   football                     cfb:american
#> 185                       Drake   football                      cfb:pioneer
#> 186                    Duquesne   football                          cfb:nec
#> 187            East Stroudsburg   football  cfb:pennsylvania-state-athletic
#> 188                Pennsylvania   football                          cfb:ivy
#> 189                East Central   football               cfb:great-american
#> 190        East Tennessee State   football                     cfb:southern
#> 191          East Texas Baptist   football           cfb:american-southwest
#> 192            Eastern Illinois   football                          cfb:ovc
#> 193            Eastern Kentucky   football                          cfb:uac
#> 194            Eastern Michigan   football                          cfb:mac
#> 195          Eastern New Mexico   football                    cfb:lone-star
#> 196              Eastern Oregon   football                             <NA>
#> 197                    Edinboro   football  cfb:pennsylvania-state-athletic
#> 198               Edward Waters   football                         cfb:siac
#> 199        Elizabeth City State   football                         cfb:ciaa
#> 200                  Pittsburgh   football                          cfb:acc
#> 201                        Elon   football                          cfb:caa
#> 202               Emory & Henry   football               cfb:south-atlantic
#> 203               Emporia State   football                  cfb:mid-america
#> 204                   Villanova   football                      cfb:patriot
#> 205          Fayetteville State   football                         cfb:ciaa
#> 206                 FDU Florham   football                 cfb:mid-atlantic
#> 207                Ferris State   football                        cfb:gliac
#> 208                     Findlay   football       cfb:great-midwest-athletic
#> 209            Florida Atlantic   football                     cfb:american
#> 210       Florida International   football                         cfb:cusa
#> 211                West Chester   football  cfb:pennsylvania-state-athletic
#> 212                     Fordham   football                      cfb:patriot
#> 213                   Fort Hays   football                  cfb:mid-america
#> 214           Fort Valley State   football                         cfb:siac
#> 215                    Franklin   football                    cfb:heartland
#> 216         Franklin & Marshall   football                   cfb:centennial
#> 217                  Fort Lewis   football               cfb:rocky-mountain
#> 218                Gardner-Webb   football                          cfb:ovc
#> 219                      Geneva   football                   cfb:presidents
#> 220     George Mason University   football                             <NA>
#> 221             Georgetown (KY)   football                             <NA>
#> 222               Georgia State   football                     cfb:sun-belt
#> 223                  Gettysburg   football                   cfb:centennial
#> 224             Glenville State   football                cfb:mountain-east
#> 225                       Brown   football                          cfb:ivy
#> 226                  Des Moines   football                             <NA>
#> 227                  Greensboro   football                    cfb:usa-south
#> 228                  Greenville   football                cfb:upper-midwest
#> 229                    Guilford   football                 cfb:old-dominion
#> 230                     Hampton   football                          cfb:caa
#> 231                     Hanover   football                    cfb:heartland
#> 232                     Harding   football               cfb:great-american
#> 233                Rhode Island   football                          cfb:caa
#> 234             Henderson State   football               cfb:great-american
#> 235                   Hillsdale   football       cfb:great-midwest-athletic
#> 236                       Hiram   football                   cfb:presidents
#> 237           Houston Christian   football                    cfb:southland
#> 238                     Clemson   football                          cfb:acc
#> 239                      Husson   football           cfb:commonwealth-coast
#> 240            Benedictine (IL)   football                         cfb:nacc
#> 241            Illinois College   football                      cfb:midwest
#> 242              Illinois State   football                         cfb:mvfc
#> 243             IU Pennsylvania   football  cfb:pennsylvania-state-athletic
#> 244                Indianapolis   football                  cfb:great-lakes
#> 245                        Iowa   football                      cfb:big-ten
#> 246               Jackson State   football                         cfb:swac
#> 247              San José State   football                cfb:mountain-west
#> 248                John Carroll   football                         cfb:ohio
#> 249            Johnson C. Smith   football                         cfb:ciaa
#> 250                      Kansas   football                       cfb:big-12
#> 251                Kansas State   football                       cfb:big-12
#> 252                  Kent State   football                          cfb:mac
#> 253                      Furman   football                     cfb:southern
#> 254              Kentucky State   football                         cfb:siac
#> 255                    Kutztown   football  cfb:pennsylvania-state-athletic
#> 256           Kentucky Wesleyan   football       cfb:great-midwest-athletic
#> 257                    La Verne   football                        cfb:sciac
#> 258                       Lamar   football                    cfb:southland
#> 259                Lane College   football                         cfb:siac
#> 260                    Langston   football                             <NA>
#> 261                      Lehigh   football                      cfb:patriot
#> 262                South Dakota   football                         cfb:mvfc
#> 263                Lenoir Rhyne   football               cfb:south-atlantic
#> 264               Lewis & Clark   football                    cfb:northwest
#> 265                     Liberty   football                         cfb:cusa
#> 266                Lincoln (PA)   football                         cfb:ciaa
#> 267      Long Island University   football                          cfb:nec
#> 268              Louisiana Tech   football                     cfb:sun-belt
#> 269                     Memphis   football                     cfb:american
#> 270                    Lycoming   football          cfb:landmark-conference
#> 271                  Macalester   football                    cfb:minnesota
#> 272                 Chattanooga   football                     cfb:southern
#> 273                  Manchester   football                    cfb:heartland
#> 274             Minnesota State   football                 cfb:northern-sun
#> 275                   Mansfield   football                             <NA>
#> 276                      Marist   football                      cfb:pioneer
#> 277                   Mars Hill   football               cfb:south-atlantic
#> 278                       Union   football               cfb:liberty-league
#> 279          Mary Hardin Baylor   football           cfb:american-southwest
#> 280              Maryville (TN)   football                    cfb:usa-south
#> 281                     McNeese   football                    cfb:southland
#> 282                  Vanderbilt   football                          cfb:sec
#> 283                      Mercer   football                     cfb:southern
#> 284             Merchant Marine   football                       cfb:newmac
#> 285                  Mercyhurst   football                          cfb:nec
#> 286                      Baylor   football                       cfb:big-12
#> 287                       Miami   football                          cfb:acc
#> 288               Michigan Tech   football                        cfb:gliac
#> 289            Middle Tennessee   football                         cfb:cusa
#> 290                  Middlebury   football                       cfb:nescac
#> 291                       Miles   football                         cfb:siac
#> 292                    Millsaps   football            cfb:southern-athletic
#> 293            Minnesota Morris   football                cfb:upper-midwest
#> 294                    Stanford   football                          cfb:acc
#> 295    Mississippi Valley State   football                         cfb:swac
#> 296                Missouri S&T   football                  cfb:great-lakes
#> 297     Missouri Southern State   football                  cfb:mid-america
#> 298                    Monmouth   football                          cfb:caa
#> 299                     McMurry   football           cfb:american-southwest
#> 300              Morehead State   football                      cfb:pioneer
#> 301                Morgan State   football                         cfb:meac
#> 302                 Morningside   football                             <NA>
#> 303             Mount St Joseph   football                    cfb:heartland
#> 304                        Rice   football                     cfb:american
#> 305                  Muhlenberg   football                   cfb:centennial
#> 306        New Mexico Highlands   football               cfb:rocky-mountain
#> 307                        Navy   football                     cfb:american
#> 308      North Carolina Central   football                         cfb:meac
#> 309                   Charlotte   football                     cfb:american
#> 310                   UL Monroe   football                     cfb:sun-belt
#> 311            Nebraska Kearney   football                  cfb:mid-america
#> 312                        UNLV   football                cfb:mountain-west
#> 313                      Nevada   football                cfb:mountain-west
#> 314                   New Haven   football                          cfb:nec
#> 315   The College of New Jersey   football                   cfb:new-jersey
#> 316                    Newberry   football               cfb:south-atlantic
#> 317                    Nicholls   football                    cfb:southland
#> 318          North Carolina A&T   football                          cfb:caa
#> 319          North Dakota State   football                cfb:mountain-west
#> 320                   Texas A&M   football                          cfb:sec
#> 321               Norfolk State   football                         cfb:meac
#> 322               North Alabama   football                          cfb:uac
#> 323           Northern Colorado   football                      cfb:big-sky
#> 324           Northern Illinois   football                cfb:mountain-west
#> 325                     Juniata   football          cfb:landmark-conference
#> 326               Northern Iowa   football                         cfb:mvfc
#> 327            Northern Arizona   football                      cfb:big-sky
#> 328          Northwestern State   football                    cfb:southland
#> 329                     Norwich   football                       cfb:newmac
#> 330                      King's   football                 cfb:mid-atlantic
#> 331              Ohio Dominican   football       cfb:great-midwest-athletic
#> 332                     Houston   football                       cfb:big-12
#> 333                      Oregon   football                      cfb:big-ten
#> 334            Pacific Lutheran   football                    cfb:northwest
#> 335                        Pace   football                 cfb:northeast-10
#> 336                 North Texas   football                     cfb:american
#> 337                  California   football                          cfb:acc
#> 338              Portland State   football                      cfb:big-sky
#> 339            Prairie View A&M   football                         cfb:swac
#> 340                Presbyterian   football                      cfb:pioneer
#> 341                 Puget Sound   football                    cfb:northwest
#> 342                      Purdue   football                      cfb:big-ten
#> 343                       Texas   football                          cfb:sec
#> 344              Randolph Macon   football                 cfb:old-dominion
#> 345                      Rhodes   football            cfb:southern-athletic
#> 346                         BYU   football                       cfb:big-12
#> 347               Robert Morris   football                          cfb:nec
#> 348                    Rockford   football                         cfb:nacc
#> 349                  Rensselaer   football               cfb:liberty-league
#> 350                Sacred Heart   football                          cfb:caa
#> 351               Southern Utah   football                      cfb:big-sky
#> 352                   Salisbury   football                   cfb:new-jersey
#> 353                 Sam Houston   football                         cfb:cusa
#> 354                     Samford   football                     cfb:southern
#> 355                        Utah   football                       cfb:big-12
#> 356              Savannah State   football                         cfb:siac
#> 357                SE Louisiana   football                    cfb:southland
#> 358    Southeast Missouri State   football                          cfb:ovc
#> 359                        Knox   football                      cfb:midwest
#> 360                        Shaw   football                         cfb:ciaa
#> 361                     Sewanee   football            cfb:southern-athletic
#> 362                 Coast Guard   football                       cfb:newmac
#> 363                Shippensburg   football  cfb:pennsylvania-state-athletic
#> 364               James Madison   football                     cfb:sun-belt
#> 365                     Shorter   football                    cfb:carolinas
#> 366                Simpson (IA)   football              cfb:american-rivers
#> 367                         SMU   football                          cfb:acc
#> 368           Southern Arkansas   football               cfb:great-american
#> 369        South Carolina State   football                         cfb:meac
#> 370                    Richmond   football                      cfb:patriot
#> 371                  CSU Pueblo   football               cfb:rocky-mountain
#> 372          South Dakota State   football                         cfb:mvfc
#> 373               Southern Miss   football                     cfb:sun-belt
#> 374              South Carolina   football                          cfb:sec
#> 375                    Virginia   football                          cfb:acc
#> 376                    Southern   football                         cfb:swac
#> 377  Southern Connecticut State   football                 cfb:northeast-10
#> 378             Southern Oregon   football                             <NA>
#> 379           Southwest Baptist   football                  cfb:great-lakes
#> 380   Southwest Minnesota State   football                 cfb:northern-sun
#> 381              Southwestern U   football            cfb:southern-athletic
#> 382               Virginia Tech   football                          cfb:acc
#> 383                 St. Ambrose   football                             <NA>
#> 384            St. Francis (IL)   football                             <NA>
#> 385               Saint Francis   football                   cfb:presidents
#> 386                        UCLA   football                      cfb:big-ten
#> 387           Saint John's (MN)   football                    cfb:minnesota
#> 388               Saint Vincent   football                   cfb:presidents
#> 389           Stephen F. Austin   football                    cfb:southland
#> 390                 Stony Brook   football                          cfb:caa
#> 391                 Lake Forest   football                      cfb:midwest
#> 392              Missouri State   football                         cfb:cusa
#> 393              Tarleton State   football                          cfb:uac
#> 394                         TCU   football                       cfb:big-12
#> 395                       Loras   football              cfb:american-rivers
#> 396                   UT Martin   football                          cfb:ovc
#> 397                   Tennessee   football                          cfb:sec
#> 398             Tennessee State   football                          cfb:ovc
#> 399              Tennessee Tech   football                     cfb:southern
#> 400                        UTSA   football                     cfb:american
#> 401               Texas College   football                             <NA>
#> 402                        UTEP   football                cfb:mountain-west
#> 403              Texas Lutheran   football cfb:southern-collegiate-athletic
#> 404                  Washington   football                      cfb:big-ten
#> 405              Texas Southern   football                         cfb:swac
#> 406                  Texas Tech   football                       cfb:big-12
#> 407                 The Citadel   football                     cfb:southern
#> 408                       Thiel   football                   cfb:presidents
#> 409                 Thomas More   football       cfb:great-midwest-athletic
#> 410                      Toledo   football                          cfb:mac
#> 411            Washington State   football                       cfb:pac-12
#> 412                       Trine   football                     cfb:michigan
#> 413                        Troy   football                     cfb:sun-belt
#> 414                Truman State   football                  cfb:great-lakes
#> 415                      Tulane   football                     cfb:american
#> 416                    Tuskegee   football                         cfb:siac
#> 417        Texas A&M-Kingsville   football                    cfb:lone-star
#> 418                      Beloit   football                      cfb:midwest
#> 419                     Ursinus   football                   cfb:centennial
#> 420              Valdosta State   football                   cfb:gulf-south
#> 421                  Valparaiso   football                      cfb:pioneer
#> 422              Virginia Union   football                         cfb:ciaa
#> 423                         VMI   football                     cfb:southern
#> 424                    Lawrence   football                      cfb:midwest
#> 425                      Wagner   football                          cfb:nec
#> 426                       Walsh   football       cfb:great-midwest-athletic
#> 427                    Wartburg   football              cfb:american-rivers
#> 428      Washington & Jefferson   football                   cfb:presidents
#> 429                    Washburn   football                  cfb:mid-america
#> 430          Washington and Lee   football                 cfb:old-dominion
#> 431                 Weber State   football                      cfb:big-sky
#> 432                West Alabama   football                   cfb:gulf-south
#> 433                West Georgia   football                          cfb:uac
#> 434                West Liberty   football                cfb:mountain-east
#> 435                    McDaniel   football                   cfb:centennial
#> 436             Montana Western   football                             <NA>
#> 437         Western New England   football           cfb:commonwealth-coast
#> 438          Western New Mexico   football                    cfb:lone-star
#> 439              West Texas A&M   football                    cfb:lone-star
#> 440                    WVU Tech   football                             <NA>
#> 441         West Virginia State   football                cfb:mountain-east
#> 442           Wisconsin Oshkosh   football                    cfb:wisconsin
#> 443            Western Illinois   football                          cfb:ovc
#> 444            Western Michigan   football                          cfb:mac
#> 445            Western Colorado   football               cfb:rocky-mountain
#> 446            Western Carolina   football                     cfb:southern
#> 447       Wisconsin Platteville   football                    cfb:wisconsin
#> 448                   Whitworth   football                    cfb:northwest
#> 449       Wisconsin River Falls   football                    cfb:wisconsin
#> 450                     Widener   football                 cfb:mid-atlantic
#> 451              William & Mary   football                      cfb:patriot
#> 452                    Williams   football                       cfb:nescac
#> 453             Wilmington (OH)   football                         cfb:ohio
#> 454         Winston-Salem State   football                         cfb:ciaa
#> 455        Wisconsin Eau Claire   football                    cfb:wisconsin
#> 456              Maine Maritime   football           cfb:commonwealth-coast
#> 457         Wisconsin La Crosse   football                    cfb:wisconsin
#> 458          Wisconsin Lutheran   football                         cfb:nacc
#> 459     Wisconsin Stevens Point   football                    cfb:wisconsin
#> 460             Wisconsin Stout   football                    cfb:wisconsin
#> 461        Wisconsin Whitewater   football                    cfb:wisconsin
#> 462                  Wittenberg   football                  cfb:north-coast
#> 463                     Wofford   football                     cfb:southern
#> 464                     Wooster   football                  cfb:north-coast
#> 465                         WPI   football                       cfb:newmac
#> 466                   Wisconsin   football                      cfb:big-ten
#> 467                     Wyoming   football                cfb:mountain-west
#> 468            Youngstown State   football                         cfb:mvfc
#> 469                   Grambling   football                         cfb:swac
#> 470                       Berry   football            cfb:southern-athletic
#> 471                Howard Payne   football           cfb:american-southwest
#> 472                    Marshall   football                     cfb:sun-belt
#> 473               West Virginia   football                       cfb:big-12
#> 474                   Merrimack   football             cfb:fcs-independents
#> 475                Salve Regina   football                       cfb:newmac
#> 476                St. Lawrence   football               cfb:liberty-league
#> 477                Fresno State   football                       cfb:pac-12
#> 478                   Brockport   football                     cfb:empire-8
#> 479               SUNY Cortland   football                     cfb:empire-8
#> 480                      Albion   football                     cfb:michigan
#> 481                        Alma   football                     cfb:michigan
#> 482                 Bethel (MN)   football                    cfb:minnesota
#> 483                      Bryant   football                          cfb:caa
#> 484                      Chowan   football                    cfb:carolinas
#> 485               Clark Atlanta   football                         cfb:siac
#> 486             Delaware Valley   football                 cfb:mid-atlantic
#> 487              Hardin Simmons   football           cfb:american-southwest
#> 488                        Hope   football                     cfb:michigan
#> 489                  Lindenwood   football                          cfb:ovc
#> 490                   McKendree   football                  cfb:great-lakes
#> 491       Minnesota St Moorhead   football                 cfb:northern-sun
#> 492             Montclair State   football                   cfb:new-jersey
#> 493               Indiana State   football                         cfb:mvfc
#> 494            North Greenville   football                    cfb:carolinas
#> 495           Northwestern (OK)   football               cfb:great-american
#> 496          Oklahoma Panhandle   football              cfb:d2-independents
#> 497                      Quincy   football                  cfb:great-lakes
#> 498                       Rowan   football                   cfb:new-jersey
#> 499                  Shenandoah   football                 cfb:old-dominion
#> 500                Saint Anselm   football                 cfb:northeast-10
#> 501                 St. Norbert   football                         cfb:nacc
#> 502              Sul Ross State   football                    cfb:lone-star
#> 503              East Texas A&M   football                    cfb:southland
#> 504                      Tiffin   football       cfb:great-midwest-athletic
#> 505                    Tusculum   football               cfb:south-atlantic
#> 506                   Stonehill   football                          cfb:nec
#> 507                    UVA Wise   football               cfb:south-atlantic
#> 508   Western Connecticut State   football          cfb:landmark-conference
#> 509            Wayne State (NE)   football                 cfb:northern-sun
#> 510                  Waynesburg   football                   cfb:presidents
#> 511              Western Oregon   football                    cfb:lone-star
#> 512            Westminster (PA)   football                   cfb:presidents
#> 513                    Whittier   football                        cfb:sciac
#> 514                Winona State   football                 cfb:northern-sun
#> 515             California (PA)   football  cfb:pennsylvania-state-athletic
#> 516     North Carolina Wesleyan   football                    cfb:usa-south
#> 517                        Kean   football                   cfb:new-jersey
#> 518                Lincoln (MO)   football                  cfb:great-lakes
#> 519            Missouri Baptist   football                             <NA>
#> 520                UNC Pembroke   football                    cfb:carolinas
#> 521                     Nichols   football           cfb:commonwealth-coast
#> 522                   Northwood   football       cfb:great-midwest-athletic
#> 523            Ouachita Baptist   football               cfb:great-american
#> 524                       Ripon   football                      cfb:midwest
#> 525                 Sioux Falls   football                 cfb:northern-sun
#> 526           Southern Virginia   football                    cfb:usa-south
#> 527                    Redlands   football                        cfb:sciac
#> 528            Georgia Southern   football                     cfb:sun-belt
#> 529                  St. Thomas   football                      cfb:pioneer
#> 530             Westfield State   football                        cfb:mscac
#> 531                   Methodist   football                    cfb:usa-south
#> 532              William Jewell   football                  cfb:great-lakes
#> 533                William Penn   football                             <NA>
#> 534                     Brevard   football                    cfb:usa-south
#> 535              Incarnate Word   football                    cfb:southland
#> 536               Monmouth (IL)   football                      cfb:midwest
#> 537                        <NA>   football                    cfb:southland
#> 538               Pomona Pitzer   football                        cfb:sciac
#> 539 Southwestern Oklahoma State   football               cfb:great-american
#> 540     Vermont State Castleton   football                   cfb:new-jersey
#> 541                  Willamette   football                    cfb:northwest
#> 542                  Huntingdon   football                    cfb:usa-south
#> 543                 Livingstone   football                         cfb:ciaa
#> 544                Old Dominion   football                     cfb:sun-belt
#> 545               SUNY Maritime   football                       cfb:newmac
#> 546        Case Western Reserve   football                   cfb:presidents
#> 547             Central College   football              cfb:american-rivers
#> 548            Framingham State   football                        cfb:mscac
#> 549           Gustavus Adolphus   football                    cfb:minnesota
#> 550                Misericordia   football                 cfb:mid-atlantic
#> 551              Hampden Sydney   football                 cfb:old-dominion
#> 552            William Paterson   football                   cfb:new-jersey
#> 553              Plymouth State   football                        cfb:mscac
#> 554                    Shepherd   football  cfb:pennsylvania-state-athletic
#> 555                Trinity (CT)   football                       cfb:nescac
#> 556               Ohio Wesleyan   football                  cfb:north-coast
#> 557              Fairmont State   football                cfb:mountain-east
#> 558                         USC   football                      cfb:big-ten
#> 559                   San Diego   football                      cfb:pioneer
#> 560                    UC Davis   football                      cfb:big-sky
#> 561                 Idaho State   football                      cfb:big-sky
#> 562           Illinois Wesleyan   football                         cfb:cciw
#> 563          Concordia St. Paul   football                 cfb:northern-sun
#> 564          North Central (IL)   football                         cfb:cciw
#> 565                     Ashland   football       cfb:great-midwest-athletic
#> 566                   Louisiana   football                     cfb:sun-belt
#> 567                   Utah Tech   football                      cfb:big-sky
#> 568                       Maine   football                          cfb:caa
#> 569            SUNY Morrisville   football                     cfb:empire-8
#> 570         Christopher Newport   football                   cfb:new-jersey
#> 571                Alfred State   football                     cfb:empire-8
#> 572                    Marietta   football                         cfb:ohio
#> 573            Oklahoma Baptist   football               cfb:great-american
#> 574                Carroll (WI)   football                         cfb:cciw
#> 575                   Lafayette   football                      cfb:patriot
#> 576                    Moravian   football          cfb:landmark-conference
#> 577                        Troy   football                             <NA>
#> 578            Coastal Carolina   football                     cfb:sun-belt
#> 579                   Charlotte   football                             <NA>
#> 580                 Texas State   football                       cfb:pac-12
#> 581                  Utah State   football                       cfb:pac-12
#> 582                       Colby   football                       cfb:nescac
#> 583              Virginia State   football                         cfb:ciaa
#> 584          Eastern Washington   football                      cfb:big-sky
#> 585                   Muskingum   football                         cfb:ohio
#> 586                     Alabama   football                          cfb:sec
#> 587               Wesleyan (CT)   football                       cfb:nescac
#> 588              Kennesaw State   football                         cfb:cusa
#> 589                     Bowdoin   football                       cfb:nescac
#> 590             Frostburg State   football                cfb:mountain-east
#> 591           Mississippi State   football                          cfb:sec
#> 592                    Hamilton   football                       cfb:nescac
#> 593                        Army   football                     cfb:american
#> 594                     Wingate   football               cfb:south-atlantic
#> 595                      Kenyon   football                  cfb:north-coast
#> 596                      Olivet   football                     cfb:michigan
#> 597                    Illinois   football                      cfb:big-ten
#> 598                   Otterbein   football                         cfb:ohio
#> 599              Colorado State   football                       cfb:pac-12
#> 600                      Alfred   football                     cfb:empire-8
#> 601                      Ferrum   football                    cfb:carolinas
#> 602                      Gannon   football  cfb:pennsylvania-state-athletic
#> 603             St. John Fisher   football                     cfb:empire-8
#> 604             St. Scholastica   football                    cfb:minnesota
#> 605             UMass Dartmouth   football                        cfb:mscac
#> 606                    Colorado   football                       cfb:big-12
#> 607                Trinity (TX)   football            cfb:southern-athletic
#> 608              Lebanon Valley   football                 cfb:mid-atlantic
#> 609                  Upper Iowa   football                  cfb:great-lakes
#> 610                       Utica   football                     cfb:empire-8
#> 611                     Oberlin   football                  cfb:north-coast
#> 612                Wheaton (IL)   football                         cfb:cciw
#> 613                      Wilkes   football          cfb:landmark-conference
#> 614                     UAlbany   football                          cfb:caa
#> 615                       Curry   football           cfb:commonwealth-coast
#> 616             Worcester State   football                        cfb:mscac
#> 617              Concordia (WI)   football                         cfb:nacc
#> 618                       UConn   football             cfb:fbs-independents
#> 619                     Chapman   football                        cfb:sciac
#> 620                  George Fox   football                    cfb:northwest
#> 621                   Gallaudet   football cfb:southern-collegiate-athletic
#> 622                     Hendrix   football            cfb:southern-athletic
#> 623                     Capital   football                         cfb:ohio
#> 624              Northern State   football                 cfb:northern-sun
#> 625                 Mount Union   football                         cfb:ohio
#> 626               Ohio Northern   football                         cfb:ohio
#> 627                        Yale   football                          cfb:ivy
#> 628            Westminster (MO)   football                cfb:upper-midwest
#> 629                   Lake Erie   football       cfb:great-midwest-athletic
#> 630               Martin Luther   football                cfb:upper-midwest
#> 631                    Endicott   football           cfb:commonwealth-coast
#> 632      West Virginia Wesleyan   football                cfb:mountain-east
#> 633                  Georgetown   football                      cfb:patriot
#> 634                      Howard   football                         cfb:meac
#> 635                   Stevenson   football                 cfb:mid-atlantic
#> 636                    Delaware   football                         cfb:cusa
#> 637                     Dubuque   football              cfb:american-rivers
#> 638                    Benedict   football                         cfb:siac
#> 639                         UAB   football                     cfb:american
#> 640                 Florida A&M   football                         cfb:swac
#> 641                       Crown   football                cfb:upper-midwest
#> 642     Dakota State University   football                             <NA>
#> 643               Florida State   football                          cfb:acc
#> 644        Graceland University   football                             <NA>
#> 645                    LaGrange   football                    cfb:usa-south
#> 646          Jacksonville State   football                         cfb:cusa
#> 647          University of Mary   football                 cfb:northern-sun
#> 648                     Stetson   football                      cfb:pioneer
#> 649                 Minot State   football                 cfb:northern-sun
#> 650                     Florida   football                          cfb:sec
#> 651               South Florida   football                     cfb:american
#> 652           Northwestern (MN)   football                cfb:upper-midwest
#> 653                Georgia Tech   football                          cfb:acc
#> 654               South Alabama   football                     cfb:sun-belt
#> 655                   Morehouse   football                         cfb:siac
#> 656                     Georgia   football                          cfb:sec
#> 657                  Seton Hill   football  cfb:pennsylvania-state-athletic
#> 658          South Dakota Mines   football               cfb:rocky-mountain
#> 659                     Hawai'i   football                cfb:mountain-west
#> 660                 Buena Vista   football              cfb:american-rivers
#> 661                    Lakeland   football                         cfb:nacc
#> 662                    Grinnell   football                      cfb:midwest
#> 663                  Iowa State   football                       cfb:big-12
#> 664                      Luther   football                      cfb:midwest
#> 665                 Boise State   football                       cfb:pac-12
#> 666           Nebraska Wesleyan   football              cfb:american-rivers
#> 667                     Amherst   football                       cfb:nescac
#> 668                       Idaho   football                      cfb:big-sky
#> 669                    Elmhurst   football                         cfb:cciw
#> 670                    Millikin   football                         cfb:cciw
#> 671                  North Park   football                         cfb:cciw
#> 672                Northwestern   football                      cfb:big-ten
#> 673           Southern Illinois   football                         cfb:mvfc
#> 674                    Arkansas   football                          cfb:sec
#> 675                     Chicago   football                      cfb:midwest
#> 676                 Springfield   football                       cfb:newmac
#> 677                      DePauw   football                  cfb:north-coast
#> 678                     Indiana   football                      cfb:big-ten
#> 679                 Rose Hulman   football                    cfb:heartland
#> 680                  Notre Dame   football             cfb:fbs-independents
#> 681                      Wabash   football                  cfb:north-coast
#> 682               Arizona State   football                       cfb:big-12
#> 683             Pittsburg State   football                  cfb:mid-america
#> 684                Murray State   football                         cfb:mvfc
#> 685                    Kentucky   football                          cfb:sec
#> 686                  Louisville   football                          cfb:acc
#> 687            Western Kentucky   football                         cfb:cusa
#> 688                         LSU   football                          cfb:sec
#> 689                        <NA> conference                     cfb:american
#> 690                        <NA> conference                          cfb:acc
#> 691                        <NA> conference           cfb:american-southwest
#> 692                        <NA> conference              cfb:american-rivers
#> 693                        <NA> conference                       cfb:big-12
#> 694                        <NA> conference                      cfb:big-sky
#> 695                        <NA> conference                      cfb:big-ten
#> 696                        <NA> conference                          cfb:caa
#> 697                        <NA> conference                         cfb:cciw
#> 698                        <NA> conference                         cfb:ciaa
#> 699                        <NA> conference                             <NA>
#> 700                        <NA> conference                         cfb:cusa
#> 701                        <NA> conference                    cfb:carolinas
#> 702                        <NA> conference                   cfb:centennial
#> 703                        <NA> conference                     cfb:empire-8
#> 704                        <NA> conference             cfb:fbs-independents
#> 705                        <NA> conference             cfb:fcs-independents
#> 706                        <NA> conference       cfb:great-midwest-athletic
#> 707                        <NA> conference                        cfb:gliac
#> 708                        <NA> conference                  cfb:great-lakes
#> 709                        <NA> conference                   cfb:gulf-south
#> 710                        <NA> conference               cfb:great-american
#> 711                        <NA> conference                    cfb:heartland
#> 712                        <NA> conference                          cfb:ivy
#> 713                        <NA> conference                    cfb:lone-star
#> 714                        <NA> conference          cfb:landmark-conference
#> 715                        <NA> conference               cfb:liberty-league
#> 716                        <NA> conference                          cfb:mac
#> 717                        <NA> conference                        cfb:mscac
#> 718                        <NA> conference                         cfb:meac
#> 719                        <NA> conference                cfb:mountain-east
#> 720                        <NA> conference                  cfb:mid-america
#> 721                        <NA> conference                     cfb:michigan
#> 722                        <NA> conference                    cfb:minnesota
#> 723                        <NA> conference                         cfb:mvfc
#> 724                        <NA> conference                 cfb:mid-atlantic
#> 725                        <NA> conference                      cfb:midwest
#> 726                        <NA> conference                cfb:mountain-west
#> 727                        <NA> conference                         cfb:nacc
#> 728                        <NA>     league                             <NA>
#> 729                        <NA> conference                  cfb:north-coast
#> 730                        <NA> conference                 cfb:northeast-10
#> 731                        <NA> conference                          cfb:nec
#> 732                        <NA> conference                       cfb:nescac
#> 733                        <NA> conference                       cfb:newmac
#> 734                        <NA> conference                   cfb:new-jersey
#> 735                        <NA> conference                 cfb:northern-sun
#> 736                        <NA> conference                    cfb:northwest
#> 737                        <NA> conference                         cfb:ohio
#> 738                        <NA> conference                 cfb:old-dominion
#> 739                        <NA> conference                          cfb:ovc
#> 740                        <NA> conference                   cfb:presidents
#> 741                        <NA> conference  cfb:pennsylvania-state-athletic
#> 742                        <NA> conference                       cfb:pac-12
#> 743                        <NA> conference                      cfb:patriot
#> 744                        <NA> conference                      cfb:pioneer
#> 745                        <NA> conference               cfb:rocky-mountain
#> 746                        <NA> conference            cfb:southern-athletic
#> 747                        <NA> conference cfb:southern-collegiate-athletic
#> 748                        <NA> conference                        cfb:sciac
#> 749                        <NA> conference                          cfb:sec
#> 750                        <NA> conference                         cfb:siac
#> 751                        <NA> conference                         cfb:swac
#> 752                        <NA> conference                     cfb:southern
#> 753                        <NA> conference                    cfb:southland
#> 754                        <NA> conference                     cfb:sun-belt
#> 755                        <NA> conference                cfb:upper-midwest
#> 756                        <NA> conference                    cfb:usa-south
#> 757                        <NA> conference                             <NA>
#> 758                        <NA> conference                    cfb:wisconsin
#>                                                  conference color_primary
#> 1                  Northern Athletics Collegiate Conference       #960a2c
#> 2                   Southern Collegiate Athletic Conference       #8a2432
#> 3                                      Conference Carolinas       #701931
#> 4                                 Atlantic Coast Conference       #8c2232
#> 5                                            Patriot League       #582c83
#> 6                                                Ivy League       #990000
#> 7         New England Women's and Men's Athletic Conference       #b20838
#> 8                                            Rocky Mountain       #860038
#> 9        Massachusetts State Collegiate Athletic Conference       #212c62
#> 10                               United Athletic Conference       #087dc2
#> 11                                                Lone Star       #e35205
#> 12                                                    GLIAC       #ed1c24
#> 13       Massachusetts State Collegiate Athletic Conference       #43252a
#> 14                                                     <NA>       #001681
#> 15                               Middle Atlantic Conference       #9e053b
#> 16                            Commonwealth Coast Conference       #0079c2
#> 17                                                   NESCAC       #3e8ede
#> 18                                             Northeast 10       #701931
#> 19                                 Mountain East Conference       #e31937
#> 20                                  Mid-American Conference       #881c1c
#> 21       Massachusetts State Collegiate Athletic Conference       #024d36
#> 22                                               Centennial       #68aee0
#> 23                             Coastal Athletic Association       #ffc229
#> 24                                        Big 12 Conference       #cc0033
#> 25                                       Big Ten Conference       #ce1126
#> 26                                                   NESCAC       #a51e36
#> 27                                     Conference Carolinas       #004684
#> 28                                         Independent DIII       #001e4e
#> 29                                                     <NA>       #2a388c
#> 30                                                Minnesota       #74233d
#> 31                                          Independent DII       #a61d2f
#> 32                                                     CIAA       #0f1f43
#> 33                                                    GLIAC       #0f298f
#> 34                                                 Empire 8       #233f94
#> 35                                                 Michigan       #ec6820
#> 36                                             Northeast 10       #632d4f
#> 37                                       Big Ten Conference       #173f35
#> 38                               Middle Atlantic Conference       #6a1f32
#> 39                                                    GLIAC       #0f553a
#> 40                                                    GLIAC       #c41230
#> 41                                           South Atlantic       #bca271
#> 42                                                 Michigan       #891b2f
#> 43                                       Big Sky Conference       #1e4d2b
#> 44                                       Big Ten Conference       #00274c
#> 45                                                    GLIAC       #4a8075
#> 46                                             Northern Sun       #d3af7e
#> 47                                                Minnesota       #000000
#> 48                                             Northern Sun       #fec050
#> 49                                       Big Ten Conference       #5e0a2f
#> 50                                              Mid America       #fab615
#> 51                                              Mid America       #006e51
#> 52                                  Southeastern Conference       #f1b82d
#> 53                                              North Coast       #007360
#> 54                                  Southeastern Conference       #13294b
#> 55                                              Presidents'       #eb1f25
#> 56                                       Big Sky Conference       #00205c
#> 57                                       Big Sky Conference       #751d4a
#> 58                                Atlantic Coast Conference       #00539b
#> 59                                      American Conference       #582c83
#> 60                                Atlantic Coast Conference       #cc0000
#> 61                                Atlantic Coast Conference       #7bafd4
#> 62                                Atlantic Coast Conference       #ceb888
#> 63                      Missouri Valley Football Conference       #00a26b
#> 64                                       Big Ten Conference       #e31937
#> 65                                               Ivy League       #005730
#> 66                                  Mid-American Conference       #00573c
#> 67                             Coastal Athletic Association       #004990
#> 68                                                Minnesota       #98012e
#> 69                                               Ivy League       #000000
#> 70                                       Big Ten Conference       #ce0e2d
#> 71                                           Conference USA       #7e141b
#> 72                                 Mountain West Conference       #ba0c2f
#> 73                                                 So. Cal.       #981a31
#> 74                                               Ivy League       #7ba4db
#> 75                                               Ivy League       #b31b1b
#> 76                                                 Empire 8       #0058a9
#> 77                                           Liberty League       #4f1079
#> 78                                           Liberty League       #000000
#> 79       Massachusetts State Collegiate Athletic Conference       #bf2f38
#> 80                                Atlantic Coast Conference       #000e54
#> 81                                           Liberty League       #f8d000
#> 82                                                     Ohio       #f6c406
#> 83                                  Mid-American Conference       #fd5000
#> 84                                                Heartland       #4e2d8a
#> 85                                                     Ohio       #d55929
#> 86                                  Mid-American Conference       #c41230
#> 87                                       Big Ten Conference       #ba0c2f
#> 88                                  Mid-American Conference       #154734
#> 89                                          Independent DII       #008265
#> 90                                        Big 12 Conference       #fe5c00
#> 91                                Great American Conference       #00498e
#> 92                                  Southeastern Conference       #002b5c
#> 93                                Great American Conference       #841617
#> 94                               United Athletic Conference       #592d82
#> 95                                           Rocky Mountain       #007954
#> 96                                                 Michigan       #ffc423
#> 97                                 Mountain West Conference       #003594
#> 98                                  Mid-American Conference       #041e42
#> 99                                  Southeastern Conference       #990000
#> 100                        Southwestern Athletic Conference       #790000
#> 101                        Southwestern Athletic Conference       #e9a900
#> 102                                                    SIAC       #eaab00
#> 103                              Middle Atlantic Conference       #c82e48
#> 104                        Southwestern Athletic Conference       #4b0058
#> 105                                             Presidents'       #0b2340
#> 106                                                    SIAC       #025399
#> 107                                     American Conference       #003595
#> 108                                            Northeast 10       #ffbc15
#> 109                                               Heartland       #f78f1e
#> 110                                               Lone Star       #245397
#> 111                                     Sun Belt Conference       #000000
#> 112                               Great American Conference       #28825a
#> 113                        Southwestern Athletic Conference       #e0aa0f
#> 114                                               Northwest       #46256a
#> 115                                     Sun Belt Conference       #cc092f
#> 116                               Great American Conference       #ffd20a
#> 117                                            Northeast 10       #004b87
#> 118                                       Pac-12 Conference       #dc4405
#> 119                                                    CCIW       #00437c
#> 120                                            Northern Sun       #002d62
#> 121                Northern Athletics Collegiate Conference       #00549f
#> 122                 Southern Collegiate Athletic Conference       #b20838
#> 123                              United Athletic Conference       #8e0b0b
#> 124                                            Old Dominion       #012853
#> 125                                                So. Cal.       #b5121b
#> 126                                               Northwest       #b4183a
#> 127                                 Mid-American Conference       #ba0c2f
#> 128                                               USA South       #215732
#> 129                                            Northeast 10       #86a7bb
#> 130                                             Presidents'       #00583d
#> 131                                                    <NA>       #613394
#> 132                        Southwestern Athletic Conference       #7b1831
#> 133                                          Rocky Mountain       #f5bc21
#> 134                  Pennsylvania State Athletic Conference       #7a001f
#> 135                                               Heartland       #46166a
#> 136                                                    CIAA       #ffec9f
#> 137                                            Old Dominion       #990022
#> 138                                          Patriot League       #000060
#> 139                                 Mid-American Conference       #005bbb
#> 140                                          Liberty League       #e77324
#> 141                                 Pioneer Football League       #0d1361
#> 142                  Pennsylvania State Athletic Conference       #922135
#> 143                                                So. Cal.       #3b2361
#> 144                            Coastal Athletic Association       #ff4713
#> 145                                       Pac-12 Conference       #a6192e
#> 146                  Pennsylvania State Athletic Conference       #dda10e
#> 147                                               Minnesota       #173a79
#> 148                                             Presidents'       #c71230
#> 149                                          South Atlantic       #f2682a
#> 150                                                    CCIW       #ce0e2d
#> 151                                          South Atlantic       #0c233f
#> 152                                     Landmark Conference       #bf2e1a
#> 153                              United Athletic Conference       #a7a9ac
#> 154                                    Northeast Conference       #1b49a2
#> 155                                       Big 12 Conference       #000000
#> 156                                 Mid-American Conference       #4c0027
#> 157                                             Mid America       #d31145
#> 158                                                    SIAC       #770022
#> 159                                               Lone Star       #ad1d37
#> 160                           Southern Athletic Association       #f5d116
#> 161                                             Mid America       #002d62
#> 162                                          Rocky Mountain       #650934
#> 163                                  Ohio Valley Conference       #2e3192
#> 164                                Mountain East Conference       #651d32
#> 165                                      Big Ten Conference       #061440
#> 166                                        FCS Independents       #006700
#> 167                                       Big 12 Conference       #000000
#> 168                  Pennsylvania State Athletic Conference       #133880
#> 169                              American Rivers Conference       #881922
#> 170                                          Patriot League       #821019
#> 171                                          Rocky Mountain       #011e47
#> 172                                Mountain East Conference       #74043a
#> 173                  Pennsylvania State Athletic Conference       #016f54
#> 174                Northern Athletics Collegiate Conference       #572a31
#> 175                                               Minnesota       #701d45
#> 176                                                 Midwest       #533379
#> 177                                     Landmark Conference       #6b1a31
#> 178                                 Pioneer Football League       #000000
#> 179                                 Pioneer Football League       #004b8d
#> 180                         Mid-Eastern Athletic Conference       #009cdb
#> 181                                              Gulf South       #00753e
#> 182                                             North Coast       #c8032b
#> 183                                              Centennial       #ed192d
#> 184                                     American Conference       #a41e35
#> 185                                 Pioneer Football League       #005596
#> 186                                    Northeast Conference       #002d62
#> 187                  Pennsylvania State Athletic Conference       #dd0632
#> 188                                              Ivy League       #082a74
#> 189                               Great American Conference       #f05423
#> 190                                     Southern Conference       #002d61
#> 191                                      American Southwest       #002b44
#> 192                                  Ohio Valley Conference       #000000
#> 193                              United Athletic Conference       #660819
#> 194                                 Mid-American Conference       #006938
#> 195                                               Lone Star       #006430
#> 196                                                    <NA>       #434445
#> 197                  Pennsylvania State Athletic Conference       #bb131a
#> 198                                                    SIAC       #eb7135
#> 199                                                    CIAA       #1235c5
#> 200                               Atlantic Coast Conference       #003594
#> 201                            Coastal Athletic Association       #020303
#> 202                                          South Atlantic       #1e376d
#> 203                                             Mid America       #c29209
#> 204                                          Patriot League       #00205b
#> 205                                                    CIAA       #1468b2
#> 206                              Middle Atlantic Conference       #003f87
#> 207                                                   GLIAC       #ffc423
#> 208                       Great Midwest Athletic Conference       #ff8300
#> 209                                     American Conference       #003366
#> 210                                          Conference USA       #091f3f
#> 211                  Pennsylvania State Athletic Conference       #fec526
#> 212                                          Patriot League       #830032
#> 213                                             Mid America       #a69671
#> 214                                                    SIAC       #f9bd0a
#> 215                                               Heartland       #1b295b
#> 216                                              Centennial       #25377d
#> 217                                          Rocky Mountain       #004785
#> 218                                  Ohio Valley Conference       #c12535
#> 219                                             Presidents'       #8b732f
#> 220                                                    <NA>       #016600
#> 221                                                    <NA>       #fc671a
#> 222                                     Sun Belt Conference       #0039a6
#> 223                                              Centennial       #f4711f
#> 224                                Mountain East Conference       #004f93
#> 225                                              Ivy League       #411e09
#> 226                                                    <NA>       #d01b35
#> 227                                               USA South       #007853
#> 228                                           Upper Midwest       #f36917
#> 229                                            Old Dominion       #910028
#> 230                            Coastal Athletic Association       #0067ac
#> 231                                               Heartland       #0b486d
#> 232                               Great American Conference       #a48544
#> 233                            Coastal Athletic Association       #091f3f
#> 234                               Great American Conference       #7a0026
#> 235                       Great Midwest Athletic Conference       #0d1d41
#> 236                                             Presidents'       #1c4077
#> 237                                    Southland Conference       #00539c
#> 238                               Atlantic Coast Conference       #f56600
#> 239                           Commonwealth Coast Conference       #004b44
#> 240                Northern Athletics Collegiate Conference       #ba0c2f
#> 241                                                 Midwest       #014a91
#> 242                     Missouri Valley Football Conference       #ce1126
#> 243                  Pennsylvania State Athletic Conference       #aa0632
#> 244                                             Great Lakes       #880c2c
#> 245                                      Big Ten Conference       #231f20
#> 246                        Southwestern Athletic Conference       #123297
#> 247                                Mountain West Conference       #0038a8
#> 248                                                    Ohio       #28334a
#> 249                                                    CIAA       #002d56
#> 250                                       Big 12 Conference       #0051ba
#> 251                                       Big 12 Conference       #330a57
#> 252                                 Mid-American Conference       #002664
#> 253                                     Southern Conference       #582c83
#> 254                                                    SIAC       #ffcf06
#> 255                  Pennsylvania State Athletic Conference       #c6b884
#> 256                       Great Midwest Athletic Conference       #3b2e81
#> 257                                                So. Cal.       #004812
#> 258                                    Southland Conference       #000000
#> 259                                                    SIAC       #083254
#> 260                                                    <NA>       #1b3667
#> 261                                          Patriot League       #6c2b2a
#> 262                     Missouri Valley Football Conference       #cd1241
#> 263                                          South Atlantic       #000000
#> 264                                               Northwest       #f37737
#> 265                                          Conference USA       #0a254e
#> 266                                                    CIAA       #fc6c0f
#> 267                                    Northeast Conference       #50c9f7
#> 268                                     Sun Belt Conference       #003087
#> 269                                     American Conference       #004991
#> 270                                     Landmark Conference       #15283f
#> 271                                               Minnesota       #09426a
#> 272                                     Southern Conference       #00386b
#> 273                                               Heartland       #ddac14
#> 274                                            Northern Sun       #480059
#> 275                                                    <NA>       #ad162c
#> 276                                 Pioneer Football League       #e53730
#> 277                                          South Atlantic       #004b8d
#> 278                                          Liberty League       #762334
#> 279                                      American Southwest       #492f92
#> 280                                               USA South       #5f0014
#> 281                                    Southland Conference       #00529c
#> 282                                 Southeastern Conference       #000000
#> 283                                     Southern Conference       #ff7f29
#> 284       New England Women's and Men's Athletic Conference       #244788
#> 285                                    Northeast Conference       #036857
#> 286                                       Big 12 Conference       #154734
#> 287                               Atlantic Coast Conference       #f47423
#> 288                                                   GLIAC       #facd03
#> 289                                          Conference USA       #036eb7
#> 290                                                  NESCAC       #365a8a
#> 291                                                    SIAC       #580d69
#> 292                           Southern Athletic Association       #20145f
#> 293                                           Upper Midwest       #8d191b
#> 294                               Atlantic Coast Conference       #8c1515
#> 295                        Southwestern Athletic Conference       #005328
#> 296                                             Great Lakes       #f0dbaa
#> 297                                             Mid America       #f6cf3c
#> 298                            Coastal Athletic Association       #051844
#> 299                                      American Southwest       #98002e
#> 300                                 Pioneer Football League       #094fa3
#> 301                         Mid-Eastern Athletic Conference       #014786
#> 302                                                    <NA>       #0d0c0c
#> 303                                               Heartland       #002d5d
#> 304                                     American Conference       #00205b
#> 305                                              Centennial       #a51e36
#> 306                                          Rocky Mountain       #4e2683
#> 307                                     American Conference       #00225b
#> 308                         Mid-Eastern Athletic Conference       #880023
#> 309                                     American Conference       #005035
#> 310                                     Sun Belt Conference       #840029
#> 311                                             Mid America       #004d86
#> 312                                Mountain West Conference       #cf0a2c
#> 313                                Mountain West Conference       #041e42
#> 314                                    Northeast Conference       #041e42
#> 315                                              New Jersey       #154c7d
#> 316                                          South Atlantic       #d02030
#> 317                                    Southland Conference       #c41230
#> 318                            Coastal Athletic Association       #0505aa
#> 319                                Mountain West Conference       #01402a
#> 320                                 Southeastern Conference       #500000
#> 321                         Mid-Eastern Athletic Conference       #0c8968
#> 322                              United Athletic Conference       #663399
#> 323                                      Big Sky Conference       #13558d
#> 324                                Mountain West Conference       #c8102e
#> 325                                     Landmark Conference       #031832
#> 326                     Missouri Valley Football Conference       #473282
#> 327                                      Big Sky Conference       #003976
#> 328                                    Southland Conference       #492f91
#> 329       New England Women's and Men's Athletic Conference       #822130
#> 330                              Middle Atlantic Conference       #c41230
#> 331                       Great Midwest Athletic Conference       #ffcf28
#> 332                                       Big 12 Conference       #c8102e
#> 333                                      Big Ten Conference       #00934b
#> 334                                               Northwest       #ffc423
#> 335                                            Northeast 10       #fedc1e
#> 336                                     American Conference       #068f33
#> 337                               Atlantic Coast Conference       #041e42
#> 338                                      Big Sky Conference       #00311e
#> 339                        Southwestern Athletic Conference       #582c83
#> 340                                 Pioneer Football League       #194896
#> 341                                               Northwest       #680001
#> 342                                      Big Ten Conference       #ceb888
#> 343                                 Southeastern Conference       #af5c37
#> 344                                            Old Dominion       #fcdf12
#> 345                           Southern Athletic Association       #cf152d
#> 346                                       Big 12 Conference       #0047ba
#> 347                                    Northeast Conference       #00214d
#> 348                Northern Athletics Collegiate Conference       #5a3f99
#> 349                                          Liberty League       #ed3023
#> 350                            Coastal Athletic Association       #a40012
#> 351                                      Big Sky Conference       #c72026
#> 352                                              New Jersey       #8b0e04
#> 353                                          Conference USA       #f56423
#> 354                                     Southern Conference       #005485
#> 355                                       Big 12 Conference       #be0000
#> 356                                                    SIAC       #280298
#> 357                                    Southland Conference       #215732
#> 358                                  Ohio Valley Conference       #c8102e
#> 359                                                 Midwest       #5b2b82
#> 360                                                    CIAA       #6a1432
#> 361                           Southern Athletic Association       #d0b786
#> 362       New England Women's and Men's Athletic Conference       #f26722
#> 363                  Pennsylvania State Athletic Conference       #0b2240
#> 364                                     Sun Belt Conference       #450084
#> 365                                    Conference Carolinas       #0068b3
#> 366                              American Rivers Conference       #b20838
#> 367                               Atlantic Coast Conference       #a80000
#> 368                               Great American Conference       #003da5
#> 369                         Mid-Eastern Athletic Conference       #7d1315
#> 370                                          Patriot League       #9e0712
#> 371                                          Rocky Mountain       #162856
#> 372                     Missouri Valley Football Conference       #0033a0
#> 373                                     Sun Belt Conference       #ffc72c
#> 374                                 Southeastern Conference       #73000a
#> 375                               Atlantic Coast Conference       #232d4b
#> 376                        Southwestern Athletic Conference       #004b97
#> 377                                            Northeast 10       #071689
#> 378                                                    <NA>       #e51d3a
#> 379                                             Great Lakes       #502583
#> 380                                            Northern Sun       #3a1707
#> 381                           Southern Athletic Association       #000000
#> 382                               Atlantic Coast Conference       #6a2c3e
#> 383                                                    <NA>       #00529b
#> 384                                                    <NA>       #434445
#> 385                                             Presidents'       #a20012
#> 386                                      Big Ten Conference       #2774ae
#> 387                                               Minnesota       #ce153e
#> 388                                             Presidents'       #daad27
#> 389                                    Southland Conference       #393996
#> 390                            Coastal Athletic Association       #990000
#> 391                                                 Midwest       #e12a3d
#> 392                                          Conference USA       #5e0009
#> 393                              United Athletic Conference       #592b82
#> 394                                       Big 12 Conference       #4d1979
#> 395                              American Rivers Conference       #452d7d
#> 396                                  Ohio Valley Conference       #ff6700
#> 397                                 Southeastern Conference       #ff8200
#> 398                                  Ohio Valley Conference       #171796
#> 399                                     Southern Conference       #5a4099
#> 400                                     American Conference       #0c2340
#> 401                                                    <NA>       #e05e15
#> 402                                Mountain West Conference       #ff8200
#> 403                 Southern Collegiate Athletic Conference       #fdbe10
#> 404                                      Big Ten Conference       #33006f
#> 405                        Southwestern Athletic Conference       #860038
#> 406                                       Big 12 Conference       #da291c
#> 407                                     Southern Conference       #7badd3
#> 408                                             Presidents'       #b6964b
#> 409                       Great Midwest Athletic Conference       #004f9d
#> 410                                 Mid-American Conference       #0b2240
#> 411                                       Pac-12 Conference       #a60f2d
#> 412                                                Michigan       #0b335e
#> 413                                     Sun Belt Conference       #862633
#> 414                                             Great Lakes       #510c76
#> 415                                     American Conference       #006747
#> 416                                                    SIAC       #a32035
#> 417                                               Lone Star       #005daa
#> 418                                                 Midwest       #003865
#> 419                                              Centennial       #98012e
#> 420                                              Gulf South       #dd1a32
#> 421                                 Pioneer Football League       #794500
#> 422                                                    CIAA       #72171a
#> 423                                     Southern Conference       #ae122a
#> 424                                                 Midwest       #062336
#> 425                                    Northeast Conference       #00483a
#> 426                       Great Midwest Athletic Conference       #6e0022
#> 427                              American Rivers Conference       #f5822b
#> 428                                             Presidents'       #a93339
#> 429                                             Mid America       #003876
#> 430                                            Old Dominion       #000399
#> 431                                      Big Sky Conference       #18005a
#> 432                                              Gulf South       #d31d33
#> 433                              United Athletic Conference       #0033a1
#> 434                                Mountain East Conference       #ffcd32
#> 435                                              Centennial       #00674d
#> 436                                                    <NA>       #b5121b
#> 437                           Commonwealth Coast Conference       #feb610
#> 438                                               Lone Star       #42196e
#> 439                                               Lone Star       #6a1831
#> 440                                                    <NA>       #005dab
#> 441                                Mountain East Conference       #d2ac2a
#> 442                                               Wisconsin       #b38707
#> 443                                  Ohio Valley Conference       #4e1e8a
#> 444                                 Mid-American Conference       #532e1f
#> 445                                          Rocky Mountain       #c61230
#> 446                                     Southern Conference       #492f91
#> 447                                               Wisconsin       #0068b5
#> 448                                               Northwest       #930036
#> 449                                               Wisconsin       #cd1041
#> 450                              Middle Atlantic Conference       #0056ba
#> 451                                          Patriot League       #115740
#> 452                                                  NESCAC       #500082
#> 453                                                    Ohio       #92c648
#> 454                                                    CIAA       #bb0100
#> 455                                               Wisconsin       #023576
#> 456                           Commonwealth Coast Conference       #1a64b7
#> 457                                               Wisconsin       #850129
#> 458                Northern Athletics Collegiate Conference       #006241
#> 459                                               Wisconsin       #492f91
#> 460                                               Wisconsin       #0c233f
#> 461                                               Wisconsin       #5b3085
#> 462                                             North Coast       #d31145
#> 463                                     Southern Conference       #533b23
#> 464                                             North Coast       #f7be00
#> 465       New England Women's and Men's Athletic Conference       #c41230
#> 466                                      Big Ten Conference       #a00000
#> 467                                Mountain West Conference       #492f24
#> 468                     Missouri Valley Football Conference       #e51936
#> 469                        Southwestern Athletic Conference       #ee8601
#> 470                           Southern Athletic Association       #00205b
#> 471                                      American Southwest       #02215b
#> 472                                     Sun Belt Conference       #00b140
#> 473                                       Big 12 Conference       #eaaa00
#> 474                                        FCS Independents       #2f4f93
#> 475       New England Women's and Men's Athletic Conference       #005588
#> 476                                          Liberty League       #663a2b
#> 477                                       Pac-12 Conference       #b1102b
#> 478                                                Empire 8       #00462d
#> 479                                                Empire 8       #c00c26
#> 480                                                Michigan       #efb30f
#> 481                                                Michigan       #421d2f
#> 482                                               Minnesota       #002d62
#> 483                            Coastal Athletic Association       #000000
#> 484                                    Conference Carolinas       #00529b
#> 485                                                    SIAC       #ad141a
#> 486                              Middle Atlantic Conference       #004c23
#> 487                                      American Southwest       #5b2d83
#> 488                                                Michigan       #f36b23
#> 489                                  Ohio Valley Conference       #b3a068
#> 490                                             Great Lakes       #54237f
#> 491                                            Northern Sun       #c8102e
#> 492                                              New Jersey       #c20f2f
#> 493                     Missouri Valley Football Conference       #00669a
#> 494                                    Conference Carolinas       #d91e39
#> 495                               Great American Conference       #d02030
#> 496                                         Independent DII       #ce0e2d
#> 497                                             Great Lakes       #947e1b
#> 498                                              New Jersey       #571b04
#> 499                                            Old Dominion       #b80835
#> 500                                            Northeast 10       #0c233f
#> 501                Northern Athletics Collegiate Conference       #004712
#> 502                                               Lone Star       #eb0626
#> 503                                    Southland Conference       #ffc333
#> 504                       Great Midwest Athletic Conference       #00401f
#> 505                                          South Atlantic       #f2682a
#> 506                                    Northeast Conference       #300a48
#> 507                                          South Atlantic       #e30000
#> 508                                     Landmark Conference       #002857
#> 509                                            Northern Sun       #ffd02e
#> 510                                             Presidents'       #9a5627
#> 511                                               Lone Star       #e2383f
#> 512                                             Presidents'       #00355f
#> 513                                                So. Cal.       #4a217b
#> 514                                            Northern Sun       #4b09a2
#> 515                  Pennsylvania State Athletic Conference       #b42622
#> 516                                               USA South       #005288
#> 517                                              New Jersey       #092f56
#> 518                                             Great Lakes       #112845
#> 519                                                    <NA>       #082443
#> 520                                    Conference Carolinas       #8d754f
#> 521                           Commonwealth Coast Conference       #007b5f
#> 522                       Great Midwest Athletic Conference       #7fb0d6
#> 523                               Great American Conference       #542989
#> 524                                                 Midwest       #c10e3f
#> 525                                            Northern Sun       #492f91
#> 526                                               USA South       #9b2036
#> 527                                                So. Cal.       #751708
#> 528                                     Sun Belt Conference       #041e42
#> 529                                 Pioneer Football League       #512873
#> 530      Massachusetts State Collegiate Athletic Conference       #1b509e
#> 531                                               USA South       #fec325
#> 532                                             Great Lakes       #ea1c2d
#> 533                                                    <NA>       #00457c
#> 534                                               USA South       #003c78
#> 535                                    Southland Conference       #000000
#> 536                                                 Midwest       #d4282f
#> 537                                    Southland Conference       #dc6000
#> 538                                                So. Cal.       #00549a
#> 539                               Great American Conference       #2e3d50
#> 540                                              New Jersey       #01573c
#> 541                                               Northwest       #960a2c
#> 542                                               USA South       #d21f36
#> 543                                                    CIAA       #86b0c6
#> 544                                     Sun Belt Conference       #003768
#> 545       New England Women's and Men's Athletic Conference       #790032
#> 546                                             Presidents'       #083150
#> 547                              American Rivers Conference       #ea0029
#> 548      Massachusetts State Collegiate Athletic Conference       #edb317
#> 549                                               Minnesota       #000000
#> 550                              Middle Atlantic Conference       #ffe315
#> 551                                            Old Dominion       #900028
#> 552                                              New Jersey       #000000
#> 553      Massachusetts State Collegiate Athletic Conference       #054e39
#> 554                  Pennsylvania State Athletic Conference       #c0b45f
#> 555                                                  NESCAC       #032d58
#> 556                                             North Coast       #e82524
#> 557                                Mountain East Conference       #75243e
#> 558                                      Big Ten Conference       #9d2235
#> 559                                 Pioneer Football League       #2f99d4
#> 560                                      Big Sky Conference       #002855
#> 561                                      Big Sky Conference       #ef8c00
#> 562                                                    CCIW       #006f51
#> 563                                            Northern Sun       #d8ab27
#> 564                                                    CCIW       #b20838
#> 565                       Great Midwest Athletic Conference       #513093
#> 566                                     Sun Belt Conference       #ce181e
#> 567                                      Big Sky Conference       #ba1c21
#> 568                            Coastal Athletic Association       #127dbe
#> 569                                                Empire 8       #00502f
#> 570                                              New Jersey       #005394
#> 571                                                Empire 8       #00467f
#> 572                                                    Ohio       #00275c
#> 573                               Great American Conference       #255f2b
#> 574                                                    CCIW       #f16723
#> 575                                          Patriot League       #790000
#> 576                                     Landmark Conference       #1f3361
#> 577                                                    <NA>       #871c30
#> 578                                     Sun Belt Conference       #006f71
#> 579                                                    <NA>       #124d39
#> 580                                       Pac-12 Conference       #501214
#> 581                                       Pac-12 Conference       #0f2439
#> 582                                                  NESCAC       #012778
#> 583                                                    CIAA       #a9712c
#> 584                                      Big Sky Conference       #a10022
#> 585                                                    Ohio       #bf2037
#> 586                                 Southeastern Conference       #9e1b32
#> 587                                                  NESCAC       #d72121
#> 588                                          Conference USA       #fdbb30
#> 589                                                  NESCAC       #ffffff
#> 590                                Mountain East Conference       #d31145
#> 591                                 Southeastern Conference       #5d1725
#> 592                                                  NESCAC       #062f87
#> 593                                     American Conference       #000000
#> 594                                          South Atlantic       #182441
#> 595                                             North Coast       #613394
#> 596                                                Michigan       #e72623
#> 597                                      Big Ten Conference       #ff5f05
#> 598                                                    Ohio       #cca05b
#> 599                                       Pac-12 Conference       #004c23
#> 600                                                Empire 8       #633394
#> 601                                    Conference Carolinas       #000000
#> 602                  Pennsylvania State Athletic Conference       #fcb040
#> 603                                                Empire 8       #c02f39
#> 604                                               Minnesota       #00447c
#> 605      Massachusetts State Collegiate Athletic Conference       #0f223f
#> 606                                       Big 12 Conference       #cfb87c
#> 607                           Southern Athletic Association       #8c2129
#> 608                              Middle Atlantic Conference       #003767
#> 609                                             Great Lakes       #1a2d5d
#> 610                                                Empire 8       #0b2240
#> 611                                             North Coast       #ad0935
#> 612                                                    CCIW       #002857
#> 613                                     Landmark Conference       #002856
#> 614                            Coastal Athletic Association       #3d2777
#> 615                           Commonwealth Coast Conference       #65448b
#> 616      Massachusetts State Collegiate Athletic Conference       #004b8e
#> 617                Northern Athletics Collegiate Conference       #245699
#> 618                                        FBS Independents       #0c2340
#> 619                                                So. Cal.       #ab1d38
#> 620                                               Northwest       #002d62
#> 621                 Southern Collegiate Athletic Conference       #d1ac54
#> 622                           Southern Athletic Association       #f58023
#> 623                                                    Ohio       #35236a
#> 624                                            Northern Sun       #8e0a26
#> 625                                                    Ohio       #291f2e
#> 626                                                    Ohio       #ff5324
#> 627                                              Ivy League       #004a81
#> 628                                           Upper Midwest       #06496f
#> 629                       Great Midwest Athletic Conference       #113d2a
#> 630                                           Upper Midwest       #de1b22
#> 631                           Commonwealth Coast Conference       #008265
#> 632                                Mountain East Conference       #ff4c00
#> 633                                          Patriot League       #110e42
#> 634                         Mid-Eastern Athletic Conference       #003a63
#> 635                              Middle Atlantic Conference       #005747
#> 636                                          Conference USA       #00539f
#> 637                              American Rivers Conference       #1c3c75
#> 638                                                    SIAC       #fcd309
#> 639                                     American Conference       #1a5632
#> 640                        Southwestern Athletic Conference       #f89728
#> 641                                           Upper Midwest       #5c2f92
#> 642                                                    <NA>       #fff200
#> 643                               Atlantic Coast Conference       #782f40
#> 644                                                    <NA>       #f0b310
#> 645                                               USA South       #df1c2b
#> 646                                          Conference USA       #cc0000
#> 647                                            Northern Sun       #0a2e6e
#> 648                                 Pioneer Football League       #0a5640
#> 649                                            Northern Sun       #ce0e2d
#> 650                                 Southeastern Conference       #0021a5
#> 651                                     American Conference       #006747
#> 652                                           Upper Midwest       #291d40
#> 653                               Atlantic Coast Conference       #b3a369
#> 654                                     Sun Belt Conference       #00205b
#> 655                                                    SIAC       #840028
#> 656                                 Southeastern Conference       #ba0c2f
#> 657                  Pennsylvania State Athletic Conference       #d11042
#> 658                                          Rocky Mountain       #131f48
#> 659                                Mountain West Conference       #005737
#> 660                              American Rivers Conference       #feba12
#> 661                Northern Athletics Collegiate Conference       #fec425
#> 662                                                 Midwest       #ee3124
#> 663                                       Big 12 Conference       #ae192d
#> 664                                                 Midwest       #015a9c
#> 665                                       Pac-12 Conference       #0033a0
#> 666                              American Rivers Conference       #aa985d
#> 667                                                  NESCAC       #3f1f69
#> 668                                      Big Sky Conference       #000000
#> 669                                                    CCIW       #00a2e0
#> 670                                                    CCIW       #014576
#> 671                                                    CCIW       #0057a8
#> 672                                      Big Ten Conference       #492f92
#> 673                     Missouri Valley Football Conference       #85283d
#> 674                                 Southeastern Conference       #a32136
#> 675                                                 Midwest       #8b0021
#> 676       New England Women's and Men's Athletic Conference       #862633
#> 677                                             North Coast       #ffce34
#> 678                                      Big Ten Conference       #970310
#> 679                                               Heartland       #800000
#> 680                                        FBS Independents       #062340
#> 681                                             North Coast       #ce0e19
#> 682                                       Big 12 Conference       #ffc627
#> 683                                             Mid America       #e51837
#> 684                     Missouri Valley Football Conference       #002148
#> 685                                 Southeastern Conference       #0033a0
#> 686                               Atlantic Coast Conference       #c9001f
#> 687                                          Conference USA       #e13a3e
#> 688                                 Southeastern Conference       #461d76
#> 689                                     American Conference       #0e1d41
#> 690                               Atlantic Coast Conference       #003ca6
#> 691                           American Southwest Conference       #ff9da7
#> 692                              American Rivers Conference       #edc948
#> 693                                       Big 12 Conference       #fa4238
#> 694                                      Big Sky Conference       #0133a0
#> 695                                      Big Ten Conference       #0082cb
#> 696                            Coastal Athletic Association       #002648
#> 697            College Conference of Illinois and Wisconsin       #f28e2b
#> 698            Central Intercollegiate Athletic Association       #bab0ac
#> 699                               Conference of New England       #9c755f
#> 700                                          Conference USA       #002638
#> 701                                    Conference Carolinas       #e15759
#> 702                                   Centennial Conference       #e15759
#> 703                                                Empire 8       #4e79a7
#> 704                                        FBS Independents       #76b7b2
#> 705                                        FCS Independents       #9c755f
#> 706                       Great Midwest Athletic Conference       #76b7b2
#> 707         Great Lakes Intercollegiate Athletic Conference       #ff9da7
#> 708                           Great Lakes Valley Conference       #bab0ac
#> 709                                   Gulf South Conference       #edc948
#> 710                               Great American Conference       #76b7b2
#> 711                Heartland Collegiate Athletic Conference       #bab0ac
#> 712                                              Ivy League       #18563f
#> 713                                    Lone Star Conference       #9c755f
#> 714                                     Landmark Conference       #edc948
#> 715                                          Liberty League       #edc948
#> 716                                 Mid-American Conference       #009844
#> 717      Massachusetts State Collegiate Athletic Conference       #ff9da7
#> 718                         Mid-Eastern Athletic Conference       #582c82
#> 719                                Mountain East Conference       #59a14f
#> 720       Mid-America Intercollegiate Athletics Association       #bab0ac
#> 721           Michigan Intercollegiate Athletic Association       #4e79a7
#> 722           Minnesota Intercollegiate Athletic Conference       #bab0ac
#> 723                     Missouri Valley Football Conference       #9c755f
#> 724                             Middle Atlantic Conferences       #59a14f
#> 725                                      Midwest Conference       #4e79a7
#> 726                                Mountain West Conference       #4e2d7f
#> 727                Northern Athletics Collegiate Conference       #e15759
#> 728                                                    <NA>       #e15759
#> 729                         North Coast Athletic Conference       #e15759
#> 730                                 Northeast-10 Conference       #ff9da7
#> 731                                    Northeast Conference       #035f9b
#> 732           New England Small College Athletic Conference       #76b7b2
#> 733       New England Women's and Men's Athletic Conference       #76b7b2
#> 734                          New Jersey Athletic Conference       #59a14f
#> 735                 Northern Sun Intercollegiate Conference       #9c755f
#> 736                                    Northwest Conference       #f28e2b
#> 737                                Ohio Athletic Conference       #edc948
#> 738                        Old Dominion Athletic Conference       #59a14f
#> 739                                  Ohio Valley Conference       #a51844
#> 740                         Presidents' Athletic Conference       #edc948
#> 741                  Pennsylvania State Athletic Conference       #4e79a7
#> 742                                       Pac-12 Conference       #001a6f
#> 743                                          Patriot League       #00205a
#> 744                                 Pioneer Football League       #ff9da7
#> 745                      Rocky Mountain Athletic Conference       #59a14f
#> 746                           Southern Athletic Association       #f28e2b
#> 747                 Southern Collegiate Athletic Conference       #b07aa1
#> 748 Southern California Intercollegiate Athletic Conference       #4e79a7
#> 749                                 Southeastern Conference       #012d74
#> 750            Southern Intercollegiate Athletic Conference       #bab0ac
#> 751                        Southwestern Athletic Conference       #e2201b
#> 752                                     Southern Conference       #001588
#> 753                                    Southland Conference       #c1a552
#> 754                                     Sun Belt Conference       #0c2140
#> 755                       Upper Midwest Athletic Conference       #ff9da7
#> 756                           USA South Athletic Conference       #bab0ac
#> 757                             Western Athletic Conference       #8a2432
#> 758           Wisconsin Intercollegiate Athletic Conference       #bab0ac
#>     color_secondary color_source division
#> 1           #c09a05         espn     DIII
#> 2           #300e12         logo     DIII
#> 3           #010101         logo      DII
#> 4           #dbcca6         espn      FBS
#> 5           #ffffff         espn      FCS
#> 6           #dbdbdb         espn      FCS
#> 7           #231f20         logo     DIII
#> 8           #face06         logo      DII
#> 9           #fed523         espn     DIII
#> 10          #03b186         espn      FCS
#> 11          #000000         logo      DII
#> 12          #80262a         logo      DII
#> 13          #bababa         logo     DIII
#> 14          #231f20         logo     <NA>
#> 15          #dfa576         logo     DIII
#> 16          #292f35         logo     DIII
#> 17          #c6beb6         espn     DIII
#> 18          #232021         logo      DII
#> 19          #e2735c         logo      DII
#> 20          #ffffff         espn      FBS
#> 21          #fbbf16         espn     DIII
#> 22          #64747f         logo     DIII
#> 23             <NA>         espn      FCS
#> 24          #003366         espn      FBS
#> 25          #ffffff         espn      FBS
#> 26          #b2b3b2         espn     DIII
#> 27          #1e2f40         logo      DII
#> 28          #804444         logo     DIII
#> 29          #707499         logo     <NA>
#> 30          #a9a9aa         espn     DIII
#> 31          #fcb71c         logo      DII
#> 32          #c5ad84         logo      DII
#> 33          #686d86         logo      DII
#> 34          #828995         logo     DIII
#> 35          #41312a         logo     DIII
#> 36          #fd8404         logo      DII
#> 37          #ffffff         espn      FBS
#> 38          #825a65         logo     DIII
#> 39          #ffc423         logo      DII
#> 40          #d0a360         logo      DII
#> 41          #231f20         logo      DII
#> 42          #eecc0a         logo     DIII
#> 43          #eed897         espn      FCS
#> 44          #ffcb05         espn      FBS
#> 45          #0f594e         logo      DII
#> 46          #005745         logo      DII
#> 47          #d18c29         espn     DIII
#> 48          #7e683c         logo      DII
#> 49          #fab41c         espn      FBS
#> 50          #4c3c1e         logo      DII
#> 51          #589784         logo      DII
#> 52          #000000         espn      FBS
#> 53          #bc0940         logo     DIII
#> 54          #cf142b         espn      FBS
#> 55          #f7a7a9         logo     DIII
#> 56          #bc955c         espn      FCS
#> 57          #666666         espn      FCS
#> 58          #ffffff         espn      FBS
#> 59          #ffc72c         espn      FBS
#> 60          #ffffff         espn      FBS
#> 61          #13294b         espn      FBS
#> 62          #2c2a29         espn      FBS
#> 63          #c2c3c0         espn      FCS
#> 64          #ffffff         espn      FBS
#> 65          #000000         espn      FCS
#> 66          #cdb97d         espn      FBS
#> 67          #c3c4c6         espn      FCS
#> 68          #ffffff         espn     DIII
#> 69          #ff6000         espn      FCS
#> 70          #ffffff         espn      FBS
#> 71          #231f20         espn      FBS
#> 72          #a7a8aa         espn      FBS
#> 73          #feba15         espn     DIII
#> 74          #183863         espn      FCS
#> 75          #ffffff         espn      FCS
#> 76          #45515d         logo     DIII
#> 77          #fe6317         logo     DIII
#> 78             <NA>         logo     DIII
#> 79          #000000         espn     DIII
#> 80          #ff431b         espn      FBS
#> 81          #093c71         logo     DIII
#> 82          #41250d         logo     DIII
#> 83          #4f2c1d         espn      FBS
#> 84          #ded27c         espn     DIII
#> 85          #4b3c37         logo     DIII
#> 86          #ffffff         espn      FBS
#> 87          #a8adb4         espn      FBS
#> 88          #ffffff         espn      FBS
#> 89          #231f20         logo      DII
#> 90          #000000         espn      FBS
#> 91          #ffda01         logo      DII
#> 92          #f26522         espn      FBS
#> 93          #8f5a5a         logo      DII
#> 94          #b1b3b3         espn      FCS
#> 95          #11352a         logo      DII
#> 96          #bca77d         logo     DIII
#> 97          #ffffff         espn      FBS
#> 98          #c5b783         espn      FBS
#> 99          #ffffff         espn      FBS
#> 100         #ffffff         espn      FCS
#> 101         #0a0a0a         espn      FCS
#> 102         #35538f         logo      DII
#> 103         #000000         espn     DIII
#> 104         #46166a         espn      FCS
#> 105            <NA>         logo     DIII
#> 106         #e6e3a9         logo      DII
#> 107         #d0b787         espn      FBS
#> 108         #f7da8d         logo      DII
#> 109         #5f4120         logo     DIII
#> 110         #f0c33b         logo      DII
#> 111         #ffcd00         espn      FBS
#> 112         #110f0e         logo      DII
#> 113         #eaaa00         espn      FCS
#> 114         #d41e47         espn     DIII
#> 115         #000000         espn      FBS
#> 116         #02634e         logo      DII
#> 117         #b7c0c6         logo      DII
#> 118         #000000         espn      FBS
#> 119         #ffe100         logo     DIII
#> 120         #f7e23e         logo      DII
#> 121         #000000         espn     DIII
#> 122         #fdb913         logo     DIII
#> 123            <NA>         espn      FCS
#> 124         #fdbb30         espn     DIII
#> 125            <NA>         logo     DIII
#> 126         #ffffff         espn     DIII
#> 127         #ffffff         espn      FBS
#> 128         #f2a900         espn     DIII
#> 129         #0074c1         logo      DII
#> 130         #6e9061         logo     DIII
#> 131            <NA>         logo     <NA>
#> 132         #e9aa12         espn      FCS
#> 133         #445540         logo      DII
#> 134         #36282a         logo      DII
#> 135         #ffffff         espn     DIII
#> 136         #7b614e         logo      DII
#> 137         #8d724b         espn     DIII
#> 138         #00316e         espn      FCS
#> 139         #ffffff         espn      FBS
#> 140         #4e4038         logo     DIII
#> 141         #00a3e0         espn      FCS
#> 142         #3e2728         logo      DII
#> 143         #fec223         espn     DIII
#> 144         #2e1811         logo      FCS
#> 145         #000000         espn      FBS
#> 146         #6a5322         logo      DII
#> 147         #edac09         espn     DIII
#> 148         #916b71         logo     DIII
#> 149         #0c233f         espn      DII
#> 150         #000000         logo     DIII
#> 151         #cb152f         espn      DII
#> 152         #cf9b63         logo     DIII
#> 153         #8e959a         espn      FCS
#> 154         #d1d5d8         espn      FCS
#> 155         #b4a169         espn      FBS
#> 156         #fbab18         espn      FBS
#> 157         #6f0924         logo      DII
#> 158         #ffd600         logo      DII
#> 159         #482e30         logo      DII
#> 160         #f5ebb6         logo     DIII
#> 161         #ffdc00         logo      DII
#> 162         #231f20         logo      DII
#> 163         #ded090         espn      FCS
#> 164         #f2bb39         logo      DII
#> 165         #ffffff         espn      FBS
#> 166            <NA>         espn      FCS
#> 167         #e00122         espn      FBS
#> 168         #97824a         logo      DII
#> 169         #c8934a         espn     DIII
#> 170         #ffffff         espn      FCS
#> 171         #3f5572         logo      DII
#> 172         #8694a0         logo      DII
#> 173         #519682         logo      DII
#> 174         #ffc72e         espn     DIII
#> 175         #ffffff         espn     DIII
#> 176         #232020         logo     DIII
#> 177         #fd6b0d         espn     DIII
#> 178         #e51837         espn      FCS
#> 179         #ffffff         espn      FCS
#> 180         #d51c28         espn      FCS
#> 181         #000000         espn      DII
#> 182         #000000         logo     DIII
#> 183         #000000         espn     DIII
#> 184         #ffffff         espn      FBS
#> 185         #bec0c2         espn      FCS
#> 186         #b90b2e         espn      FCS
#> 187         #5e1725         logo      DII
#> 188         #a6163d         espn      FCS
#> 189         #461d12         logo      DII
#> 190         #ffc423         espn      FCS
#> 191         #e0ad13         espn     DIII
#> 192         #bebab9         espn      FCS
#> 193         #f0f0f0         espn      FCS
#> 194         #ffffff         espn      FBS
#> 195         #508f6b         logo      DII
#> 196            <NA>         logo     <NA>
#> 197         #b27f82         logo      DII
#> 198         #702b7c         logo      DII
#> 199         #7888ce         logo      DII
#> 200         #ffb81c         espn      FBS
#> 201         #b59a57         espn      FCS
#> 202         #daad27         espn      DII
#> 203         #7f6213         logo      DII
#> 204         #13b5ea         espn      FCS
#> 205            <NA>         logo      DII
#> 206         #a32638         espn     DIII
#> 207         #2d2521         logo      DII
#> 208         #402301         logo      DII
#> 209         #cc0000         espn      FBS
#> 210         #c3993f         espn      FBS
#> 211         #522d6e         logo      DII
#> 212         #909090         espn      FCS
#> 213         #ecc86e         logo      DII
#> 214         #2a307f         espn      DII
#> 215         #fdd106         espn     DIII
#> 216         #6cb3e9         espn     DIII
#> 217         #fdbf57         logo      DII
#> 218         #909090         espn      FCS
#> 219         #493a1a         logo     DIII
#> 220         #ecb010         espn     <NA>
#> 221         #553628         logo     <NA>
#> 222         #ffffff         espn      FBS
#> 223         #15569b         logo     DIII
#> 224         #4c7caf         logo      DII
#> 225         #949300         espn      FCS
#> 226         #99757b         logo     <NA>
#> 227         #d9dcdd         logo     DIII
#> 228         #000000         espn     DIII
#> 229         #dcddde         espn     DIII
#> 230            <NA>         espn      FCS
#> 231         #990000         espn     DIII
#> 232         #000000         logo      DII
#> 233         #5ab3e8         espn      FCS
#> 234         #4a2a31         logo      DII
#> 235         #bbbbbb         logo      DII
#> 236         #382940         logo     DIII
#> 237            <NA>         espn      FCS
#> 238         #ffffff         espn      FBS
#> 239         #b09a5f         espn     DIII
#> 240         #c83f5a         logo     DIII
#> 241            <NA>         logo     DIII
#> 242         #ffe716         espn      FCS
#> 243         #8b6b74         logo      DII
#> 244         #6e4b54         logo      DII
#> 245         #fcd116         espn      FBS
#> 246         #b5b7ba         espn      FCS
#> 247         #ffb81a         espn      FBS
#> 248         #cabba8         logo     DIII
#> 249         #fed205         logo      DII
#> 250         #e8000d         espn      FBS
#> 251         #e2e3e4         espn      FBS
#> 252         #eaab00         espn      FBS
#> 253         #ffffff         espn      FCS
#> 254         #006838         logo      DII
#> 255         #473333         logo      DII
#> 256         #a8a8aa         logo      DII
#> 257         #f89828         espn     DIII
#> 258         #ebebeb         espn      FCS
#> 259            <NA>         logo      DII
#> 260         #f1682a         logo     <NA>
#> 261         #b69e70         espn      FCS
#> 262         #f0f0f0         espn      FCS
#> 263         #ffffff         espn      DII
#> 264         #000000         espn     DIII
#> 265         #b72025         espn      FBS
#> 266         #05176f         logo      DII
#> 267         #ffbf00         espn      FCS
#> 268         #cb333b         espn      FBS
#> 269         #8e908f         espn      FBS
#> 270         #eaa22e         espn     DIII
#> 271            <NA>         logo     DIII
#> 272         #dca71d         espn      FCS
#> 273         #000000         espn     DIII
#> 274         #fbea00         logo      DII
#> 275         #231f20         logo     <NA>
#> 276         #f0f0f0         espn      FCS
#> 277         #efc814         espn      DII
#> 278         #000000         espn     DIII
#> 279         #fece1c         espn     DIII
#> 280         #c85e22         logo     DIII
#> 281            <NA>         espn      FCS
#> 282         #cfae70         espn      FBS
#> 283         #080808         espn      FCS
#> 284         #967d66         logo     DIII
#> 285         #66979b         logo      FCS
#> 286         #ffb81c         espn      FBS
#> 287         #035131         espn      FBS
#> 288         #453f32         logo      DII
#> 289         #ffffff         espn      FBS
#> 290         #ffffff         espn     DIII
#> 291         #e3d100         logo      DII
#> 292         #6e6697         logo     DIII
#> 293         #e19c25         espn     DIII
#> 294         #ffffff         espn      FBS
#> 295         #cf2d34         espn      FCS
#> 296         #005030         logo      DII
#> 297         #0d6937         logo      DII
#> 298            <NA>         espn      FCS
#> 299         #000000         espn     DIII
#> 300         #fed91a         espn      FCS
#> 301         #f47937         espn      FCS
#> 302            <NA>         logo     <NA>
#> 303         #f5ce3e         espn     DIII
#> 304         #c1c6c8         espn      FBS
#> 305            <NA>         logo     DIII
#> 306            <NA>         logo      DII
#> 307         #b5a67c         espn      FBS
#> 308         #c2c3c0         espn      FCS
#> 309         #a49665         espn      FBS
#> 310         #fdb913         espn      FBS
#> 311         #b4cbdb         logo      DII
#> 312         #cac8c8         espn      FBS
#> 313         #8a8d8f         espn      FBS
#> 314         #ffc425         espn      FCS
#> 315         #fbbc20         espn     DIII
#> 316         #8a8c8f         espn      DII
#> 317         #f0f0f0         espn      FCS
#> 318         #004684         espn      FCS
#> 319         #ffffff         espn      FBS
#> 320         #ffffff         espn      FBS
#> 321         #fdb813         espn      FCS
#> 322            <NA>         espn      FCS
#> 323         #ffc533         espn      FCS
#> 324         #000000         espn      FBS
#> 325         #ac9c66         espn     DIII
#> 326         #ffffff         espn      FCS
#> 327         #1b3069         espn      FCS
#> 328         #ed6118         espn      FCS
#> 329         #cdab6a         logo     DIII
#> 330         #000000         espn     DIII
#> 331         #826817         logo      DII
#> 332         #ffffff         espn      FBS
#> 333         #fff41b         espn      FBS
#> 334         #000000         espn     DIII
#> 335         #002762         logo      DII
#> 336         #ffffff         espn      FBS
#> 337         #ffc72c         espn      FBS
#> 338         #ebebeb         espn      FCS
#> 339         #eaaa00         espn      FCS
#> 340         #990134         espn      FCS
#> 341         #ffffff         espn     DIII
#> 342         #000000         espn      FBS
#> 343         #ffffff         espn      FBS
#> 344         #000000         espn     DIII
#> 345         #462d30         logo     DIII
#> 346         #002e5d         espn      FBS
#> 347         #a21d2b         espn      FCS
#> 348         #c4c6c8         espn     DIII
#> 349         #330a08         logo     DIII
#> 350         #c29472         espn      FCS
#> 351         #000000         espn      FCS
#> 352         #fdb913         espn     DIII
#> 353         #ffffff         espn      FBS
#> 354         #bc0023         espn      FCS
#> 355         #ffffff         espn      FBS
#> 356         #f78f1e         espn      DII
#> 357         #ffc72c         espn      FCS
#> 358         #000000         espn      FCS
#> 359         #eca413         logo     DIII
#> 360         #a4753e         logo      DII
#> 361         #5c3285         logo     DIII
#> 362         #163d6f         logo     DIII
#> 363         #ee3a43         logo      DII
#> 364         #cbb677         espn      FBS
#> 365         #244a68         logo      DII
#> 366         #f0b310         espn     DIII
#> 367         #0033a1         espn      FBS
#> 368         #ffd100         logo      DII
#> 369         #104897         espn      FCS
#> 370         #b90b2e         espn      FCS
#> 371         #76819c         logo      DII
#> 372         #ffd100         espn      FCS
#> 373         #231f20         espn      FBS
#> 374         #000000         espn      FBS
#> 375         #f84c1e         espn      FBS
#> 376         #ffc82d         espn      FCS
#> 377         #5f67a0         logo      DII
#> 378         #231f20         logo     <NA>
#> 379         #917aae         logo      DII
#> 380         #beaa70         logo      DII
#> 381         #ffcd00         espn     DIII
#> 382         #cf4520         espn      FBS
#> 383         #80a9cd         logo     <NA>
#> 384            <NA>         logo     <NA>
#> 385            <NA>         espn     DIII
#> 386         #f2a900         espn      FBS
#> 387         #7baed5         espn     DIII
#> 388         #195632         logo     DIII
#> 389         #bec0c2         espn      FCS
#> 390            <NA>         espn      FCS
#> 391         #ee7b87         logo     DIII
#> 392         #ffffff         espn      FBS
#> 393         #9578af         logo      FCS
#> 394         #ffffff         espn      FBS
#> 395         #d2b888         espn     DIII
#> 396         #102a5c         espn      FCS
#> 397         #ffffff         espn      FBS
#> 398         #f0f0f0         espn      FCS
#> 399         #ffde00         espn      FCS
#> 400         #f15a22         espn      FBS
#> 401            <NA>         logo     <NA>
#> 402         #041e42         espn      FBS
#> 403         #000000         espn     DIII
#> 404         #e8d3a2         espn      FBS
#> 405         #ffffff         espn      FCS
#> 406         #000000         espn      FBS
#> 407         #002856         espn      FCS
#> 408         #00183e         logo     DIII
#> 409         #7b868c         logo      DII
#> 410         #ffcd00         espn      FBS
#> 411         #4d4d4d         espn      FBS
#> 412            <NA>         logo     DIII
#> 413         #b1b1b1         espn      FBS
#> 414         #c4b6d4         logo      DII
#> 415         #418fde         espn      FBS
#> 416         #efad00         logo      DII
#> 417            <NA>         logo      DII
#> 418         #39524f         logo     DIII
#> 419         #fcb034         espn     DIII
#> 420         #000000         espn      DII
#> 421            <NA>         espn      FCS
#> 422         #261e1f         logo      DII
#> 423         #000000         espn      FCS
#> 424         #215379         logo     DIII
#> 425         #ffffff         espn      FCS
#> 426         #b7986b         logo      DII
#> 427         #000000         espn     DIII
#> 428         #231f20         logo     DIII
#> 429         #6a8bb0         logo      DII
#> 430         #d8d8d8         espn     DIII
#> 431         #ebebeb         espn      FCS
#> 432         #ffffff         espn      DII
#> 433         #db1a21         espn      FCS
#> 434         #050707         logo      DII
#> 435         #f5cc2e         espn     DIII
#> 436         #a87477         logo     <NA>
#> 437         #3a231c         logo     DIII
#> 438         #d9b962         logo      DII
#> 439            <NA>         logo      DII
#> 440         #f0b310         logo     <NA>
#> 441         #7d7149         logo      DII
#> 442         #febc28         logo     DIII
#> 443         #ffc90a         espn      FCS
#> 444         #f1c500         espn      FBS
#> 445         #5f6062         logo      DII
#> 446         #bf9e70         espn      FCS
#> 447         #8cbbdd         logo     DIII
#> 448         #000000         espn     DIII
#> 449         #936c74         logo     DIII
#> 450         #fdc743         espn     DIII
#> 451         #f0b323         espn      FCS
#> 452         #ffbe0a         espn     DIII
#> 453         #015f52         logo     DIII
#> 454            <NA>         espn      DII
#> 455         #f2b310         logo     DIII
#> 456         #fde133         logo     DIII
#> 457            <NA>         logo     DIII
#> 458         #000000         espn     DIII
#> 459         #ffde00         logo     DIII
#> 460         #bdbec0         logo     DIII
#> 461         #a2a9ad         logo     DIII
#> 462            <NA>         logo     DIII
#> 463         #f0f0f0         espn      FCS
#> 464         #5e2921         logo     DIII
#> 465         #db8b99         logo     DIII
#> 466         #ffffff         espn      FBS
#> 467         #ffc425         espn      FBS
#> 468         #690717         espn      FCS
#> 469         #ffd10a         espn      FCS
#> 470         #a2aaad         espn     DIII
#> 471         #b5985b         espn     DIII
#> 472         #000000         espn      FBS
#> 473         #002855         espn      FBS
#> 474         #e8c535         espn      FCS
#> 475         #aa8800         logo     DIII
#> 476         #ac1f2d         logo     DIII
#> 477         #13284c         espn      FBS
#> 478         #fbcd20         logo     DIII
#> 479         #38050a         logo     DIII
#> 480         #472766         logo     DIII
#> 481         #80143e         logo     DIII
#> 482         #b59859         espn     DIII
#> 483         #9f8343         espn      FCS
#> 484         #012e64         logo      DII
#> 485         #8e4f53         logo      DII
#> 486         #e6b71b         espn     DIII
#> 487         #fec52f         espn     DIII
#> 488         #0a2343         logo     DIII
#> 489         #6c6146         logo      FCS
#> 490         #cfb97a         logo      DII
#> 491         #000000         logo      DII
#> 492         #53585a         espn     DIII
#> 493         #f0f0f0         espn      FCS
#> 494         #000000         espn      DII
#> 495         #8d1d25         logo      DII
#> 496         #00205c         logo      DII
#> 497         #432014         logo      DII
#> 498         #ffcf06         espn     DIII
#> 499         #003679         logo     DIII
#> 500         #5b6a78         logo      DII
#> 501         #fdbd54         logo     DIII
#> 502         #d7a0a5         logo      DII
#> 503         #00386c         logo      FCS
#> 504         #bca233         logo      DII
#> 505         #000000         espn      DII
#> 506            <NA>         espn      FCS
#> 507         #000000         espn      DII
#> 508         #ffffff         espn     DIII
#> 509         #453c1c         logo      DII
#> 510         #221e1f         logo     DIII
#> 511         #96777a         logo      DII
#> 512         #4b708e         logo     DIII
#> 513         #b29547         espn     DIII
#> 514         #b9a3db         logo      DII
#> 515         #231f20         logo      DII
#> 516         #f3d00b         logo     DIII
#> 517         #ffffff         espn     DIII
#> 518         #29618a         logo      DII
#> 519            <NA>         logo     <NA>
#> 520         #070909         logo      DII
#> 521         #000000         espn     DIII
#> 522         #15223b         logo      DII
#> 523         #f6cd55         logo      DII
#> 524         #56353e         logo     DIII
#> 525         #8f7fbc         logo      DII
#> 526            <NA>         logo     DIII
#> 527         #ffffff         espn     DIII
#> 528         #a3aaae         espn      FBS
#> 529         #7b5b95         logo      FCS
#> 530         #000000         espn     DIII
#> 531         #00583d         logo     DIII
#> 532         #bdb096         logo      DII
#> 533         #ffd203         logo     <NA>
#> 534         #7386a2         logo     DIII
#> 535         #080808         espn      FCS
#> 536         #b47b7d         logo     DIII
#> 537         #e1732d         espn      FCS
#> 538         #f7941e         espn     DIII
#> 539         #a1a1a5         logo      DII
#> 540         #231f20         logo     DIII
#> 541         #ab9e76         espn     DIII
#> 542         #b0b1b2         logo     DIII
#> 543         #566f7c         logo      DII
#> 544         #a1d2f1         espn      FBS
#> 545         #00275d         logo     DIII
#> 546         #4d5051         logo     DIII
#> 547         #c8c8c8         espn     DIII
#> 548         #edd38b         logo     DIII
#> 549         #ebb700         espn     DIII
#> 550         #0066b7         logo     DIII
#> 551         #a8b1b7         espn     DIII
#> 552         #f57b21         espn     DIII
#> 553         #000000         espn     DIII
#> 554         #0d1d41         logo      DII
#> 555         #fecd01         espn     DIII
#> 556         #912429         logo     DIII
#> 557         #9d6374         logo      DII
#> 558         #ffc72c         espn      FBS
#> 559            <NA>         espn      FCS
#> 560         #c3c4c6         espn      FCS
#> 561         #e9a126         espn      FCS
#> 562         #46927e         logo     DIII
#> 563         #093254         logo      DII
#> 564         #4e1827         logo     DIII
#> 565         #ffcc1e         logo      DII
#> 566         #000000         espn      FBS
#> 567         #003058         logo      FCS
#> 568            <NA>         espn      FCS
#> 569         #2f6d51         logo     DIII
#> 570         #7b95a7         logo     DIII
#> 571         #0094d2         logo     DIII
#> 572         #d0d1d4         logo     DIII
#> 573         #000000         logo      DII
#> 574         #002b5c         logo     DIII
#> 575         #a59474         espn      FCS
#> 576         #a5a6a9         espn     DIII
#> 577         #c38d97         logo     <NA>
#> 578         #a27752         espn      FBS
#> 579            <NA>         logo     <NA>
#> 580         #6a5638         espn      FBS
#> 581         #ffffff         espn      FBS
#> 582         #ffffff         espn     DIII
#> 583         #3b3128         logo      DII
#> 584         #abb4bc         espn      FCS
#> 585         #372427         logo     DIII
#> 586         #ffffff         espn      FBS
#> 587         #000000         espn     DIII
#> 588         #0b1315         espn      FBS
#> 589         #000000         espn     DIII
#> 590            <NA>         logo      DII
#> 591         #c1c6c8         espn      FBS
#> 592         #d5b98b         espn     DIII
#> 593         #d3bc8d         espn      FBS
#> 594         #c1b585         espn      DII
#> 595         #3e334b         logo     DIII
#> 596            <NA>         logo     DIII
#> 597         #13294b         espn      FBS
#> 598         #e61b24         logo     DIII
#> 599         #c8c372         espn      FBS
#> 600         #df983a         logo     DIII
#> 601         #c0a656         espn      DII
#> 602         #8d5833         logo      DII
#> 603         #482325         logo     DIII
#> 604         #ffcb00         logo     DIII
#> 605         #d1ab42         logo     DIII
#> 606         #000000         espn      FBS
#> 607         #ba8e91         logo     DIII
#> 608         #ffffff         espn     DIII
#> 609         #aed1e8         logo      DII
#> 610         #e55204         logo     DIII
#> 611         #ecb434         logo     DIII
#> 612         #95502a         logo     DIII
#> 613         #ffcd00         espn     DIII
#> 614         #ffffff         espn      FCS
#> 615         #ffffff         espn     DIII
#> 616         #ffc629         espn     DIII
#> 617         #b1b3b3         espn     DIII
#> 618         #a2aaad         espn      FBS
#> 619         #000000         espn     DIII
#> 620         #c2a303         espn     DIII
#> 621         #01295c         logo     DIII
#> 622         #000000         logo     DIII
#> 623         #6e648e         logo     DIII
#> 624         #fee44e         logo      DII
#> 625         #642b8a         logo     DIII
#> 626         #000000         logo     DIII
#> 627         #286dc0         espn      FCS
#> 628         #ffffff         espn     DIII
#> 629         #9ba19e         logo      DII
#> 630         #242021         logo     DIII
#> 631         #003868         logo     DIII
#> 632            <NA>         logo      DII
#> 633         #001c58         espn      FCS
#> 634         #e51937         espn      FCS
#> 635         #000000         espn     DIII
#> 636         #ffd200         espn      FBS
#> 637            <NA>         logo     DIII
#> 638         #3d1950         logo      DII
#> 639         #fdb913         espn      FBS
#> 640         #00843d         espn      FCS
#> 641         #ffffff         espn     DIII
#> 642         #00529f         logo     <NA>
#> 643         #ceb888         espn      FBS
#> 644         #024c8d         logo     <NA>
#> 645         #3f1d20         logo     DIII
#> 646         #000000         espn      FBS
#> 647         #ad7c70         logo      DII
#> 648         #56854e         espn      FCS
#> 649         #df6979         logo      DII
#> 650         #fa4616         espn      FBS
#> 651         #cfc493         espn      FBS
#> 652         #c79e54         logo     DIII
#> 653         #ffffff         espn      FBS
#> 654         #bf0d3e         espn      FBS
#> 655            <NA>         logo      DII
#> 656         #2c2a29         espn      FBS
#> 657         #fbda87         logo      DII
#> 658            <NA>         logo      DII
#> 659         #000000         espn      FBS
#> 660         #001440         espn     DIII
#> 661         #091b3b         logo     DIII
#> 662         #bd7a76         logo     DIII
#> 663         #ffc72a         espn      FBS
#> 664         #a5bbda         espn     DIII
#> 665         #d64309         espn      FBS
#> 666         #c9bb93         logo     DIII
#> 667         #ffffff         espn     DIII
#> 668         #8c6e4a         espn      FCS
#> 669         #0c213e         logo     DIII
#> 670            <NA>         logo     DIII
#> 671         #fed00a         logo     DIII
#> 672         #ffffff         espn      FBS
#> 673         #c2c3c0         espn      FCS
#> 674         #ffffff         espn      FBS
#> 675         #311b20         logo     DIII
#> 676         #bbbbbb         logo     DIII
#> 677         #8b7a42         logo     DIII
#> 678         #ffffff         espn      FBS
#> 679         #b3b2b1         espn     DIII
#> 680         #c99700         espn      FBS
#> 681            <NA>         logo     DIII
#> 682         #8c1d40         espn      FBS
#> 683         #ffd203         logo      DII
#> 684         #000e00         espn      FCS
#> 685         #ffffff         espn      FBS
#> 686         #ffffff         espn      FBS
#> 687         #ffffff         espn      FBS
#> 688         #fdd023         espn      FBS
#> 689         #e2201b     cbbplotR     <NA>
#> 690            <NA>     cbbplotR     <NA>
#> 691         #9c755f     fallback     <NA>
#> 692         #b07aa1     fallback     <NA>
#> 693            <NA>     cbbplotR     <NA>
#> 694         #43c6e7     cbbplotR     <NA>
#> 695            <NA>     cbbplotR     <NA>
#> 696            <NA>     cbbplotR     <NA>
#> 697         #e15759     fallback     <NA>
#> 698         #4e79a7     fallback     <NA>
#> 699         #bab0ac     fallback     <NA>
#> 700         #e31c47     cbbplotR     <NA>
#> 701         #76b7b2     fallback     <NA>
#> 702         #76b7b2     fallback     <NA>
#> 703         #f28e2b     fallback     <NA>
#> 704         #59a14f     fallback     <NA>
#> 705         #bab0ac     fallback     <NA>
#> 706         #59a14f     fallback     <NA>
#> 707         #9c755f     fallback     <NA>
#> 708         #4e79a7     fallback     <NA>
#> 709         #b07aa1     fallback     <NA>
#> 710         #59a14f     fallback     <NA>
#> 711         #4e79a7     fallback     <NA>
#> 712            <NA>     cbbplotR     <NA>
#> 713         #bab0ac     fallback     <NA>
#> 714         #b07aa1     fallback     <NA>
#> 715         #b07aa1     fallback     <NA>
#> 716         #0c2140     cbbplotR     <NA>
#> 717         #9c755f     fallback     <NA>
#> 718         #feb81d     cbbplotR     <NA>
#> 719         #edc948     fallback     <NA>
#> 720         #4e79a7     fallback     <NA>
#> 721         #f28e2b     fallback     <NA>
#> 722         #4e79a7     fallback     <NA>
#> 723         #bab0ac     fallback     <NA>
#> 724         #edc948     fallback     <NA>
#> 725         #f28e2b     fallback     <NA>
#> 726         #afafaf     cbbplotR     <NA>
#> 727         #76b7b2     fallback     <NA>
#> 728         #76b7b2     fallback     <NA>
#> 729         #76b7b2     fallback     <NA>
#> 730         #9c755f     fallback     <NA>
#> 731            <NA>     cbbplotR     <NA>
#> 732         #59a14f     fallback     <NA>
#> 733         #59a14f     fallback     <NA>
#> 734         #edc948     fallback     <NA>
#> 735         #bab0ac     fallback     <NA>
#> 736         #e15759     fallback     <NA>
#> 737         #b07aa1     fallback     <NA>
#> 738         #edc948     fallback     <NA>
#> 739         #d0ae85     cbbplotR     <NA>
#> 740         #b07aa1     fallback     <NA>
#> 741         #f28e2b     fallback     <NA>
#> 742            <NA>     cbbplotR     <NA>
#> 743         #d9291c     cbbplotR     <NA>
#> 744         #9c755f     fallback     <NA>
#> 745         #edc948     fallback     <NA>
#> 746         #e15759     fallback     <NA>
#> 747         #ff9da7     fallback     <NA>
#> 748         #f28e2b     fallback     <NA>
#> 749         #ffd040     cbbplotR     <NA>
#> 750         #4e79a7     fallback     <NA>
#> 751            <NA>     cbbplotR     <NA>
#> 752            <NA>     cbbplotR     <NA>
#> 753            <NA>     cbbplotR     <NA>
#> 754         #f5a606     cbbplotR     <NA>
#> 755         #9c755f     fallback     <NA>
#> 756         #4e79a7     fallback     <NA>
#> 757            <NA>     cbbplotR     <NA>
#> 758         #4e79a7     fallback     <NA>

# cfbplotR's P5 team list
sdv_teams("cfb", division = "P5")$location
#>  [1] "Boston College"    "Arizona"           "Maryland"         
#>  [4] "Michigan State"    "Michigan"          "Minnesota"        
#>  [7] "Missouri"          "Ole Miss"          "Duke"             
#> [10] "NC State"          "North Carolina"    "Wake Forest"      
#> [13] "Nebraska"          "Rutgers"           "Syracuse"         
#> [16] "Ohio State"        "Oklahoma State"    "Auburn"           
#> [19] "Oklahoma"          "Oregon State"      "San Diego State"  
#> [22] "UCF"               "Penn State"        "Cincinnati"       
#> [25] "Pittsburgh"        "Clemson"           "Iowa"             
#> [28] "Kansas"            "Kansas State"      "Vanderbilt"       
#> [31] "Baylor"            "Miami"             "Stanford"         
#> [34] "Texas A&M"         "Houston"           "Oregon"           
#> [37] "California"        "Purdue"            "Texas"            
#> [40] "BYU"               "Utah"              "SMU"              
#> [43] "South Carolina"    "Virginia"          "Virginia Tech"    
#> [46] "UCLA"              "TCU"               "Tennessee"        
#> [49] "Washington"        "Texas Tech"        "Washington State" 
#> [52] "Wisconsin"         "West Virginia"     "Fresno State"     
#> [55] "USC"               "Texas State"       "Utah State"       
#> [58] "Alabama"           "Mississippi State" "Illinois"         
#> [61] "Colorado State"    "Colorado"          "Florida State"    
#> [64] "Florida"           "Georgia Tech"      "Georgia"          
#> [67] "Iowa State"        "Boise State"       "Northwestern"     
#> [70] "Arkansas"          "Indiana"           "Notre Dame"       
#> [73] "Arizona State"     "Kentucky"          "Louisville"       
#> [76] "LSU"              

# cfbplotR's logo_ref: a logo (and, where archived, wordmark) URL per team
# \donttest{
logo_ref <- transform(
  sdv_teams("cfb"),
  logo = sdv_logo_url(team_id, "cfb"),
  wordmark = suppressWarnings(sdv_logo_url(team_id, "cfb", mark_type = "wordmark"))
)
head(logo_ref[c("location", "color_primary", "color_secondary", "logo", "wordmark")])
#>         location color_primary color_secondary
#> 1         Eureka       #960a2c         #c09a05
#> 2 Centenary (LA)       #8a2432         #300e12
#> 3        Erskine       #701931         #010101
#> 4 Boston College       #8c2232         #dbcca6
#> 5     Holy Cross       #582c83         #ffffff
#> 6        Harvard       #990000         #dbdbdb
#>                                                                                                                                       logo
#> 1 https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d9/d9a709387644029feebe6e0b47b52c69e5b697c1c90e58af8b9d315f3e1bc6a9.png
#> 2 https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/7a/7af2c79cffb69088c135be2cd2b29c93d9078eb78bd02c82068cf5f1e84e856c.png
#> 3 https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/f8/f8e54fe126c7bbe1b79f179266109b286e73ade90d0ce1e0232dbf710b96b373.png
#> 4 https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/fa/fa59bb32e732327db77cef6c70e32db5f0faf0d1b35a02abc482d1bc187c6036.png
#> 5 https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/02/027c38dcc223cca09181ac4b0e56e1a84573a6f121d080b3bac8eea614776d9a.png
#> 6 https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/40/4018648beaa1f1f51c97abb92ccf3d658dc976de28a27d069a28f1127e99c1d3.png
#>                                                                                                                                   wordmark
#> 1                                                                                                                                     <NA>
#> 2                                                                                                                                     <NA>
#> 3                                                                                                                                     <NA>
#> 4 https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d6/d624f4be832a671b522930b66d68c420f19a2c133a97889f1668830dc17bd9ff.png
#> 5 https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/59/598355bceed9bebd4d60a0982eb4e1a3f5dfaa37c49d8dbe8b7cb2b88d31304b.png
#> 6 https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/63/63e4a22c4f7c0f7d094e1063fd4296975e7102f37921f94225ff480d6d2ce855.png
# }
```
