; Zadanie 2.5 - wczytanie wiersza, zamiana na wielkie litery (także polskie) i wyświetlenie
; Kodowanie klawiatury/konsoli: Latin 2 (CP852)
.686
.model flat
extern _ExitProcess@4 : PROC
extern __write : PROC
extern __read : PROC
public _main
TAB_SIZE equ 9
.data
prompt_text db 10, 'Prosz', 0A9H, ' napisa', 86H, ' jaki', 98H
            db ' tekst i nacisn', 0A5H, 86H, ' Enter', 10
; Znak `?` oznacza niezainicalizowane dane

prompt_end  db ?
buffer      db 80 dup (?)
char_count  dd ?
; kody Latin 2:  ą    ć   ę    ł   ń    ó    ś   ź    ż
lower_tab   db 0A5H, 86H, 0A9H, 88H, 0E4H, 0A2H, 98H, 0ABH, 0BEH
; odpowiadające wielkie litery: Ą Ć Ę Ł Ń Ó Ś Ź Ż
upper_tab   db 0A4H, 8FH, 0A8H, 9DH, 0E3H, 0E0H, 97H, 8DH, 0BDH
.code
_main PROC
    mov ecx, (OFFSET prompt_end) - (OFFSET prompt_text)
    push ecx
    push OFFSET prompt_text
    push 1
    call __write                    ; wyświetlenie tekstu początkowego
    add esp, 12

    push 80                         ; maksymalna liczba znaków
    push OFFSET buffer
    push 0                          ; nr urządzenia (klawiatura)
    call __read
    add esp, 12

    mov char_count, eax             ; liczba wczytanych znaków
    mov ecx, eax                    ; licznik obiegów pętli
    test ecx, ecx
    jz show                         ; nic nie wczytano
    mov ebx, 0                      ; indeks początkowy

next_char:
    mov dl, buffer[ebx]             ; pobranie kolejnego znaku
    cmp dl, 'a'
    jb skip                         ; mniejszy od 'a' - bez zmian
    cmp dl, 'z'
    ja national                     ; większy od 'z' - może to polska litera
    sub dl, 20H                     ; zamiana na wielką literę (ASCII)
    jmp store
national:
    cmp dl, 128
    jb skip                         ; zwykły znak ASCII - bez zmian
    mov esi, 0                      ; indeks w tablicy lower_tab
search:
    cmp dl, lower_tab[esi]
    je found
    inc esi
    cmp esi, TAB_SIZE
    jb search
    jmp skip                        ; to nie jest mała polska litera
found:
    mov dl, upper_tab[esi]          ; kod odpowiedniej wielkiej litery
store:
    mov buffer[ebx], dl             ; odesłanie znaku do pamięci
skip:
    inc ebx                         ; inkrementacja indeksu
    dec ecx                         ; pętla za długa dla rozkazu LOOP
    jnz next_char

show:
    push char_count
    push OFFSET buffer
    push 1
    call __write                    ; wyświetlenie przekształconego tekstu
    add esp, 12

    push 0
    call _ExitProcess@4
_main ENDP
END
