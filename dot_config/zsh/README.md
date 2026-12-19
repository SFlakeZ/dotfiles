# zsh

`~/.zshenv` only sets `ZDOTDIR=~/.config/zsh`, everything else lives here.
No templates and no plugin manager: tool specific parts only run when the tool is installed.

| File | Read by | Content |
|---|---|---|
| `.zshenv` | every zsh | XDG variables, `EDITOR`, `STARSHIP_CONFIG` |
| `path.zsh` | `.zshenv`, `.zprofile` | `PATH` (homebrew, `~/.local/bin`, cargo, OrbStack) |
| `.zprofile` | login shells | `PATH` again, macOS' `/etc/zprofile` reorders it |
| `.zshrc` | interactive shells | history, keys, completion, fzf, starship, plugins |
| `aliases.zsh` | `.zshrc` | aliases |
| `completions/` | `.zshrc` | own completion functions, one `_<command>` file each |

History is kept in `~/.local/state/zsh/history`, caches in `~/.cache/zsh`.

### Keys

vi mode, but every line starts in insert mode with the usual shortcuts
(`Ctrl-A/E/W/U/K/R`, arrows search the history by prefix). `Esc` switches to
normal mode, `v` there or `Ctrl-X Ctrl-E` opens the line in `$EDITOR`.

### Optional tools

| Tool | Adds |
|---|---|
| [fzf](https://github.com/junegunn/fzf) | `Ctrl-R` history, `Ctrl-T` files, `Alt-C` directories |
| [starship](https://starship.rs) | prompt |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | suggestion from history, `→` accepts it |
| [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | highlights the command line |

The plugins are installed with the package manager, not cloned by the shell:

```sh
brew install zsh-autosuggestions zsh-syntax-highlighting      # macOS
sudo apt install zsh-autosuggestions zsh-syntax-highlighting  # Ubuntu
```

On NixOS add `zsh-autosuggestions` and `zsh-syntax-highlighting` to the system packages.

`chezmoi completion zsh` is regenerated into `~/.cache/zsh` when chezmoi gets updated.
