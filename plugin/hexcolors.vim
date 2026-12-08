
" ==========================================================
" HexColors - HEX Color Preview for Vim
" Version: 1.1.0
" Requires: Vim 9.2+
" ==========================================================

if exists('g:loaded_hexcolors')
    finish
endif

if !has('textprop') || (!has('termguicolors') && !has('gui_running'))
    finish
endif

let g:loaded_hexcolors = 1

" ==========================================================
" Configuration
" ==========================================================

" Enable HexColors by default
if !exists('g:hexcolors_enabled')
    let g:hexcolors_enabled = 1
endif

" Color indicator symbol
if !exists('g:hexcolors_symbol')
    let g:hexcolors_symbol = '▪'
endif

" Number of spaces before the indicator
if !exists('g:hexcolors_spacing')
    let g:hexcolors_spacing = 1
endif

" Maximum number of lines to process
" Set to 0 to disable the limit
if !exists('g:hexcolors_max_lines')
    let g:hexcolors_max_lines = 5000
endif

" ==========================================================
" Script configuration
" ==========================================================

let s:hex_pattern = '#\%([0-9A-Fa-f]\{6}\|[0-9A-Fa-f]\{3}\)\>'

" ==========================================================
" Normalize HEX colors
" Converts #RGB to #RRGGBB
" ==========================================================

function! s:NormalizeHex(hex) abort

    let l:value = substitute(a:hex, '#', '', '')

    if len(l:value) == 3
        let l:value = l:value[0] . l:value[0]
                    \ . l:value[1] . l:value[1]
                    \ . l:value[2] . l:value[2]
    endif

    return '#' . toupper(l:value)

endfunction

" ==========================================================
" Create highlight group and text property type
" ==========================================================

function! s:CreateColorType(hex) abort

    let l:color = s:NormalizeHex(a:hex)
    let l:name = 'HexColors_' . strpart(l:color, 1)

    execute 'highlight ' . l:name
                \ . ' guifg=' . l:color
                \ . ' guibg=NONE'
                \ . ' gui=NONE'
                \ . ' ctermfg=' . s:HexToCterm(l:color)
                \ . ' ctermbg=NONE'
                \ . ' cterm=NONE'

    if empty(prop_type_get(l:name))
        call prop_type_add(l:name, {
                    \ 'highlight': l:name,
                    \ 'combine': v:false
                    \ })
    endif

    return l:name

endfunction

" ==========================================================
" Nearest xterm-256 color, for terminals without truecolor
" ==========================================================

function! s:HexToCterm(color) abort

    let l:rgb = map([1, 3, 5], {_, i -> str2nr(strpart(a:color, i, 2), 16)})
    let l:levels = [0, 95, 135, 175, 215, 255]

    " Closest entry in the 6x6x6 color cube (16-231)
    let l:idx = map(copy(l:rgb),
                \ {_, v -> v < 48 ? 0 : v < 115 ? 1 : (v - 35) / 40})
    let l:cube = map(copy(l:idx), {_, i -> l:levels[i]})

    " Closest entry in the grayscale ramp (232-255)
    let l:avg = (l:rgb[0] + l:rgb[1] + l:rgb[2]) / 3
    let l:gray = min([23, max([0, (l:avg - 3) / 10])])
    let l:level = 8 + l:gray * 10

    let l:cube_dist = 0
    let l:gray_dist = 0

    for l:i in range(3)
        let l:cube_dist += (l:rgb[l:i] - l:cube[l:i]) * (l:rgb[l:i] - l:cube[l:i])
        let l:gray_dist += (l:rgb[l:i] - l:level) * (l:rgb[l:i] - l:level)
    endfor

    if l:gray_dist < l:cube_dist
        return 232 + l:gray
    endif

    return 16 + 36 * l:idx[0] + 6 * l:idx[1] + l:idx[2]

endfunction

" ==========================================================
" Remove previous color indicators
" ==========================================================

