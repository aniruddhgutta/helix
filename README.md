<div align="center">

<h1>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo_dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="logo_light.svg">
  <img alt="Helix" height="128" src="logo_light.svg">
</picture>
</h1>

[![Build status](https://github.com/helix-editor/helix/actions/workflows/build.yml/badge.svg)](https://github.com/helix-editor/helix/actions)
[![GitHub Release](https://img.shields.io/github/v/release/helix-editor/helix)](https://github.com/helix-editor/helix/releases/latest)
[![Documentation](https://shields.io/badge/-documentation-452859)](https://docs.helix-editor.com/)
[![GitHub contributors](https://img.shields.io/github/contributors/helix-editor/helix)](https://github.com/helix-editor/helix/graphs/contributors)
[![Matrix Space](https://img.shields.io/matrix/helix-community:matrix.org)](https://matrix.to/#/#helix-community:matrix.org)

</div>

![Screenshot](./screenshot.png)

A [Kakoune](https://github.com/mawww/kakoune) / [Neovim](https://github.com/neovim/neovim) inspired editor, written in Rust.

The editing model is very heavily based on Kakoune; during development I found
myself agreeing with most of Kakoune's design decisions.

For more information, see the [website](https://helix-editor.com) or
[documentation](https://docs.helix-editor.com/).

All shortcuts/keymaps can be found [in the documentation on the website](https://docs.helix-editor.com/keymap.html).

[Troubleshooting](https://github.com/helix-editor/helix/wiki/Troubleshooting)

# About this fork

A personal fork of [helix-editor/helix](https://github.com/helix-editor/helix)
(branch `custom`) with four features on top of upstream master. Nothing else is
changed.

| Feature | What it does | Origin |
|--|--|--|
| Explorer | File tree sidebar: pinned left/right or floating, filter box, create/rename/delete/copy/cut/paste, mouse support. `space x` toggles it, `space X` floats it. | ported from [gj1118/helix](https://github.com/gj1118/helix) |
| Move lines | `C-k` / `C-j` move the selected lines up / down | [#14121](https://github.com/helix-editor/helix/pull/14121) |
| Welcome screen | Shown when helix starts without a file (`welcome-screen = false` disables it) | [#13197](https://github.com/helix-editor/helix/pull/13197) |
| Persistent undo | Undo history survives closing the file (`undofile = true`) | [#9154](https://github.com/helix-editor/helix/pull/9154), via [antonme/helix](https://github.com/antonme/helix) |

The explorer is the only part that needed porting. The original fork depends on
its own command-line popup, gradient borders, split-divider dragging and
notifications, so those were left out. Its configurable icon system is replaced
by a small built-in table of Nerd Font icons (`icons = false` turns them off).

## Config

```toml
[editor]
undofile = true        # default: false

[editor.explorer]
side = "left"          # left | right | floating
width = 30
auto-reveal = false
show-hidden = false
icons = true           # Nerd Font glyphs
```

All explorer options, keys and commands are documented in
[`book/src/editor.md`](book/src/editor.md) under `[editor.explorer]`.

## Nix

The flake depends on nixpkgs only and is laid out like the nixpkgs package
(`helix`, `helix-unwrapped`, `helix-runtime`, `helix-grammars`). The version is
the build date.

```nix
inputs.helix = {
  url = "github:aniruddhgutta/helix/custom";
  inputs.nixpkgs.follows = "nixpkgs";
};

# then either the overlay (replaces pkgs.helix) ...
nixpkgs.overlays = [ inputs.helix.overlays.default ];
environment.systemPackages = [ pkgs.helix ];

# ... or the package directly
environment.systemPackages = [ inputs.helix.packages.${pkgs.stdenv.hostPlatform.system}.default ];
```

Grammars are about 250 MiB when all of them are built. To ship only some:

```nix
pkgs.helix.override {
  includeGrammarIf = g: builtins.elem g.name [ "bash" "c" "nix" "python" "rust" "markdown" "markdown_inline" ];
}
```

`hx` is wrapped with `HELIX_RUNTIME`, as in nixpkgs, so it overrides a `runtime`
directory in your config dir.

## Staying in sync with upstream

```sh
git remote add upstream https://github.com/helix-editor/helix
git fetch upstream
git rebase upstream/master
```

Expect conflicts in `helix-term/src/commands/typed.rs`,
`helix-term/src/ui/editor.rs`, `helix-term/src/keymap/default.rs` and
`helix-core/src/history.rs`, as these are the files the features share with
upstream. After a rebase, regenerate the command docs with `cargo xtask docgen`.

Grammars are built the way nixpkgs builds them: `grammars.json` pins every grammar
source by hash and `grammars.nix` overlays nixpkgs' `tree-sitter-grammars` with it,
so evaluating the flake never fetches anything. `generate_grammars.py` is nixpkgs'
own script. After changing `languages.toml` (a rebase, a grammar bump), refresh it:

```sh
nix shell nixpkgs#python3 nixpkgs#nurl -c python3 generate_grammars.py languages.toml -o grammars.json
```

# Features

- Vim-like modal editing
- Multiple selections
- Built-in language server support
- Smart, incremental syntax highlighting and code editing via tree-sitter

Although it's primarily a terminal-based editor, I am interested in exploring
a custom renderer (similar to Emacs) using wgpu.

Note: Only certain languages have indentation definitions at the moment. Check
`runtime/queries/<lang>/` for `indents.scm`.

# Installation

[Installation documentation](https://docs.helix-editor.com/install.html).

[![Packaging status](https://repology.org/badge/vertical-allrepos/helix-editor.svg?exclude_unsupported=1)](https://repology.org/project/helix-editor/versions)

# Contributing

Contributing guidelines can be found [here](./docs/CONTRIBUTING.md).

# Getting help

Your question might already be answered on the [FAQ](https://github.com/helix-editor/helix/wiki/FAQ).

Discuss the project on the community [Matrix Space](https://matrix.to/#/#helix-community:matrix.org) (make sure to join `#helix-editor:matrix.org` if you're on a client that doesn't support Matrix Spaces yet).

# Credits

Thanks to [@jakenvac](https://github.com/jakenvac) for designing the logo!
