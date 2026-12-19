#!/usr/bin/env bash
# Build treesitter parsers (.so) for the languages in queries/.
#
# Core Neovim bundles parsers+queries for: c, diff, lua, markdown(+inline),
# query, vim, vimdoc. Everything below is built from pinned upstream
# revisions (the same pins nvim-treesitter used) into:
#
#   ${XDG_DATA_HOME:-~/.local/share}/nvim/site/parser/<lang>.so
#
# Requires: git, a C compiler, and the tree-sitter CLI (brew install tree-sitter-cli).
# Queries are vendored under ../queries in this repo; this script only
# builds the compiled parsers. Re-run after a Neovim major upgrade to check
# parser ABI compatibility (language_version).
set -euo pipefail

DEST="${PARSER_DEST:-${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/parser}"
mkdir -p "$DEST"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# build <lang> <repo-url> <revision> [subdir] [branch]
build() {
  local lang="$1" url="$2" rev="$3" subdir="${4:-}" branch="${5:-}"
  local dir="$WORK/$lang"
  echo "==> $lang ($url @ ${rev:0:12})"
  # full clone: a shallow clone may not contain the pinned revision
  if [ -n "$branch" ]; then
    git clone --quiet --branch "$branch" "$url" "$dir"
  else
    git clone --quiet "$url" "$dir"
  fi
  git -C "$dir" checkout --quiet "$rev"
  local src="$dir"
  [ -n "$subdir" ] && src="$dir/$subdir"
  tree-sitter build --output "$DEST/$lang.so" "$src"
  echo "    -> $DEST/$lang.so"
}

build go         https://github.com/tree-sitter/tree-sitter-go           2346a3ab1bb3857b48b29d779a1ef9799a248cd7
build gomod      https://github.com/camdencheek/tree-sitter-go-mod       2e886870578eeba1927a2dc4bd2e2b3f598c5f9a
build gosum      https://github.com/tree-sitter-grammars/tree-sitter-go-sum 27816eb6b7315746ae9fcf711e4e1396dc1cf237
build gowork     https://github.com/omertuc/tree-sitter-go-work          949a8a470559543857a62102c84700d291fc984c
build javascript https://github.com/tree-sitter/tree-sitter-javascript   58404d8cf191d69f2674a8fd507bd5776f46cb11
build typescript https://github.com/tree-sitter/tree-sitter-typescript   75b3874edb2dc714fb1fd77a32013d0f8699989f typescript
build tsx        https://github.com/tree-sitter/tree-sitter-typescript   75b3874edb2dc714fb1fd77a32013d0f8699989f tsx
build sql        https://github.com/derekstride/tree-sitter-sql          39fdb006403747241244326e8af3b3e96b85381c "" gh-pages
build json       https://github.com/tree-sitter/tree-sitter-json         254c42a6476413b776221e03982ac8ae159eeb72
build html       https://github.com/tree-sitter/tree-sitter-html         73a3947324f6efddf9e17c0ea58d454843590cc0
build bash       https://github.com/tree-sitter/tree-sitter-bash         a06c2e4415e9bc0346c6b86d401879ffb44058f7
build toml       https://github.com/tree-sitter-grammars/tree-sitter-toml 64b56832c2cffe41758f28e05c756a3a98d16f41
build yaml       https://github.com/tree-sitter-grammars/tree-sitter-yaml a1c4812a73ec5e089de8e441fdea3a921e8d5079
build css        https://github.com/tree-sitter/tree-sitter-css           dda5cfc5722c429eaba1c910ca32c2c0c5bb1a3f
build java       https://github.com/tree-sitter/tree-sitter-java          e10607b45ff745f5f876bfa3e94fbcc6b44bdc11
build astro      https://github.com/virchau13/tree-sitter-astro           213f6e6973d9b456c6e50e86f19f66877e7ef0ee

echo
echo "Done. Parsers in $DEST:"
ls "$DEST"
