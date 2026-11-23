""" Reference """
" https://github.com/wsdjeg/SpaceVim
" https://github.com/chenxuan520/vim-fast

""" Options """
set nocompatible
set background=dark
colorscheme desert
set termguicolors
syntax on
filetype plugin indent on
set expandtab
set tabstop=2
set shiftwidth=2
set softtabstop=2
set autoindent
set smartindent
set number
set relativenumber
set cursorline
set backspace=indent,eol,start
set nowrap
set nobackup
set nowritebackup
set noswapfile
set noundofile

""" Keybindings """
let mapleader = " "
let maplocalleader = ","
imap jk <Esc>
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nmap <C-a> <Home>
nmap <C-e> <End>
imap <C-a> <Home>
imap <C-e> <End>
cmap <C-a> <Home>
cmap <C-e> <End>

""" Autocommands """
augroup RestoreCursor
  autocmd!
  autocmd BufReadPost *
        \ if line("'\"") >= 1 && line("'\"") <= line("$") && &ft !~# 'commit'
        \ |   exe "normal! g`\""
        \ | endif
augroup END

""" vim-plug """
let data_dir = has('win32') || has('win64') ? '$HOME\vimfiles' : '~/.vim'
if empty(glob(data_dir.'/autoload/plug.vim'))
  if has('win32') || has('win64')
    silent execute '!powershell -Command "New-Item -Path "'.data_dir.' -Name autoload -Type Directory -Force; Invoke-WebRequest -Uri https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim -OutFile '.data_dir.'\autoload\plug.vim"'
  else
    silent execute '!curl -fLo '.data_dir.'/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  endif
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin()

Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim', { 'on': ['Files', 'Buffers', 'Colors', 'Lines', 'BLines', 'History', 'Commands', 'Rg'] }
nnoremap <Leader><Leader> <Cmd>Commands<Cr>
nnoremap <Leader>ff <Cmd>Files<Cr>
nnoremap <Leader>fb <Cmd>Buffers<Cr>
nnoremap <Leader>fc <Cmd>Colors<Cr>
nnoremap <Leader>fw <Cmd>Rg 
nnoremap <Leader>fs <Cmd>Lines<Cr>
nnoremap <Leader>fS <Cmd>BLines<Cr>
nnoremap <Leader>fr <Cmd>History<Cr>

call plug#end()
