.model tiny
.code
org 100h

start:
    mov dx, offset intro
    mov ah, 09h
    int 21h

    mov ax, 3500h
    int 21h
    mov old_off, bx
    mov old_seg, es

    push ds
    push cs
    pop ds
    mov dx, offset int0_handler
    mov ax, 2500h
    int 21h
    pop ds

    mov ax, 10
    mov bx, 0

div_instruction:
    div bx

    push ds
    mov dx, old_off
    mov ax, old_seg
    mov ds, ax
    mov ax, 2500h
    int 21h
    pop ds

    mov dx, offset finished
    mov ah, 09h
    int 21h

    mov ax, 4C00h
    int 21h

int0_handler proc far
    push bp
    mov bp, sp

    push ax
    push bx
    push cx
    push dx
    push ds

    push cs
    pop ds

    mov dx, offset msg
    mov ah, 09h
    int 21h

    mov ax, [bp+4]
    call print_hex

    mov dl, ':'
    mov ah, 02h
    int 21h

    mov ax, [bp+2]
    call print_hex

    mov dx, offset opcode
    mov ah, 09h
    int 21h

    mov dx, offset mnemonic
    mov ah, 09h
    int 21h

    add word ptr [bp+2], 2

    pop ds
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp

    iret
int0_handler endp

print_hex proc near
    push ax
    push bx
    push cx
    push dx

    mov bx, ax
    mov ch, 4

hex_loop:
    mov cl, 4
    rol bx, cl
    mov dl, bl
    and dl, 0Fh

    cmp dl, 9
    jbe hex_digit

    add dl, 7

hex_digit:
    add dl, '0'
    mov ah, 02h
    int 21h

    dec ch
    jnz hex_loop

    pop dx
    pop cx
    pop bx
    pop ax
    ret
print_hex endp

intro db 'Programa: INT 0 pertraukimo apdorojimas', 13, 10
      db 'Autorius: Karolis Struckus', 13, 10, '$'

msg db 13, 10, 'Dalyba is nulio! $'
opcode db '  F7F3  $'
mnemonic db 'div bx', 13, 10, '$'
finished db 'Programa baigta.', 13, 10, '$'

old_off dw 0
old_seg dw 0

end start
 