"""sdvplot's team index in the CDN's format, plus sdvplotR's test fixtures and the resolve() golden file.

Run from the sdvplotR root:  uv run --project ../sdvplot --frozen python data-raw/export_index.py
Writes data-raw/index/ (the full index, read by build_index_snapshot.R; also what sdv-assets stage 25 publishes),
data-raw/sdvplot_commit.txt (the sdvplot commit it read; it refuses an sdvplot with uncommitted changes),
tests/testthat/fixtures/index/ + fixtures/marks.csv (a two-league subset), data-raw/index/fold.txt, and
tests/testthat/fixtures/resolve_golden.csv (Python's answers, which test-resolve.R holds R to).
"""

import csv
import gzip
import random
import subprocess
import sys
import unicodedata
import urllib.request
import warnings
from pathlib import Path

import polars as pl
import sdvplot
from sdvplot import _index, _normalize, _resolve

MANIFEST = (
    "https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/manifest/marks.csv"
)
FIXTURE_LEAGUES = ("nfl", "nhl")


def write_index(
    teams: pl.DataFrame, aliases: pl.DataFrame, out: Path, ver: str
) -> None:
    d = out / ver
    d.mkdir(parents=True, exist_ok=True)
    for name, df in (("teams", teams), ("aliases", aliases)):
        with gzip.GzipFile(
            d / f"{name}.csv.gz", "wb", mtime=0
        ) as f:  # mtime=0: byte-identical reruns
            df.write_csv(f, null_value="")
    (out / "latest.txt").write_text(ver + "\n", encoding="utf-8")


FOLD_RANGES = (
    range(0xA1, 0x250),  # Latin-1 Supplement and Latin Extended-A/B
    range(0x1D00, 0x1DC0),  # Phonetic Extensions (+ Supplement): modifier letters such as U+1D2D, NFKD "æ"
    range(0x1E00, 0x1F00),  # Latin Extended Additional
    range(0x2100, 0x2150),  # Letterlike Symbols: the Angstrom and Kelvin signs, "TM"
    range(0x3040, 0x3100),  # Hiragana and Katakana: NFKD splits the voiced kana (B.League and WJBL names)
    range(0xA720, 0xA800),  # Latin Extended-D: modifier letters such as U+A7F9, NFKD "œ"
    range(0xFB00, 0xFB07),  # Latin ligatures
    range(0xFE30, 0xFE70),  # CJK compatibility and small forms: NFKD en/em dashes, which fold to "-"
    range(0xFF01, 0xFF5F),  # full-width ASCII
    range(0xFF61, 0xFF9E),  # half-width katakana: NFKD to the full-width forms (combining.txt drops U+FF9E-FF9F)
)


def fold_table() -> tuple[str, str, list[tuple[str, str]]]:
    """Every character in FOLD_RANGES that sdvplot's norm_value changes (NFKD, combining marks dropped, casefolded),
    as it changes it mid-word: one-to-one folds for R's chartr(), and the rest ("ß" -> "ss", ligatures) as pairs."""
    src, dst, multi = [], [], []
    for cp in (cp for r in FOLD_RANGES for cp in r):
        c = chr(cp)
        if unicodedata.combining(c) or c.isspace():
            continue  # R drops combining marks and folds Unicode spaces itself
        n = _normalize.norm_value(f"a{c}a")[
            1:-1
        ]  # mid-word, so strip() cannot eat a fold to a space
        if n == c:
            continue
        if len(n) == 1 and n != "-":  # chartr() reads "-" in a spec as a range: fold those with gsub()
            src.append(c)
            dst.append(n)
        else:
            multi.append((c, n))
    return "".join(src), "".join(dst), multi


def combining_pattern() -> str:
    """Every character sdvplot's norm_value drops outright: those with a nonzero combining class, plus the few whose
    NFKD is only such marks (U+0F73, U+FF9E, ...). One PCRE bracket expression of code point ranges for R's
    gsub(perl = TRUE); this Python's Unicode version decides it."""
    ranges: list[list[int]] = []
    for cp in range(sys.maxunicode + 1):
        if not 0xD800 <= cp <= 0xDFFF and _normalize.norm_value(f"a{chr(cp)}a") == "aa":
            # mid-word, so strip() cannot eat it; ASCII never drops
            if ranges and ranges[-1][1] == cp - 1:
                ranges[-1][1] = cp
            else:
                ranges.append([cp, cp])
    # literal characters, not \x{} escapes: a UTF-8 pattern is what makes R run PCRE in UTF mode for every input
    return (
        "["
        + "".join(chr(a) if a == b else f"{chr(a)}-{chr(b)}" for a, b in ranges)
        + "]"
    )


