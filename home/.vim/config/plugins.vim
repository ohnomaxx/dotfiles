" Hide parameter-name inlay hints at call sites.
let g:coc_user_config = get(g:, 'coc_user_config', {})
let g:coc_user_config['inlayHint.enableParameter'] = v:false

let $PATH = expand('~/.vim/bin') . ':' . $PATH
set laststatus=2
let g:coc_start_at_startup = executable('node')

nnoremap <Leader>n :NERDTreeToggle<CR>
nnoremap <Leader>f :NERDTreeFind<CR>
augroup user_nerdtree
  autocmd!
  autocmd BufEnter * if (winnr("$") == 1 && exists("b:NERDTreeType") && b:NERDTreeType == "primary") | q | endif
augroup END

let g:airline_theme='minimalist'
let g:airline_symbols_ascii=1
let g:airline#extensions#whitespace#checks = ['trailing']

if isdirectory(expand('~/.vim/bundle/coc.nvim')) && executable('node')
inoremap <silent><expr> <TAB>
	\ coc#pum#visible() ? coc#pum#next(1) :
	\ CheckBackspace() ? "\<Tab>" :
	\ coc#refresh()
inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"

inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm()
			\: "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"

function! CheckBackspace() abort
	let col = col('.') - 1
	return !col || getline('.')[col - 1] =~# '\s'
endfunction

nmap <silent> <Leader>d <Plug>(coc-definition)
nmap <silent> <Leader>t <Plug>(coc-type-definition)
nmap <silent> <Leader>i <Plug>(coc-implementation)
nmap <silent> <Leader>r <Plug>(coc-references)

endif

hi! CocFloating ctermfg=255 ctermbg=237
hi! CocPumSearch ctermfg=None ctermbg=None cterm=underline

" Keep fzf's Ag command distinct from ag.vim's :Ag.
let g:fzf_command_prefix = 'Fzf'
let g:fzf_vim = {'command_prefix': 'Fzf'}
nnoremap <Leader>p :FzfFiles<CR>
nnoremap <Leader>b :FzfBuffers<CR>
nnoremap <Leader>/ :FzfAg<Space>
nnoremap <C-f> :FzfAg<Space>


" Current result in Coc's references/location list.
augroup user_coc_list_colors
  autocmd!
  autocmd User CocNvimInit highlight CocListLine cterm=NONE ctermfg=0 ctermbg=252 gui=NONE guifg=#000000 guibg=#d0d0d0
  autocmd ColorScheme * highlight CocListLine cterm=NONE ctermfg=0 ctermbg=252 gui=NONE guifg=#000000 guibg=#d0d0d0
augroup END
highlight CocListLine cterm=NONE ctermfg=0 ctermbg=252 gui=NONE guifg=#000000 guibg=#d0d0d0
