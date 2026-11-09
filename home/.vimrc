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

" Keep comments grey and italic, including after changing colorschemes.
augroup user_comment_colors
  autocmd!
  autocmd ColorScheme * highlight Comment cterm=italic ctermfg=244 gui=italic guifg=#808080
augroup END
highlight Comment cterm=italic ctermfg=244 gui=italic guifg=#808080
