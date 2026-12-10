# Report tasks. Add a recipe as soon as a task repeats (copying files to a lab
# machine, running a script, regenerating captures).

# Compile the report
build:
    typst compile report.typ

# Recompile on every change
watch:
    typst watch report.typ

# Print the last line above the footer of every page, to spot a stranded heading or caption
pages: build
    #!/usr/bin/env bash
    set -euo pipefail
    n=$(pdfinfo report.pdf | awk '/^Pages:/ {print $2}')
    for p in $(seq 1 "$n"); do
        last=$(pdftotext -f "$p" -l "$p" -layout report.pdf - | grep -v '^\s*$' | head -n -1 | tail -n 1 | tr -s ' ' || true)
        echo "$p: $last"
    done
