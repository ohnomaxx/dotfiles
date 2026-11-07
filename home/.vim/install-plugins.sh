#!/usr/bin/env bash
# Rerunnable: preserve existing repositories and local edits.
set -euo pipefail
vim_dir="$HOME/.vim"
mkdir -p "$vim_dir"/{autoload,bundle,bin,src}
export GIT_TERMINAL_PROMPT=0
clone() {
  local repo="$1" dest="$2"
  shift 2
  if [[ -d "$dest/.git" ]]; then
    printf 'Keeping existing checkout: %s\n' "$dest"
  elif [[ -e "$dest" ]]; then
    printf 'Refusing to overwrite: %s\n' "$dest" >&2
    return 1
  else
    git clone --depth 1 "$@" "https://github.com/$repo.git" "$dest"
  fi
}
clone tpope/vim-pathogen "$vim_dir/pathogen"
ln -sfn ../pathogen/autoload/pathogen.vim "$vim_dir/autoload/pathogen.vim"
clone neoclide/coc.nvim "$vim_dir/bundle/coc.nvim" --branch release
clone preservim/nerdtree "$vim_dir/bundle/nerdtree"
clone junegunn/fzf "$vim_dir/bundle/fzf"
clone junegunn/fzf.vim "$vim_dir/bundle/fzf.vim"
clone vim-airline/vim-airline "$vim_dir/bundle/vim-airline"
clone vim-airline/vim-airline-themes "$vim_dir/bundle/vim-airline-themes"
clone rking/ag.vim "$vim_dir/bundle/ag.vim"
if ! command -v fzf >/dev/null; then
  "$vim_dir/bundle/fzf/install" --bin
fi
if ! command -v ag >/dev/null && [[ ! -x "$vim_dir/bin/ag" ]]; then
  clone ggreer/the_silver_searcher "$vim_dir/src/the_silver_searcher"
  (
    cd "$vim_dir/src/the_silver_searcher"
    ./build.sh
    install -m 755 ag "$vim_dir/bin/ag"
  )
fi
vim -N -u "$HOME/.vimrc" -i NONE -n -es '+call pathogen#helptags()' '+qa!'
if ! command -v node >/dev/null; then
  printf 'Coc needs Node.js. On Arch: sudo pacman -S nodejs npm\n' >&2
  exit 1
fi
printf 'Plugins installed. Restart Vim; use :CocInstall for language extensions.\n'
