
" ==================================================
" HexColors - Visualizer of HEX colors
" Version: 1.0
" Compatible with Vim 9.2+
" ==================================================


if !has('textprop') || !has('termguicolors')
    finish
endif

" Detect HEX colors: #RGB and #RRGGBB
let s:hex_pattern = '#\%([0-9A-Fa-f]\{6}\|[0-9A-Fa-f]\{3}\)\>'

" --------------------------------------------------
" Normalize HEX colors
" Convert #RGB to #RRGGBB
" --------------------------------------------------

function! s:NormalizeHex(hex) abort
    let l:value = substitute(a:hex, '#', '', '')

    if len(l:value) == 3
        let l:value = l:value[0] . l:value[0]
                    \ . l:value[1] . l:value[1]
                    \ . l:value[2] . l:value[2]
    endif

    return '#' . toupper(l:value)
endfunction

" --------------------------------------------------
" Highlight and property type for a given HEX color
" --------------------------------------------------

function! s:CreateColorType(hex) abort
    let l:color = s:NormalizeHex(a:hex)
    let l:name = 'HexColors_' . strpart(l:color, 1)

    " The symbol uses the HEX color as foreground
    execute 'highlight ' . l:name
                \ . ' guifg=' . l:color
                \ . ' guibg=NONE'
                \ . ' gui=NONE'

    " Register the type if it does not exist yet
    if empty(prop_type_get(l:name))
        call prop_type_add(l:name, {
                    \ 'highlight': l:name,
                    \ 'combine': v:false
                    \ })
    endif

    return l:name
endfunction

" --------------------------------------------------
" Update color samples
" --------------------------------------------------

function! s:RefreshColors() abort

    " Ignore special buffers
    if &buftype !=# ''
        return
    endif

    " Delete samples of previous colors
    if exists('b:hexcolors_types') && !empty(b:hexcolors_types)
        call prop_remove({
                    \ 'types': b:hexcolors_types,
                    \ 'all': v:true
                    \ }, 1, line('$'))
    endif

    " Reload the list of properties
    let b:hexcolors_types = []

    " Iterate through all lines in the buffer
    for l:lnum in range(1, line('$'))

        let l:line = getline(l:lnum)
        let l:start = 0

        " Search for all colors in the line
        while 1

            let l:match = matchstrpos(
                        \ l:line,
                        \ s:hex_pattern,
                        \ l:start
                        \ )

            " End if no more matches exist
            if l:match[1] < 0
                break
            endif

            let l:hex = l:match[0]
            let l:end = l:match[2]

            " Create a highlight group and a property type for the color
            let l:type = s:CreateColorType(l:hex)

            " Register the type to clean up later
            if index(b:hexcolors_types, l:type) < 0
                call add(b:hexcolors_types, l:type)
            endif

            " Add a small color indicator at the end of the HEX color
            call prop_add(l:lnum, l:end + 1, {
                        \ 'type': l:type,
                        \ 'text': ' ▪'
                        \ })

            " Continue searching after the found HEX
            let l:start = l:end

        endwhile
    endfor

endfunction

" --------------------------------------------------
" Manual refresh command
" --------------------------------------------------

command! HexColorsRefresh call <SID>RefreshColors()

" --------------------------------------------------
" Automatically refresh colors
" --------------------------------------------------

augroup HexColorsPlugin

    autocmd!

    " Al abrir o cambiar de buffer
    autocmd BufReadPost,BufEnter * call <SID>RefreshColors()

    " Al modificar el contenido
    autocmd TextChanged,TextChangedI * call <SID>RefreshColors()

augroup END