def sdvplot_commit() -> str:
    """The commit of the sdvplot checkout being read; exits if its package source has uncommitted changes."""
    repo = Path(sdvplot.__file__).resolve().parents[2]

    def run(*args: str) -> str:
        return subprocess.run(
            ["git", "-C", str(repo), *args], check=True, capture_output=True, text=True
        ).stdout.strip()

    if run("status", "--porcelain", "--", "src"):
        sys.exit(
            f"{repo} has uncommitted changes under src/: commit them so the snapshot names a commit"
        )
    return run("rev-parse", "HEAD")


def norm_rows(
    aliases: pl.DataFrame, multi: list[tuple[str, str]], src: str, ver: str
) -> list[dict]:
    """norm_value's answers for every non-ASCII alias value and every fold-table character, for test-resolve.R."""
    values = sorted(
        v
        for v in aliases.get_column("value").unique().to_list()
        if v and not v.isascii()
    )
    chars = list(src) + [c for c, _ in multi]
    values += [
        "K" + "".join(chars[i : i + 20]) + "ge" for i in range(0, len(chars), 20)
    ]
    # decomposed input whose marks fall outside U+0300-036F, and U+FF9E (class 0, NFKD a mark): combining.txt
    values += ["Montre\u0301\u1dc4al", "Ko\u20d7ge\ufe20", "Malmo\u0483\U0001d167", "Ko\uff9ege"]
    return [
        dict(
            kind="norm",
            league="",
            value=v,
            value_type="character",
            season="",
            id_system="",
            expected=_normalize.norm_value(v) or "",
            reason="",
            index_version=ver,
        )
        for v in values
    ]


def golden(aliases: pl.DataFrame, ver: str) -> list[dict]:
    rng = random.Random(20261011)
    a = aliases.filter(~pl.col("id_system").is_in(_resolve._MARKS_ONLY))
    rows: list[dict] = []

    def case(league, value, season, id_system, value_type="character"):
        with warnings.catch_warnings():
            warnings.simplefilter("ignore")
            try:
                v = int(value) if value_type == "integer" else value
                got = sdvplot.resolve(v, league, season=season, id_system=id_system)
            except (
                ValueError
            ):  # a season outside the league's bounds: not a resolve() answer
                return
        # Python's own classification, called the way _resolve._resolve() does: ok, none (the value normalizes
        # to nothing, so it is neither resolved nor reported), else the unresolved reason's prefix
        ids, unresolved = _resolve._resolve_ids(
            [v], league, _resolve._seasons(season, 1, league), id_system
        )
        if ids[0] is not None:
            reason = "ok"
        elif not unresolved:
            reason = "none"
        else:
            reason = next(iter(unresolved.values())).split(":")[0]
        rows.append(
            dict(
                kind="resolve",
                league=league,
                value=str(value),
                value_type=value_type,
                season="" if season is None else season,
                id_system=id_system,
                expected=got or "",
                reason=reason,
                index_version=ver,
            )
        )

    for (system,), g in sorted(a.group_by("id_system"), key=lambda t: t[0]):
        picks = g.sample(n=min(10, g.height), seed=rng.randrange(10**6))
        for r in picks.iter_rows(named=True):
            explicit = (
                system
                if (system in _resolve.EXPLICIT_ONLY or rng.random() < 0.33)
                else "auto"
            )  # an EXPLICIT_ONLY id under "auto" is read as another system's
            case(r["league"], r["value"], None, explicit)
    dated = a.filter(
        pl.col("valid_from").is_not_null() | pl.col("valid_to").is_not_null()
    )
    for r in dated.sample(n=40, seed=7).iter_rows(named=True):
        case(
            r["league"],
            r["value"],
            r["valid_from"] if r["valid_from"] is not None else r["valid_to"],
            "auto",
        )
    amb = (
        # maintain_order: group_by's row order is otherwise arbitrary, so sample(seed=) picked different rows per run
        a.group_by("league", "id_system", "value", maintain_order=True)
        .agg(pl.col("team_id").n_unique().alias("n"))
        .filter(pl.col("n") > 1)
    )
    for r in amb.sample(n=min(15, amb.height), seed=11).iter_rows(named=True):
        case(r["league"], r["value"], None, "auto")
    for r in (
        a.filter(pl.col("id_system") == "team_id")
        .sample(n=10, seed=13)
        .iter_rows(named=True)
    ):
        case(
            r["league"], r["value"], None, "auto", value_type="integer"
        )  # an id passed as a number
    for league, value in (
        ("nfl", "zzz not a team"),
        ("cfb", ""),
        ("soccer", "Atlético Madrid"),
        ("soccer", "VästerÅs SK"),  # the Angstrom sign, folded as Västerås SK
        ("mlb", "Montréal Expos"),
        ("mbb", "513"),  # Notre Dame's NCAA id: "auto" does not guess (ESPN 513 is Dakota Wesleyan, not in the index)
        ("wbb", "513"),
    ):
        case(league, value, None, "auto")
    names = (
        sdvplot.teams().filter(pl.col("name").str.len_chars() > 8).sample(n=15, seed=17)
    )
    for r in names.iter_rows(named=True):
        typo = r["name"][:4] + r["name"][5:]  # drop one character
        top = sdvplot.suggest(typo, r["league"], n=1)
        rows.append(
            dict(
                kind="suggest",
                league=r["league"],
                value=typo,
                value_type="character",
                season="",
                id_system="",
                expected=top[0][0] if top else "",
                reason="",
                index_version=ver,
            )
        )
    # the mark functions' path (resolve_marks): a conference or league row's own key and its "conference" aliases,
    # which resolve() never reads; "MAC" stays cfb's Macalester, a team's code winning over a conference's
    conf = aliases.filter(pl.col("id_system") == "conference")
    marks = [
        (r["league"], r["value"])
        for r in conf.sample(n=min(30, conf.height), seed=19).iter_rows(named=True)
    ]
    marks += [
        ("cfb", "SEC"),
        ("cfb", "MAC"),
        ("nfl", "AFC"),
        ("nfl", "KC"),
        ("cfb", "zzz not a conference"),
    ]
    for league, value in marks:
        with warnings.catch_warnings():
            warnings.simplefilter("ignore")
            got = _resolve.resolve_marks(value, league)
        rows.append(
            dict(
                kind="mark",
                league=league,
                value=value,
                value_type="character",
                season="",
                id_system="auto",
                expected=got or "",
                reason="",
                index_version=ver,
            )
        )
    return rows


