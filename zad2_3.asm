; Zadanie 2.3 - MessageBoxW z emoji (pary zastępcze UTF-16)
; pies U+1F415 -> D83DH DC15H, kot U+1F408 -> D83DH DC08H
.686
.model flat
extern _ExitProcess@4 : PROC
extern _MessageBoxW@16 : PROC
public _main
.data
title_w dw 'Z','n','a','k','i', 0
text_w  dw 'T','o',' ','j','e','s','t',' ','p','i','e','s',' '
        dw 0D83DH, 0DC15H           ; pies
        dw ' ','i',' ','k','o','t',' '
        dw 0D83DH, 0DC08H           ; kot
        dw 0
.code
_main PROC
    push 0                          ; stała MB_OK
    push OFFSET title_w
    push OFFSET text_w
    push 0                          ; NULL
    call _MessageBoxW@16

    push 0
    call _ExitProcess@4
_main ENDP
END
