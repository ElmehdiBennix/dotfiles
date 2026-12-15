" ============================================================================
" Sane Vim defaults
" Stowed to ~/.vimrc
" ============================================================================

" --- Core -------------------------------------------------------------------
set nocompatible
set encoding=utf-8
scriptencoding utf-8
set fileformats=unix,dos

" --- Interface --------------------------------------------------------------
set number
set relativenumber
set cursorline
set showmatch
set showcmd
set showmode
set ruler
set laststatus=2
set wildmenu
set wildmode=longest:full,full
set wildignorecase
set shortmess+=I
set scrolloff=8
set sidescrolloff=8
set signcolumn=yes
set cmdheight=1
set ttyfast
set mouse=a
set updatetime=250
set splitbelow
set splitright
set listchars=tab:>-,trail:·,nbsp:␣

" --- Search -----------------------------------------------------------------
set ignorecase
set smartcase
set incsearch
set hlsearch
set wrapscan

" --- Indentation ------------------------------------------------------------
set autoindent
set smartindent
set shiftwidth=4
set tabstop=4
set softtabstop=4
set expandtab
set copyindent
set preserveindent
set breakindent

" --- Editing ----------------------------------------------------------------
set backspace=indent,eol,start
set hidden
set autoread
set confirm
set history=1000
set timeoutlen=500
set ttimeoutlen=10
set completeopt=menuone,noinsert,noselect
set pumheight=10
set noswapfile
set nobackup
set nowritebackup
set undofile

" --- Undo directory ---------------------------------------------------------
let s:undo_dir = expand('~/.local/state/vim/undo')
if !isdirectory(s:undo_dir)
  call mkdir(s:undo_dir, 'p', 0700)
endif
let &undodir = s:undo_dir

" --- Filetype / syntax ------------------------------------------------------
filetype plugin indent on
syntax on

" --- Colors -----------------------------------------------------------------
" Use the terminal's ANSI palette instead of an independent GUI colorscheme.
set notermguicolors
colorscheme default
set background=dark

" --- Grep with ripgrep when available --------------------------------------
if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case\ $*
  set grepformat=%f:%l:%c:%m
endif

" --- Mappings ---------------------------------------------------------------
" Keep the default backslash leader so no common key gains a timeout delay.
nnoremap <leader>w :write<CR>
nnoremap <leader>q :quit<CR>
nnoremap <leader>h :nohlsearch<CR>

" Keep the cursor centered while scrolling and jumping between matches.
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
nnoremap n nzzzv
nnoremap N Nzzzv

" Move visual selections and keep them selected.
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv
xnoremap < <gv
xnoremap > >gv

" Y yanks to end of line, like many editors.
nnoremap Y y$

" Split navigation.
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Buffer navigation.
nnoremap ]b :bnext<CR>
nnoremap [b :bprevious<CR>

" Escape from terminal mode.
tnoremap <Esc><Esc> <C-\><C-n>

" --- Autocommands -----------------------------------------------------------
augroup user_defaults
  autocmd!
  " Restore the cursor to the last known position in a file.
  autocmd BufReadPost *
        \ if line("'\"") > 1 && line("'\"") <= line("$") |
        \   execute "normal! g`\"" |
        \ endif
augroup END
