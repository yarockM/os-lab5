; ЛР5: простая учебная ОС в загрузочном секторе
; nasm -f bin os.asm -o os.bin
; qemu-system-i386 -fda os.bin

BITS 16
ORG 0x7C00

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    xor bx, bx          ; BH=0, BL=0
    sti

    ; текстовый режим 80x25
    mov ax, 0003h
    int 10h

    ; === цветовое стилевое оформление ===
    ; очистить экран: синий фон, жёлтый текст (атрибут 1Eh)
    mov ax, 0600h       ; AH=06h прокрутка/очистка, AL=0 = очистить окно
    mov bh, 1Eh         ; фон = 1 (blue), текст = E (yellow)
    mov cx, 0000h       ; левый верх (0,0)
    mov dx, 184Fh       ; правый низ (24,79)
    int 10h

    ; курсор чуть ниже верха
    mov ah, 02h
    mov bh, 0
    mov dh, 1           ; row = 1
    mov dl, 0
    int 10h

    ; логотип и приветствие
    mov si, logo
    call print_string
    mov si, intro
    call print_string

main_loop:
    mov si, separator
    call print_string

    mov si, ask_name
    call print_string

    mov di, name_buffer
    call read_line        ; строка -> name_buffer, 0-terminated

    mov si, hello_msg
    call print_string
    mov si, name_buffer
    call print_string

    mov si, ask_continue
    call print_string

    call get_key          ; AL = нажатый символ
    push ax               ; сохраним символ

    ; эхо символа
    mov ah, 0Eh
    int 10h

    ; перевод строки
    mov al, 0Dh
    mov ah, 0Eh
    int 10h
    mov al, 0Ah
    mov ah, 0Eh
    int 10h

    pop ax                ; восстановить исходный символ

    cmp al, 'y'
    je  main_loop
    cmp al, 'Y'
    je  main_loop

    ; любая другая клавиша — завершение
    mov si, bye_msg
    call print_string

hang:
    hlt
    jmp hang

; ================= СЕРВИСНЫЕ ПОДПРОГРАММЫ ===================

; ждать клавишу, результат в AL
get_key:
    mov ah, 0
    int 16h
    ret

; вывод 0-терминированной строки DS:SI
print_string:
.ps_next:
    lodsb
    or  al, al
    jz  .ps_done
    mov ah, 0Eh
    int 10h
    jmp .ps_next
.ps_done:
    ret

; чтение строки в буфер DS:DI, до Enter, без Backspace
; в конце добавляет 0 и перевод строки
read_line:
.rl_loop:
    call get_key
    cmp al, 0Dh          ; Enter?
    je  .rl_done

    stosb                ; символ в буфер
    mov ah, 0Eh          ; эхо
    int 10h
    jmp .rl_loop

.rl_done:
    mov al, 0
    stosb                ; 0-терминатор

    mov al, 0Dh          ; CRLF
    mov ah, 0Eh
    int 10h
    mov al, 0Ah
    mov ah, 0Eh
    int 10h
    ret

; ======================== ДАННЫЕ ============================

logo:
    db 0Dh,0Ah
    db ' __  __  ____  _____ ___',0Dh,0Ah
    db '|  \/  ||  _ \| ____|_ _',0Dh,0Ah
    db '| |\/| || |_) |  _|  | |',0Dh,0Ah
    db '| |  | ||  __/| |___ | |',0Dh,0Ah
    db '|_|  |_||_|   |_____|___',0Dh,0Ah
    db 0Dh,0Ah,0

intro:
    db 'demo OS "MPEI-OS"',0Dh,0Ah


separator:
    db '------------------------------',0Dh,0Ah,0

ask_name:
    db 'Your name: ',0

hello_msg:
    db 0Dh,0Ah,'Hello, ',0

ask_continue:
    db 0Dh,0Ah,'Again (y/n): ',0

bye_msg:
    db 0Dh,0Ah,'Bye!',0Dh,0Ah,0

name_buffer  db 32 dup(0)

; ================== ЗАВЕРШЕНИЕ СЕКТОРА ======================

times 510-($-$$) db 0
dw 0xAA55
