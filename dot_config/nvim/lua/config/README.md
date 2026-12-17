[← nvim](../../README.md)

# lua/config

Everything that is not a plugin spec: editor options, filetype detection,
keymaps, the plugin switchboard, the per-language tool registry and the
list of enabled languages.

## options.lua

Editor settings: line numbers (relative + absolute), cursorline, rounded
window borders, smart case search, 2-space indentation with per-filetype
overrides (4 spaces for `c`, `cpp`, `python`, `rust`, `toml`; tabs for
`go`, `make`) and diagnostics (custom signs, virtual text, rounded float).
After `]d`/`[d` the diagnostic float opens automatically.

## filetypes.lua

Filetypes neovim does not detect on its own:

| Files | Filetype |
|---|---|
| `compose*.yml`, `docker-compose*.yml` | `yaml.docker-compose` |
| `playbooks/*.yml`, `roles/*/tasks/*.yml`, `roles/*/handlers/*.yml` | `yaml.ansible` |
| `templates/*.yaml`, `templates/*.tpl` inside a chart | `helm` |
| `values*.yaml` inside a chart | `yaml.helm-values` |
| `*.j2`, `*.jinja2` | `jinja` |
| `*.container`, `*.volume`, `*.network`, `*.kube`, `*.image` (podman quadlets) | `systemd` |

`Containerfile` is already detected as `dockerfile`. Anything else can be
set with a modeline, e.g. `# vim: ft=yaml.ansible`.

## keymaps.lua

