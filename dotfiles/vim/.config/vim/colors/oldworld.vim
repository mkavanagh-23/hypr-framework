" OldWorld in dark and light, after oldworld.nvim. The mode is set by theme-switch.sh.
" The light colors are the same as in Neovim's lua/config/theme.lua

function! OldworldMode() abort
  let l:file = expand('~/.local/state/oldworld/mode')
  return filereadable(l:file) && get(readfile(l:file, '', 1), 0, '') ==# 'light' ? 'light' : 'dark'
endfunction

let s:mode = OldworldMode()

" Name: dark, light, and the console's color
let s:palette = {
      \ 'bg':       ['#161617', '#edebf0', 0],
      \ 'fg':       ['#c9c7cd', '#27272a', 7],
      \ 'subtext1': ['#b4b1ba', '#3f3c46', 7],
      \ 'subtext2': ['#9f9ca6', '#56525e', 7],
      \ 'subtext3': ['#8b8693', '#625e6a', 8],
      \ 'subtext4': ['#6c6874', '#6c6874', 8],
      \ 'selected': ['#27272a', '#dbd8e0', 8],
      \ 'raised':   ['#1b1b1c', '#f7f6f9', 0],
      \ 'border':   ['#3b3b3e', '#c4c0cb', 8],
      \ 'red':      ['#ea83a5', '#973254', 1],
      \ 'green':    ['#90b99f', '#3c5f48', 2],
      \ 'yellow':   ['#e6b99d', '#7e4a2a', 3],
      \ 'orange':   ['#f5a191', '#8f3f30', 3],
      \ 'blue':     ['#92a2d5', '#3c539d', 4],
      \ 'purple':   ['#aca1cf', '#5c4b94', 5],
      \ 'magenta':  ['#e29eca', '#933171', 5],
      \ 'cyan':     ['#85b5ba', '#375d61', 6],
      \ 'addbg':    ['#2e3732', '#cacfce', 0],
      \ 'changebg': ['#433230', '#dac9ca', 0],
      \ 'deletebg': ['#402c33', '#dcc6d1', 0],
      \ 'none':     ['NONE', 'NONE', 'NONE'],
      \ }

" Setting the background can load the color scheme again, so only do it if it changes
unlet! g:colors_name
if &background !=# s:mode
  let &background = s:mode
endif
highlight clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'oldworld'

function! s:Hi(groups, fg, bg, attr) abort
  let l:i = s:mode ==# 'light'
  for l:group in split(a:groups)
    execute 'highlight' l:group
          \ 'guifg=' . s:palette[a:fg][l:i] 'guibg=' . s:palette[a:bg][l:i] 'guisp=NONE'
          \ 'ctermfg=' . s:palette[a:fg][2] 'ctermbg=' . s:palette[a:bg][2]
          \ 'gui=' . a:attr 'cterm=' . a:attr 'term=' . a:attr
  endfor
endfunction

" Editor. Normal has no background, so the terminal's see-through one shows
call s:Hi('Normal', 'fg', 'none', 'NONE')
call s:Hi('Cursor lCursor CursorIM', 'bg', 'fg', 'NONE')
call s:Hi('CursorLine CursorColumn ColorColumn', 'none', 'selected', 'NONE')
call s:Hi('LineNr SignColumn FoldColumn Folded NonText EndOfBuffer Conceal', 'subtext4', 'none', 'NONE')
call s:Hi('CursorLineNr', 'subtext1', 'none', 'NONE')
call s:Hi('SpecialKey', 'subtext2', 'none', 'NONE')
call s:Hi('VertSplit', 'border', 'none', 'NONE')
call s:Hi('StatusLine StatusLineTerm', 'fg', 'selected', 'NONE')
call s:Hi('StatusLineNC StatusLineTermNC TabLine TabLineFill', 'subtext4', 'none', 'NONE')
call s:Hi('TabLineSel', 'fg', 'selected', 'NONE')
call s:Hi('Visual VisualNOS', 'none', 'border', 'NONE')
call s:Hi('Search', 'yellow', 'selected', 'underline')
call s:Hi('IncSearch CurSearch', 'bg', 'yellow', 'NONE')
call s:Hi('MatchParen', 'yellow', 'none', 'underline')
call s:Hi('Pmenu', 'fg', 'raised', 'NONE')
call s:Hi('PmenuSel', 'fg', 'border', 'NONE')
call s:Hi('PmenuSbar', 'none', 'selected', 'NONE')
call s:Hi('PmenuThumb', 'none', 'subtext4', 'NONE')
call s:Hi('WildMenu', 'bg', 'purple', 'NONE')
call s:Hi('Directory Question', 'purple', 'none', 'NONE')
call s:Hi('Title', 'green', 'none', 'NONE')
call s:Hi('MoreMsg', 'magenta', 'none', 'NONE')
call s:Hi('ModeMsg', 'subtext2', 'none', 'bold')
call s:Hi('ErrorMsg Error', 'orange', 'none', 'NONE')
call s:Hi('WarningMsg', 'yellow', 'none', 'NONE')
call s:Hi('QuickFixLine', 'red', 'selected', 'NONE')
call s:Hi('SpellBad', 'orange', 'none', 'underline')
call s:Hi('SpellCap SpellLocal SpellRare', 'yellow', 'none', 'underline')
call s:Hi('DiffAdd', 'green', 'addbg', 'NONE')
call s:Hi('DiffChange', 'orange', 'changebg', 'NONE')
call s:Hi('DiffDelete', 'red', 'deletebg', 'NONE')
call s:Hi('DiffText', 'bg', 'orange', 'NONE')

" Syntax
call s:Hi('Comment', 'subtext3', 'none', 'NONE')
call s:Hi('SpecialComment', 'subtext4', 'none', 'NONE')
call s:Hi('Identifier Statement', 'fg', 'none', 'NONE')
call s:Hi('Constant PreProc Define Macro PreCondit Structure htmlTagName', 'red', 'none', 'NONE')
call s:Hi('String Character', 'green', 'none', 'NONE')
call s:Hi('Number Float', 'magenta', 'none', 'NONE')
call s:Hi('Function Conditional Special', 'blue', 'none', 'NONE')
call s:Hi('Repeat Label Keyword Exception Include', 'purple', 'none', 'NONE')
call s:Hi('Boolean Operator Type StorageClass Typedef SpecialChar Tag Debug Todo', 'yellow', 'none', 'NONE')
call s:Hi('Underlined', 'none', 'none', 'underline')
call s:Hi('diffAdded', 'green', 'none', 'NONE')
call s:Hi('diffRemoved diffLine', 'red', 'none', 'NONE')
call s:Hi('diffChanged', 'yellow', 'none', 'NONE')
