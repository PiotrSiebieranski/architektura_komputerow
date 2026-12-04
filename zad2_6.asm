; Zadanie 2.6 - wczytanie wiersza (Latin 2) i wyświetlenie go przez MessageBoxA (Windows 1250)
.686
.model flat
extern _ExitProcess@4 : PROC
extern _MessageBoxA@16 : PROC
extern __write : PROC
extern __read : PROC
public _main
TAB_SIZE equ 18
.data
prompt_text db 10, 'Prosz', 0A9H, ' napisa', 86H, ' jaki', 98H
            db ' tekst i nacisn', 0A5H, 86H, ' Enter', 10
prompt_end  db ?
buffer      db 81 dup (0)           ; dodatkowy bajt na kończące zero
char_count  dd ?
box_title   db 'Komunikat', 0
; pary liter: ą Ą ć Ć ę Ę ł Ł ń Ń ó Ó ś Ś ź Ź ż Ż (kody Latin 2)
latin2_tab   db 0A5H,0A4H, 86H,8FH, 0A9H,0A8H, 88H,9DH, 0E4H,0E3H
             db 0A2H,0E0H, 98H,97H, 0ABH,8DH, 0BEH,0BDH
; te same litery w Windows 1250
win1250_tab  db 0B9H,0A5H, 0E6H,0C6H, 0EAH,0CAH, 0B3H,0A3H, 0F1H,0D1H
             db 0F3H,0D3H, 09CH,08CH, 09FH,08FH, 0BFH,0AFH
.code
_main PROC
    mov ecx, (OFFSET prompt_end) - (OFFSET prompt_text)
    push ecx
    push OFFSET prompt_text
    push 1
    call __write
    add esp, 12

    push 80
    push OFFSET buffer
    push 0
    call __read                     ; w EAX liczba wczytanych znaków
    add esp, 12

    mov char_count, eax
    mov ecx, eax                    ; licznik obiegów pętli
    test ecx, ecx
    jz show
    mov ebx, 0                      ; indeks w buforze

conv:
    mov dl, buffer[ebx]
    cmp dl, 128
    jb keep                         ; ASCII jest taki sam w obu kodowaniach
    mov esi, 0                      ; indeks w tablicy latin2_tab
search:
    cmp dl, latin2_tab[esi]
    je found
    inc esi
    cmp esi, TAB_SIZE
    jb search
    jmp keep                        ; nieznany znak - bez zmian
found:
    mov dl, win1250_tab[esi]        ; kod w Windows 1250
    mov buffer[ebx], dl
keep:
    inc ebx
    dec ecx
    jnz conv

show:
    mov eax, char_count
    mov buffer[eax], 0              ; zero kończące tekst dla MessageBoxA

    push 0                          ; MB_OK
    push OFFSET box_title
    push OFFSET buffer
    push 0                          ; NULL
    call _MessageBoxA@16

    push 0
    call _ExitProcess@4
_main ENDP
END
