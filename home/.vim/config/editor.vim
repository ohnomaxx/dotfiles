set encoding=utf-8

set backspace=indent,eol,start

inoremap ( ()<ESC>i
inoremap [ []<ESC>i
inoremap { {}<ESC>i
inoremap {<CR> {<CR><ESC>o
inoremap {} {}
inoremap [] []
inoremap () ()


set incsearch
set ignorecase
set hlsearch

set nowrap
set number

set wildmenu

set tabstop=8
set shiftwidth=8
set scrolloff=10


let &t_ZH="\e[3m"
let &t_ZR="\e[23m"

set colorcolumn=80
hi ColorColumn ctermbg=darkgrey ctermfg=white
augroup user_editor
  autocmd!
  autocmd FileType gitcommit,gitsendemail setlocal colorcolumn=72
augroup END

function! ListcharsToggle()
	if !exists('g:listchars_on') || !g:listchars_on
		set listchars=tab:→\ ,space:·,trail:·
		set list
		hi Specialkey guifg=#111111 ctermfg=darkgrey
		let g:listchars_on=1
	else
		set nolist
		let g:listchars_on=0
	endif
endfunction
command! Lc call ListcharsToggle()
nnoremap <Leader>a :Lc<CR>

nnoremap <Leader>h :tabp<CR>
nnoremap <Leader>l :tabn<CR>
nnoremap <Leader>T :tabnew<CR>
nnoremap <Leader>q :tabclose<CR>

if &t_BE == ""
	let &t_BE = "\e[?2004h"
	let &t_BD = "\e[?2004l"
	let &t_PS = "\e[?200~"
	let &t_PE = "\e[?201~"
endif


