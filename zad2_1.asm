; Zadanie 2.1 - tekst powitalny z poprawnymi polskimi literami (konsola = Latin 2 / CP852)
.686
.model flat
extern _ExitProcess@4 : PROC
extern __write : PROC
public _main
.data
greeting db 10, 'Prosz', 0A9H, ' napisa', 86H, ' jaki', 98H
         db ' tekst i nacisn', 0A5H, 86H, ' Enter', 10
greeting_end db ?
.code
_main PROC
    mov ecx, (OFFSET greeting_end) - (OFFSET greeting) ; liczba znaków tekstu
    push ecx
    push OFFSET greeting    ; adres tekstu
    push 1                  ; nr urządzenia (ekran)
    call __write
    add esp, 12             ; usunięcie parametrów ze stosu
    push 0
    call _ExitProcess@4
_main ENDP
END
