; Zadanie 2.2 - MessageBoxA (Windows 1250) i MessageBoxW (UTF-16) z polskimi literami
.686
.model flat
extern _ExitProcess@4 : PROC
extern _MessageBoxA@16 : PROC
extern _MessageBoxW@16 : PROC
public _main
.data
title_unicode dw 'T','e','k','s','t',' ','w',' '
              dw 'f','o','r','m','a','c','i','e',' '
              dw 'U','T','F','-','1','6', 0
; "Każdy znak zajmuje 16 bitów": ż = 017CH, ó = 00F3H
text_unicode  dw 'K','a', 017CH, 'd','y',' ','z','n','a','k',' '
              dw 'z','a','j','m','u','j','e',' '
              dw '1','6',' ','b','i','t', 0F3H, 'w', 0
title_win1250 db 'Tekst w standardzie Windows 1250', 0
; w Windows 1250: ż = BFH, ó = F3H
text_win1250  db 'Ka', 0BFH, 'dy znak zajmuje 8 bit', 0F3H, 'w', 0
.code
_main PROC
    push 0                          ; stała MB_OK
    push OFFSET title_win1250       ; adres tytułu
    push OFFSET text_win1250        ; adres tekstu
    push 0                          ; NULL
    call _MessageBoxA@16

    push 0
    push OFFSET title_unicode
    push OFFSET text_unicode
    push 0
    call _MessageBoxW@16

    push 0                          ; kod powrotu programu
    call _ExitProcess@4
_main ENDP
END