All custom keybindings live here. Keymaps for a plugin are only set when
that plugin is enabled in [plugins.lua](#pluginslua). Press `<leader>`
and wait to see them in which-key.

### Find (telescope)

| Keys | Action |
|---|---|
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep (needs ripgrep) |
| `<leader>fw` | Grep word under cursor |
| `<leader>fb` | Buffers |
| `<leader>fo` | Recent files |
| `<leader>fr` | Resume last picker |
| `<leader>fd` | Diagnostics |
| `<leader>fs` | Git status |
| `<leader>fc` | Commits of the current buffer |
| `<leader>fh` | Help tags |
| `<leader>fk` | Keymaps |
| `<leader>fm` | Man pages (sections 2/3/7 for C/C++) |

### LSP and code

| Keys | Action |
|---|---|
| `gd` | Go to definition |
| `grr` | References |
| `gri` | Implementations |
| `grt`, `gy` | Type definition |
| `grn` | Rename (neovim default) |
| `gra` | Code action (neovim default) |
| `<leader>ca` | Code action |
| `<leader>cf` | Format buffer/selection |
| `<leader>cl` | Lint buffer |
| `<leader>e` | Diagnostic float |

With telescope disabled `grr`/`gri`/`grt` fall back to the neovim
defaults.

### Git (gitsigns, diffview)

| Keys | Action |
|---|---|
| `]h` / `[h` | Next/previous hunk |
| `<leader>gs` | Stage/unstage hunk (or selection in visual mode) |
| `<leader>gr` | Reset hunk (or selection) |
| `<leader>gS` / `<leader>gR` | Stage/reset buffer |
| `<leader>gp` | Preview hunk inline |
| `<leader>gb` | Blame line |
| `<leader>gB` | Blame buffer |
| `<leader>gd` | Diff against index |
| `<leader>gq` | All hunks of the repo to quickfix |
| `ih` | Hunk text object (`dih`, `vih`, ...) |
| `<leader>gv` | Toggle diffview (all changes, merge conflicts) |
| `<leader>gh` | File history (selection history in visual mode) |
| `<leader>gH` | Branch history |

### Toggles

| Keys | Action |
|---|---|
| `<leader>uf` / `<leader>uF` | Format on save (global / buffer) |
| `<leader>ul` | Lint on save |
| `<leader>ud` | Inline diagnostics |
| `<leader>uh` | Inlay hints |
| `<leader>ub` | Git line blame |

### Other

| Keys | Action |
|---|---|
| `<ESC>` | Clear search highlight |
| `<leader>n` | Toggle neo-tree |
| `<C-h/j/k/l>` | Move across nvim splits and tmux panes |

Plugin-internal keymaps (blink.cmp menu, neo-tree, diffview panels) are
documented in the plugins' own repos, linked from
[lua/plugins/README.md](../plugins/README.md).

## Commands

| Command | Action |
|---|---|
| `:FormatToggle[!]` | Toggle format on save, `!` for the current buffer only |
| `:FormatEnable[!]`, `:FormatDisable[!]` | Same, but explicit |
| `:FormatInfo` | Format on save state and formatters of the buffer |
| `:Lint` | Run linters for the buffer |
| `:LintToggle` | Toggle lint on save (clears lint diagnostics when off) |

## plugins.lua

A flat switchboard keyed by a short name. Every plugin spec and every
plugin keymap reads its flag via `require("core.utils").is_enabled("<name>")`.
A plugin missing from the table counts as enabled.

Some entries carry options, read via `require("core.utils").option()`:

| Option | Default | Effect |
|---|---|---|
| `lazy.update_notify` | `false` | Notify about plugin updates on start. Off because with many plugins there is one almost daily, `:Lazy` still lists them |
| `conform.format_on_save` | `false` | Format on save. Off because projects without a shared formatter end up with unrelated diffs |
| `nvim_lint.lint_on_save` | `true` | Run linters after saving |

## tools.lua

Per-language tooling, consumed by `lsp.lua`, `formatting.lua`,
`linting.lua` and `mason.lua` through helpers in `core/utils.lua`.

The languages in `machine.lua` are the base and get their Treesitter
parsers and Mason packages. Tools of the other languages are used when they
are on PATH (e.g. from `nix develop`). `machine.lua` is generated by chezmoi
from `~/.config/chezmoi/chezmoi.toml`, the default languages come from the
pack (`.chezmoidata/packs.toml` in the dotfiles repo):

```toml
[data]
    nvim_languages = ["lua", "python", "sh"]
    nvim_mason = false   # optional, every tool from PATH (default off on NixOS)
```

Then `chezmoi apply`. Use the keys from the table below (`c` also covers
`cpp`, `javascript` covers `typescript`, jsx and tsx).

- `lsp` is a list, a filetype can have several clients (e.g. `vue`)
- `tools` are extra mason packages an LSP calls itself (e.g. shellcheck)
- `parsers` are the Treesitter parsers of the language (`sh` → `bash`); lua,
  vimdoc, markdown, git and a few more are always installed (`M.base_parsers`)
- `install = "mason"` lets Mason install the tools, `install = "system"` expects
  them from a package manager, rustup, go install, ...; LSP, linters and
  formatters are configured either way, missing LSPs and linters are skipped

| Filetype | LSP | Linters | Formatters | Install |
|---|---|---|---|---|
| python | basedpyright | - | ruff_format | mason |
| lua | lua_ls | - | stylua | mason |
| perl | perlnavigator | - | - | system |
| rust | rust_analyzer (clippy) | - | rustfmt | system (rustup) |
| go | gopls | - | gofumpt | system (go install) |
| ruby | ruby_lsp | rubocop via LSP | rubocop via LSP | system (bundle) |
| c, cpp | clangd | - | clang-format | mason |
| java | jdtls | - | google-java-format | mason |
| kotlin | kotlin_lsp | - | ktlint | mason |
| html | html, emmet_language_server, tailwindcss | eslint_d | prettier | mason |
| css | cssls, emmet_language_server, tailwindcss | eslint_d | prettier | mason |
| javascript, typescript, jsx, tsx | vtsls | eslint_d | prettier | mason |
| vue | vue_ls, vtsls, emmet_language_server, tailwindcss | eslint_d | prettier | mason |
| yaml | yamlls (kubernetes schema) | - | prettier | mason |
| json | jsonls | - | prettier | mason |
| toml | tombi | - | tombi via LSP | mason |
| nix | nixd | - | nixfmt | system (nix) |
| markdown | marksman | - | prettier | mason |
| sh | bashls (+ shellcheck) | - | shfmt | mason |
| dockerfile, compose | docker_language_server | hadolint | - | mason |
| helm | helm_ls | - | - | mason |
| ansible | ansiblels (+ ansible-lint) | - | - | mason |
| jinja | jinja_lsp | - | - | mason |
| systemd (quadlets) | systemd_lsp | - | - | mason |

Notes:

- `vue_ls` only covers template and style, `vtsls` provides TypeScript in
  `.vue` files through `@vue/typescript-plugin` (set up in `lsp.lua`), see
  the [vue wiki](https://github.com/vuejs/language-tools/wiki/Neovim)
- yamlls applies the kubernetes schema to `k8s/`, `kubernetes/`,
  `manifests/` and `*.k8s.yaml`; other files can use a modeline:
  `# yaml-language-server: $schema=<url>`
- nix tools come from nix itself, e.g.
  `nix profile install nixpkgs#nixd nixpkgs#nixfmt`; nixd also reports
  unused bindings and anti-patterns, so there is no extra linter
- formatting without a formatter entry falls back to the LSP
  (`lsp_format = "fallback"`)
