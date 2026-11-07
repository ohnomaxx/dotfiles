" Plugin repositories: ~/.vim/bundle
set nocompatible
let mapleader = ' '
if filereadable(expand('~/.vim/autoload/pathogen.vim'))
  execute pathogen#infect()
endif
source ~/.vim/config/editor.vim
source ~/.vim/config/plugins.vim
filetype plugin indent on
syntax enable
