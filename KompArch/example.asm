; Test program for the disassembler. Compile with TASM and TLINK /T.
.model tiny
.code
org 100h

start:
    mov ax,1234h
    mov bx,0105h
    mov cl,bh
    cmp word ptr [bx+0105h],0804h
    add ax,bx
    sub bx,3
    inc ax
    dec bx
    push ds
    pop ds
    push ax
    pop dx
    mov al,[bx]
    mov [bx],ax
    mul bl
    div bl
    call proc1
    jmp short finish

proc1:
    ret

finish:
    mov ax,4C00h
    int 21h

end start
