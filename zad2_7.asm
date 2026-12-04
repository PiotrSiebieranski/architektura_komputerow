; Zadanie 2.7 - wczytanie wiersza (Latin 2) i wyświetlenie go przez MessageBoxW (UTF-16)
; oraz dodatkowo przez MessageBoxA (Windows 1250)
.686
.model flat
extern _ExitProcess@4 : PROC
extern _MessageBoxA@16 : PROC
extern _MessageBoxW@16 : PROC
extern __write : PROC
extern __read : PROC
public _main
TAB_SIZE equ 18
.data
prompt_text db 10, 'Prosz', 0A9H, ' napisa', 86H, ' jaki', 98H
            db ' tekst i nacisn', 0A5H, 86H, ' Enter', 10
prompt_end  db ?
buffer      db 81 dup (0)
char_count  dd ?
unicode_buf dw 81 dup (0)           ; kopia tekstu w UTF-16
title_a     db 'Komunikat ANSI', 0
title_w     dw 'K','o','m','u','n','i','k','a','t',' ','U','n','i','c','o','d','e', 0
; pary liter: ą Ą ć Ć ę Ę ł Ł ń Ń ó Ó ś Ś ź Ź ż Ż
latin2_tab   db 0A5H,0A4H, 86H,8FH, 0A9H,0A8H, 88H,9DH, 0E4H,0E3H
             db 0A2H,0E0H, 98H,97H, 0ABH,8DH, 0BEH,0BDH
win1250_tab  db 0B9H,0A5H, 0E6H,0C6H, 0EAH,0CAH, 0B3H,0A3H, 0F1H,0D1H
             db 0F3H,0D3H, 09CH,08CH, 09FH,08FH, 0BFH,0AFH
unicode_tab  dw 0105H,0104H, 0107H,0106H, 0119H,0118H, 0142H,0141H, 0144H,0143H
             dw 00F3H,00D3H, 015BH,015AH, 017AH,0179H, 017CH,017BH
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
    call __read
    add esp, 12

    mov char_count, eax
    mov ecx, eax                    ; licznik obiegów pętli
    mov edi, 0                      ; indeks zapisu w unicode_buf (krok 2)
    test ecx, ecx
    jz show
    mov ebx, 0                      ; indeks odczytu z buffer (krok 1)

; przebieg 1: Latin 2 (8 bitów) -> UTF-16 (16 bitów)
build_w:
    movzx eax, buffer[ebx]          ; rozszerzenie znaku do 32 bitów zerami
    cmp al, 128
    jb store_w                      ; ASCII: wystarczy rozszerzenie do 16 bitów
    mov esi, 0                      ; indeks w tablicy latin2_tab
search_w:
    cmp al, latin2_tab[esi]
    je found_w
    inc esi
    cmp esi, TAB_SIZE
    jb search_w
    jmp store_w                     ; nieznany znak - bez zmian
found_w:
    mov ax, unicode_tab[esi*2]      ; adresowanie ze skalą x2 (słowa 16-bitowe)
store_w:
    mov unicode_buf[edi], ax
    add edi, 2                      ; kolejne słowo 16-bitowe
    inc ebx
    dec ecx
    jnz build_w

; przebieg 2: Latin 2 -> Windows 1250 w miejscu (dla MessageBoxA)
    mov ecx, char_count
    mov ebx, 0
conv_a:
    mov dl, buffer[ebx]
    cmp dl, 128
    jb keep_a
    mov esi, 0
search_a:
    cmp dl, latin2_tab[esi]
    je found_a
    inc esi
    cmp esi, TAB_SIZE
    jb search_a
    jmp keep_a
found_a:
    mov dl, win1250_tab[esi]
    mov buffer[ebx], dl
keep_a:
    inc ebx
    dec ecx
    jnz conv_a

show:
    mov eax, char_count
    mov buffer[eax], 0              ; zero kończące dla MessageBoxA
    mov word ptr unicode_buf[edi], 0 ; zero kończące dla MessageBoxW

    push 0
    push OFFSET title_a
    push OFFSET buffer
    push 0
    call _MessageBoxA@16

    push 0
    push OFFSET title_w
    push OFFSET unicode_buf
    push 0
    call _MessageBoxW@16

    push 0
    call _ExitProcess@4
_main ENDP
END
