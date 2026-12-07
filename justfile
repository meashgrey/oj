# One file is one program: no build system, no package.json, nothing to set up.

set shell := ["bash", "-euo", "pipefail", "-c"]

# Default: list the recipes.
default:
    @just --list

# Build and run one source file, whatever its language.
#   just run luogu/P2670-mines.cpp
#   just run luogu/P1048-collect-herbs.py
#   just run luogu/P1045-mersenne-prime.ts
run file:
    #!/usr/bin/env bash
    set -euo pipefail
    case "{{ file }}" in
        *.cpp | *.cc | *.cxx)
            out="$(mktemp -d)/$(basename "{{ file }}" .cpp)"
            clang++ -std=c++23 -O2 -Wall -Wextra -o "$out" "{{ file }}"
            exec "$out"
            ;;
        *.py)
            exec python3 "{{ file }}"
            ;;
        *.ts | *.mts)
            exec bun run "{{ file }}"
            ;;
        *)
            echo "unknown language: {{ file }}" >&2
            echo "expected a .cpp, .cc, .cxx, .py, .ts or .mts file" >&2
            exit 2
            ;;
    esac

# Format C++, Python, TypeScript and Nix in one pass.
fmt:
    treefmt

# Lint and type check; none of them needs a project file.
lint:
    ruff check .
    ty check --exit-zero-on-warning .
    biome lint --no-errors-on-unmatched

# Compile a single C++ file with sanitizers, for chasing a wrong answer.
debug file:
    #!/usr/bin/env bash
    set -euo pipefail
    clang++ -std=c++23 -O0 -g3 -fsanitize=address,undefined -Wall -Wextra -o /tmp/oj-debug "{{ file }}"
    exec /tmp/oj-debug

# Build clice's index ahead of time so the editor answers instantly.
index:
    clice index --workspace .