function! s:ClearColors() abort

    if exists('b:hexcolors_types') && !empty(b:hexcolors_types)

        call prop_remove({
                    \ 'types': b:hexcolors_types,
                    \ 'all': v:true
                    \ }, 1, line('$'))

    endif

    let b:hexcolors_types = []
    let b:hexcolors_tick = -1
    let b:hexcolors_config = ''

endfunction

" ==========================================================
" Refresh color indicators
" ==========================================================

function! s:RefreshColors(force) abort

    if !g:hexcolors_enabled
        return
    endif

    " Ignore special buffers
    if &buftype !=# ''
        return
    endif

    " Validate configuration
    let l:symbol = g:hexcolors_symbol
    let l:spacing = max([0, g:hexcolors_spacing])
    let l:max_lines = max([0, g:hexcolors_max_lines])

    " Configuration signature
    let l:config = string([
                \ l:symbol,
                \ l:spacing,
                \ l:max_lines
                \ ])

    " Avoid unnecessary refreshes
    if !a:force
                \ && exists('b:hexcolors_tick')
                \ && b:hexcolors_tick == b:changedtick
                \ && get(b:, 'hexcolors_config', '') ==# l:config
        return
    endif

    " Remove previous indicators
    call s:ClearColors()

    " Avoid processing excessively large buffers
    if l:max_lines > 0 && line('$') > l:max_lines

        if !get(b:, 'hexcolors_limit_warning', 0)
            echohl WarningMsg
            echomsg 'HexColors: Buffer exceeds the configured line limit.'
            echohl None

            let b:hexcolors_limit_warning = 1
        endif

        let b:hexcolors_tick = b:changedtick
        let b:hexcolors_config = l:config

        return
    endif

    let b:hexcolors_limit_warning = 0

    let l:indicator = repeat(' ', l:spacing) . l:symbol

    " Iterate through buffer lines
    for l:lnum in range(1, line('$'))

        let l:line = getline(l:lnum)
        let l:start = 0

        " Search for HEX colors
        while 1

            let l:match = matchstrpos(
                        \ l:line,
                        \ s:hex_pattern,
                        \ l:start
                        \ )

            if l:match[1] < 0
                break
            endif

            let l:hex = l:match[0]
            let l:end = l:match[2]

            " Create color property type
            let l:type = s:CreateColorType(l:hex)

            " Register property type for cleanup
            if index(b:hexcolors_types, l:type) < 0
                call add(b:hexcolors_types, l:type)
            endif

            " Add virtual color indicator
            call prop_add(l:lnum, l:end + 1, {
                        \ 'type': l:type,
                        \ 'text': l:indicator
                        \ })

            " Continue after current match
            let l:start = l:end

        endwhile

    endfor

    " Save current buffer state
    let b:hexcolors_tick = b:changedtick
    let b:hexcolors_config = l:config

endfunction

" ==========================================================
" Public commands
" ==========================================================

" Manually refresh color indicators
command! HexColorsRefresh call <SID>RefreshColors(1)

" Enable HexColors
function! s:Enable() abort

    let g:hexcolors_enabled = 1

    call <SID>RefreshColors(1)

    echomsg 'HexColors: Enabled'

endfunction

command! HexColorsEnable call <SID>Enable()

" Disable HexColors
function! s:Disable() abort

    let g:hexcolors_enabled = 0

    call <SID>ClearColors()

    echomsg 'HexColors: Disabled'

endfunction

command! HexColorsDisable call <SID>Disable()

" Toggle plugin state
function! s:Toggle() abort

    if g:hexcolors_enabled
        call <SID>Disable()
    else
        call <SID>Enable()
    endif

endfunction

command! HexColorsToggle call <SID>Toggle()

" ==========================================================
" Automatic updates
" ==========================================================

augroup HexColorsPlugin

    autocmd!

    " Initialize when a buffer is loaded or entered
    autocmd BufReadPost,BufEnter * call <SID>RefreshColors(0)

    " Refresh after text changes
    autocmd TextChanged,TextChangedI * call <SID>RefreshColors(0)

augroup END

" ==========================================================
" Initialize current buffer
" ==========================================================

if g:hexcolors_enabled
    call <SID>RefreshColors(0)
endif
