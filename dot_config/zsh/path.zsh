# PATH for every system, missing directories are dropped.
# Sourced from .zshenv and again from .zprofile, because macOS' /etc/zprofile
# (path_helper) moves the system directories in front of ours.

typeset -U path fpath

for prefix in /opt/homebrew /home/linuxbrew/.linuxbrew; do
  if [[ -x $prefix/bin/brew ]]; then
    export HOMEBREW_PREFIX=$prefix
    break
  fi
done
unset prefix

path=(
  $HOME/.local/bin
  $HOME/.cargo/bin
  ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/bin}
  ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/sbin}
  $path
  $HOME/.orbstack/bin
)
path=($^path(N-/))
