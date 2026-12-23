#!/usr/bin/env bash
# Build photon_sphere.pdf. The auxiliary files go to build/; the SyncTeX file stays beside the PDF.
#
#   ./build.sh            build once
#   ./build.sh --bib      fetch references.bib from INSPIRE first
#   ./build.sh --watch    build again each time the source is saved (Ctrl+C stops it)
#   ./build.sh --clean    delete the files of earlier builds first
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
name=photon_sphere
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
  1906.11238   # Event Horizon Telescope, first M87 results
)
doi=(
  10.1093/mnras/131.3.463   # Synge, escape of photons
)

fetch() {  # fetch arxiv|doi IDENTIFIER
  local entry
  entry="$(curl -fsS -m 20 "https://inspirehep.net/api/$1/$2?format=bibtex")" && [[ "$entry" == @* ]] ||
    { echo "INSPIRE has no entry for $1:$2; references.bib is unchanged" >&2; return 1; }
  printf '%s\n\n' "$entry" >>"$new"
  echo "INSPIRE  $1:$2  ->  $(sed -n '1s/^@[a-z]*{\(.*\),$/\1/p' <<<"$entry")"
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
