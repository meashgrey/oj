{
  description = "Single-file competitive programming workspace for C++, Python and TypeScript";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system: f (nixpkgs.legacyPackages.${system}.extend self.overlays.default)
        );

      # The triple the clice and ty release artifacts are named by.
      releaseTriple =
        pkgs:
        "${pkgs.stdenv.hostPlatform.parsed.cpu.name}-${
          if pkgs.stdenv.hostPlatform.isDarwin then "apple" else "unknown-linux"
        }-${if pkgs.stdenv.hostPlatform.isDarwin then "darwin" else "gnu"}";

      # Both projects publish per-platform tarballs with a binary that only
      # needs its ELF interpreter and libc patched on Linux.
      mkPrebuilt =
        pkgs:
        {
          pname,
          version,
          url,
          hash,
          binary,
          sourceRoot,
          extraInstall ? "",
          strip ? true,
          meta ? { },
        }:
        pkgs.stdenv.mkDerivation {
          inherit pname version;

          # Some releases embed data the ELF section table does not describe;
          # stripping them makes the binary crash on startup.
          dontStrip = !strip;

          src = pkgs.fetchurl {
            url = url version (releaseTriple pkgs);
            inherit hash;
          };

          nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            pkgs.autoPatchelfHook
          ];
          buildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            pkgs.stdenv.cc.cc.lib
          ];

          sourceRoot = sourceRoot;
          dontConfigure = true;
          dontBuild = true;

          installPhase = ''
            runHook preInstall
            install -Dm755 ${binary} $out/bin/${pname}
            ${extraInstall}
            runHook postInstall
          '';

          meta = meta // {
            mainProgram = pname;
            platforms = pkgs.lib.platforms.unix;
            sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
          };
        };

      devPackages =
        pkgs:
        with pkgs;
        [
          # C++: clang and clice. clice is the language server, the formatter
          # (clang-format) and the linter (clang-tidy) — no clangd, no
          # cpptools.
          clang
          clice

          # Python: a single file runs on python3. ruff formats and lints, ty
          # type checks; both are Rust-fast and both are language servers.
          python3
          uv
          ruff
          ty

          # TypeScript: bun runs a .ts file with no package.json around, biome
          # formats and lints it, tsgo (shipped by the TypeScript 7 extension)
          # reports types.
          bun
          biome

          # Nix, the repository and the debugging of a wrong answer.
          just
          treefmt
          nixfmt
          nixd
          direnv
          nix-direnv
          lldb
          hyperfine
          ripgrep
          fd
          jq
        ]
        ++ lib.optionals stdenv.hostPlatform.isLinux [
          gdb
        ];
    in
    {
      overlays.default = final: prev: {
        # clice: the C++ language server this repository is built around.
        # nixpkgs does not carry it, so fetch the official (glibc 2.17+)
        # release together with the clang resources it ships.
        clice = mkPrebuilt final {
          pname = "clice";
          version = "1.0.0";
          url =
            version: triple:
            "https://github.com/clice-io/clice/releases/download/v${version}/clice-${version}.${triple}.tar.gz";
          hash =
            {
              x86_64-linux = "sha256-ndGBqsnIHK52slXpU9ohyeYD/FtAZEfrJsler2ftlpo=";
              aarch64-linux = "sha256-t+ts5lr7nNxSKdrfGxpWFIXc2ykqBtaIV81gl3FvCLo=";
              aarch64-darwin = "sha256-lBrNbsTHRkRKVABkUiCc0O+Y9aNO7lCJUgAWxApB+Cw=";
            }
            .${final.stdenv.hostPlatform.system};
          binary = "bin/clice";
          sourceRoot = "clice";
          extraInstall = ''
            cp -r lib $out/lib
          '';
          meta = {
            description = "A next-generation C/C++ language server and toolkit built on LLVM/Clang";
            homepage = "https://github.com/clice-io/clice";
            license = final.lib.licenses.asl20;
          };
        };

        # ty: Astral's type checker and language server for Python. The nixpkgs
        # copy lags behind; the release is a single static binary.
        ty = mkPrebuilt final {
          pname = "ty";
          version = "1.2.0";
          url =
            version: triple: "https://github.com/astral-sh/ty/releases/download/${version}/ty-${triple}.tar.gz";
          hash =
            {
              x86_64-linux = "sha256-Cod5H+1y1C6Sd5ByuJU4z+USzQFXxweMpdrZWU+8vhM=";
              aarch64-linux = "sha256-eEEP0geez2QTFxS5l4AMhpFiMml92DX50B8jbZJ4Hag=";
              aarch64-darwin = "sha256-aYcveLXU7Hw9/ggRCPA8Gus+U8pPKoxSJcK8ddHqv4c=";
            }
            .${final.stdenv.hostPlatform.system};
          binary = "ty";
          sourceRoot = "ty-${releaseTriple final}";
          strip = false;
          meta = {
            description = "An extremely fast Python type checker and language server";
            homepage = "https://github.com/astral-sh/ty";
            license = final.lib.licenses.mit;
          };
        };
      };

      packages = forAllSystems (pkgs: {
        inherit (pkgs) clice ty;

        default = pkgs.symlinkJoin {
          name = "oj-toolchain";
          paths = [
            pkgs.clice
            pkgs.ty
          ];
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          name = "oj";
          packages = devPackages pkgs;

          shellHook = ''
            echo "oj shell"
            echo "  clang  $(clang++ --version | head -n1 | cut -d' ' -f3)"
            echo "  clice  $(clice --version | cut -d' ' -f3)"
            echo "  python $(python3 --version | cut -d' ' -f2)"
            echo "  bun    $(bun --version)"
            echo
            echo "  just run <file>  build (if needed) and run one .cpp, .py or .ts file"
            echo "  just fmt         format every language with treefmt"
            echo "  just lint        ruff + ty on Python, biome on TypeScript"
            echo "  just index       build clice's index for the whole repository"
          '';
        };
      });

      # `nix fmt` formats the whole tree, C++ and TypeScript included: treefmt
      # dispatches to each language's formatter.
      formatter = forAllSystems (
        pkgs:
        pkgs.writeShellApplication {
          name = "treefmt";
          runtimeInputs = [
            pkgs.treefmt
            pkgs.nixfmt
            pkgs.ruff
            pkgs.biome
            pkgs.clice
          ];
          text = ''exec ${pkgs.lib.getExe pkgs.treefmt} "$@"'';
        }
      );
    };
}
