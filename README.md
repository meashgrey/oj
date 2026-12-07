# ♟️ Answers to Algorithm Problems

This repository contains my solutions to algorithmic problems from various
online judge (OJ) platforms, organized by problem source and difficulty.

## 🚀 Overview

+ 📌 **Languages:** TypeScript, Python, C++
+ 🧠 **Content:** Problem solutions with clear implementation for algorithm
  practice and reference
+ 📂 **Organization:** Grouped by OJ platform (e.g., Luogu) with filenames
  indicating problem IDs and topics
+ 📈 **Purpose:** Track personal progress, share reusable algorithmic problem
  solutions.

## 📂 Structure

```
📦
├── luogu/                  # Solutions from Luogu OJ
├── creative3605/           # Solutions from Creative 3605 OJ
├── encountered/            # Solutions from other contests
├── _writeup/               # Problem write-ups / explanations (if available)
├── flake.nix               # Development environment (Nix + direnv)
├── clice.toml              # C++ language server configuration
├── justfile                # just run / just fmt / just lint
├── .vscode/                # Recommended extensions and settings
├── .gitignore
├── LICENSE                 # MIT License
└── README.md
```

Inside each platform folder, files are named with problem IDs and include
comments for problem tags and approach (like DP, greedy, simulation) when
applicable.

## 🛠 Usage

Every solution is a single self-contained file: no build system, no
`package.json`, no test harness. Clone the repo and enter the development
environment:

``` bash
git clone https://github.com/AshGreyG/Answer-To-Algorithm-Problems.git
cd Answer-To-Algorithm-Problems

direnv allow        # or: nix develop
```

The shell then has what each language needs:

| Language   | Runtime   | Formatter / linter                 | Language server       |
| :--------- | :-------- | :--------------------------------- | :-------------------- |
| C++        | `clang++` | `clice` (clang-format, clang-tidy) | `clice`               |
| Python     | `python3` | `ruff` format + lint, `ty` types   | `ty` + `ruff`         |
| TypeScript | `bun`     | `biome`                            | `tsgo` (TypeScript 7) |

Run a file, regardless of its language:

``` bash
just run luogu/P2670-mines.cpp   # compiles with clang++ -std=c++23 -O2, then runs
just run luogu/P1048-collect-herbs.py
just run luogu/P1045-mersenne-prime.ts
```

Other recipes:

``` bash
just fmt      # format C++, Python, TypeScript and Nix in one pass (treefmt)
just lint     # ruff + ty + biome
just index    # pre-build clice's whole-project index
just debug <file.cpp>   # compile with ASan/UBSan for a wrong answer
```

Open the folder in VS Code and accept the recommended extensions; the committed
`.vscode/settings.json` wires clice, ruff, ty, biome, tsgo and nixd together,
so formatting and diagnostics work without further setup.

Explore solutions by platform and problem ID. Use these as references when
practicing algorithm problems and studying different techniques.

## 📚 Contributing

This is a personal collection, but feel free to:

+ Suggest improvements via issues
+ Propose additions (e.g., new platforms or write-ups)

## 📜 License

Licensed under the **MIT License** — see `LICENSE` for details.