def main() -> None:
    root = Path.cwd()
    if not (root / "DESCRIPTION").exists():
        sys.exit("run from the sdvplotR root")
    commit = sdvplot_commit()
    ver = _index.index_version()
    teams = pl.read_parquet(_index.data_dir() / "teams.parquet")
    aliases = _index.alias_table()
    write_index(teams, aliases, root / "data-raw" / "index", ver)
    # tracked (data-raw/index/ is not): which sdvplot the snapshot in R/sysdata.rda came from
    (root / "data-raw" / "sdvplot_commit.txt").write_text(
        f"sdvplot commit the team index {ver} (R/sysdata.rda, the test fixtures and the golden file) was "
        f"exported from (data-raw/export_index.py):\n{commit}\n",
        encoding="utf-8",
    )
    # line 1 -> line 2 character by character (chartr), then one "from<TAB>to" line per multi-character fold
    src, dst, multi = fold_table()
    (root / "data-raw" / "index" / "fold.txt").write_text(
        "\n".join([src, dst, *(f"{c}\t{n}" for c, n in multi)]) + "\n",
        encoding="utf-8",
    )
    (root / "data-raw" / "index" / "combining.txt").write_text(
        combining_pattern() + "\n", encoding="utf-8"
    )

    fx = root / "tests" / "testthat" / "fixtures"
    keep = pl.col("league").is_in(FIXTURE_LEAGUES)
    write_index(teams.filter(keep), aliases.filter(keep), fx / "index", ver)
    with urllib.request.urlopen(MANIFEST) as r:  # noqa: S310 (a fixed https URL)
        marks = pl.read_csv(r.read(), infer_schema=False)
    marks.write_csv(root / "data-raw" / "index" / "marks.csv")
    marks.filter(
        pl.col("league").is_in(FIXTURE_LEAGUES) & (pl.col("level") == "team")
    ).write_csv(fx / "marks.csv")

    rows = golden(aliases, ver) + norm_rows(aliases, multi, src, ver)
    with open(fx / "resolve_golden.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    print(
        f"index {ver}: {teams.height} teams, {aliases.height} aliases, {marks.height} marks, {len(rows)} golden rows"
    )


if __name__ == "__main__":
    main()
