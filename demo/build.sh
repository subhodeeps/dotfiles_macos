#!/usr/bin/env bash
# Build ringdown.pdf. The auxiliary files go to build/; the SyncTeX file stays beside the PDF.
#
#   ./build.sh            build once
#   ./build.sh --bib      fetch references.bib from INSPIRE first
#   ./build.sh --watch    build again each time the source is saved (Ctrl+C stops it)
#   ./build.sh --clean    delete the files of earlier builds first
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
name=ringdown
bib=0; watch=0; clean=0
for arg in "$@"; do
  case "$arg" in
    --bib) bib=1 ;;
    --watch) watch=1 ;;
    --clean) clean=1 ;;
    *) echo "usage: ./build.sh [--bib] [--watch] [--clean]" >&2; exit 64 ;;
  esac
done
command -v latexmk >/dev/null || { echo "latexmk not found" >&2; exit 127; }

arxiv=(
  0812.1806    # Cardoso et al., geodesic stability and quasinormal modes
  0905.2975    # Berti et al., review of quasinormal modes
  gr-qc/0001032   # Maassen van den Brink, algebraically special frequency
  gr-qc/0309007   # Dreyer et al., black hole spectroscopy
  0711.3145    # Maggiore, interpretation of the spectrum
  hep-th/0301173  # Motl and Neitzke, asymptotic frequencies
  1906.11238   # Event Horizon Telescope, first M87 results
)
doi=(
  10.1098/rspa.1984.0021    # Chandrasekhar, algebraically special perturbations
  10.1103/PhysRevD.5.2419   # Price, late-time tails
  10.1103/PhysRevD.34.384   # Leaver, spectral decomposition
  10.1093/mnras/131.3.463   # Synge, escape of photons
  10.1103/PhysRev.108.1063  # Regge and Wheeler
  10.1098/rspa.1975.0112    # Chandrasekhar and Detweiler
  10.1086/152444            # Teukolsky, perturbations of a Kerr black hole
  10.1098/rspa.1985.0119    # Leaver, continued fraction
  10.1103/PhysRevD.47.5253  # Nollert, high overtones
  10.1086/184453            # Schutz and Will, WKB
  10.1103/PhysRevD.35.3621  # Iyer and Will, WKB of third order
)

fetch() {  # fetch arxiv|doi IDENTIFIER
  local entry
  entry="$(curl -fsS -m 20 "https://inspirehep.net/api/$1/$2?format=bibtex")" && [[ "$entry" == @* ]] ||
    { echo "INSPIRE has no entry for $1:$2; references.bib is unchanged" >&2; return 1; }
  printf '%s\n\n' "$entry" >>"$new"
  echo "INSPIRE  $1:$2  ->  $(sed -n '1s/^@[a-z]*{\(.*\),$/\1/p' <<<"$entry")"
}

# One form for all entries: the same fields in the same order, initials, titles in sentence case, APS abbreviations of the
# journals, and the first page only.
format_entries() {
  python3 - "$1" <<'EOF'
import re, sys
FIELDS = "author collaboration title journal volume pages year doi eprint archivePrefix primaryClass".split()
JOURNALS = {"Proc. Roy. Soc. Lond. A": "Proc. R. Soc. A", "Class. Quant. Grav.": "Classical Quantum Gravity",
            "Mon. Not. Roy. Astron. Soc.": "Mon. Not. R. Astron. Soc."}
NAMES = ["Schwarzschild", "Kerr", "Lyapunov", "M87", "WKB", "Event Horizon Telescope", "I"]
# INSPIRE differs here from the title of the paper
TITLES = {
    "Leaver:1985ax": "An analytic representation for the quasi-normal modes of Kerr black holes",
    "Teukolsky:1973ha": "Perturbations of a rotating black hole. I. Fundamental equations for gravitational, "
                        "electromagnetic, and neutrino-field perturbations",
}
def sentence_case(title):
    title = re.sub(r"[{}]", "", title).replace(" 1. ", " I. ").lower()
    title = re.sub(r"(^|[:.] )([a-z])", lambda m: m.group(1) + m.group(2).upper(), title)
    for name in NAMES:
        title = re.sub(rf"\b{name}\b", name, title, flags=re.I)
    return title
def initials(author):
    if ", " not in author:
        return author
    last, first = author.split(", ", 1)
    parts = [p for p in re.split(r"[\s.]+", first) if p]
    return last + ", " + " ".join("-".join(q[0] + "." for q in p.split("-")) for p in parts)
text = open(sys.argv[1]).read()
out = [text.splitlines()[0]]
for key, body in re.findall(r"@article\{([^,]+),\n(.*?)\n\}", text, re.S):
    entry = dict(re.findall(r'^\s*(\w+) = "(.*?)",?$', body, re.M))
    entry["author"] = " and ".join(initials(a) for a in entry["author"].split(" and "))
    entry["title"] = "{" + TITLES.get(key, sentence_case(entry["title"])) + "}"
    entry["journal"] = JOURNALS.get(entry["journal"], entry["journal"])
    entry["pages"] = entry["pages"].split("-")[0]
    lines = [f'    {name:<13} = "{entry[name]}"' for name in FIELDS if name in entry]
    out.append(f"@article{{{key},\n" + ",\n".join(lines) + "\n}")
open(sys.argv[1], "w").write("\n\n".join(out) + "\n")
EOF
}

if [ "$bib" = 1 ]; then
  new="$(mktemp)"; trap 'rm -f "$new"' EXIT
  echo "% Written by build.sh --bib. Change the lists there, not this file." >"$new"
  for id in "${arxiv[@]}"; do fetch arxiv "$id"; done
  for id in "${doi[@]}"; do fetch doi "$id"; done
  # Not on INSPIRE
  cat >>"$new" <<'EOF'
@article{Darwin:1959,
    author = "Darwin, C. G.",
    title = "The gravity field of a particle",
    doi = "10.1098/rspa.1959.0015",
    journal = "Proc. Roy. Soc. Lond. A",
    volume = "249",
    pages = "180--194",
    year = "1959"
}
EOF
  format_entries "$new"
  cat "$new" >references.bib
  echo "wrote references.bib with $(grep -c '^@' references.bib) entries"
fi

mkdir -p build
export BIBINPUTS="$PWD:${BIBINPUTS:-}"   # BibTeX runs in build/
export max_print_line=1000               # keep the lines of the log whole
options=(-pdf -synctex=1 -interaction=nonstopmode -file-line-error -auxdir=build -outdir=.)
[ "$clean" = 1 ] && latexmk -C "${options[@]}" "$name.tex" >/dev/null 2>&1
if [ "$watch" = 1 ]; then
  exec latexmk "${options[@]}" -silent -pvc -view=none "$name.tex"
fi

if ! latexmk "${options[@]}" -halt-on-error "$name.tex" >build/build.out 2>&1; then
  echo "build failed:" >&2
  grep -A3 -E '^(\./)?[^ ]+\.tex:[0-9]+:|^!' "build/$name.log" >&2 || tail -20 build/build.out >&2
  exit 1
fi
grep -E 'undefined|multiply defined|^Overfull' "build/$name.log" || true
sed -n '/^Output written/s| build/| |p' "build/$name.log"   # latexmk moves the PDF here
