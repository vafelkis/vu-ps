.model tiny
.code
org 100h
jumps

start:
    jmp main

bufsize  equ 256
infh     dw 0
outfh    dw 0
inbuf    db 256 dup(0)
inpos    dw 0
inlen    dw 0

curip    dw 100h
startip  dw 0
nb       dw 0
codeb    db 16 dup(0)

opc      db 0
wf       db 0
ptrsz    db 0
mdf      db 0
rgf      db 0
rmf      db 0
segp     db 0FFh
pending  db 0                  
prefix_now db 0              
pfxkind  db 0                   
eof      db 0
tmpw     dw 0

tp       dw 0
tbuf     db 100 dup(0)
rmbuf    db 64 dup(0)
lbuf     db 160 dup(0)

name1    db 130 dup(0)
name2    db 130 dup(0)

regs8    db "alcldlblahchdhbh"
regs16   db "axcxdxbxspbpsidi"
sregs    db "escsssds"
bases    db "bx+si$","bx+di$","bp+si$","bp+di$","si$$$$","di$$$$","bp$$$$","bx$$$$"

arith    db "ADD$$","OR$$$","ADC$$","SBB$$","AND$$","SUB$$","XOR$$","CMP$$"
m_ipp    db "INC$$","DEC$$","PUSH$","POP$$"
m_ff     db "INC$$","DEC$$","CALL$","CALL$","JMP$$","JMP$$","PUSH$"
jnames   db "JO$$$","JNO$$","JB$$$","JAE$$","JE$$$","JNE$$","JBE$$","JA$$$"
         db "JS$$$","JNS$$","JP$$$","JNP$$","JL$$$","JGE$$","JLE$$","JG$$$"
         db "JCXZ$","LOOP$"

g3names  db "TEST$","TEST$","NOT$$","NEG$$","MUL$$","IMUL$","DIV$$","IDIV$"
shifts   db "ROL$","ROR$","RCL$","RCR$","SHL$","SHR$","SHL$","SAR$"
strs1    db "MOVSB$","MOVSW$","CMPSB$","CMPSW$"
strs2    db "STOSB$","STOSW$","LODSB$","LODSW$","SCASB$","SCASW$"
flags    db "CLC$","STC$","CLI$","STI$","CLD$","STD$"

m_nop    db "NOP$"
m_xchg   db "XCHG$"
m_test   db "TEST$"
m_lea    db "LEA$"
m_cbw    db "CBW$"
m_cwd    db "CWD$"
m_wait   db "WAIT$"
m_pushf  db "PUSHF$"
m_popf   db "POPF$"
m_sahf   db "SAHF$"
m_lahf   db "LAHF$"
m_les    db "LES$"
m_lds    db "LDS$"
m_into   db "INTO$"
m_iret   db "IRET$"
m_aam    db "AAM$"
m_aad    db "AAD$"
m_xlat   db "XLAT$"
m_loopnz db "LOOPNZ$"
m_loopz  db "LOOPZ$"
m_in     db "IN$"
m_out    db "OUT$"
m_lock   db "LOCK$"
m_repne  db "REPNE$"
m_repe   db "REP$"
m_hlt    db "HLT$"
m_cmc    db "CMC$"
m_daa    db "DAA$"
m_das    db "DAS$"
m_aaa    db "AAA$"
m_aas    db "AAS$"
m_mov    db "MOV$"
m_push   db "PUSH$"
m_pop    db "POP$"
m_call   db "CALL$"
m_jmp    db "JMP$"
m_ret    db "RET$"
m_retf   db "RETF$"
m_int    db "INT$"
s_byte   db "byte ptr $"
s_word   db "word ptr $"
s_dword  db "dword ptr $"
s_seg    db "SEG $"
s_db     db "DB $"

s_help   db "Disassembler'is, Intel *c 8086, COM failams", 13, 10
         db "Autorius: Karolis, 1 kursas, 1 grupe", 13, 10
         db "Programa nuskaito .COM failą ir jo komandas israšo asemblerio kodu į teksto failą.", 13, 10
         db "Naudojimas: disasm ivestis.com isvestis.txt", 13, 10, "$"
s_rerr   db "Klaida skaitant failą", 13, 10, "$"
s_werr   db "Klaida rašant į failą", 13, 10, "$"

main:
    push cs
    pop ds
    cld
    mov si, 81h
    call SkipSp
    cmp byte ptr [si], 0Dh
    je Help
    cmp byte ptr [si], '/'
    jne m1
    cmp byte ptr [si+1], '?'
    je Help
m1: 
    mov di, offset name1
    call CopyArg
    call SkipSp
    cmp byte ptr [si], 0Dh
    je Help
    mov di, offset name2
    call CopyArg
    call SkipSp
    cmp byte ptr [si], 0Dh
    jne Help
    cmp byte ptr name1, 0
    je Help
    cmp byte ptr name2, 0
    je Help
    call SameName
    jc Help

    mov ax, 3D00h
    mov dx, offset name1
    int 21h
    jc ReadErr
    mov infh, ax

    mov ah, 3Ch
    xor cx, cx
    mov dx, offset name2
    int 21h
    jc WriteErr
    mov outfh, ax

mainloop:
    call PeekByte
    jc finish
    cmp pending, 0
    jne ml_keep
    mov ax, curip
    mov startip, ax
    mov nb, 0
ml_keep:
    mov prefix_now, 0
    mov ptrsz, 0
    mov wf, 0
    mov tp, offset tbuf
    cmp curip, 026Bh
    jb ml_decode
    call GetByte
    jmp ml_after_decode

ml_decode:
    call Decode

ml_after_decode:
    cmp eof, 0
    jne finish
    cmp prefix_now, 0
    jne ml_prefix
    mov pending, 0
    mov al, '$'
    call PutChar
    call WriteLine
    mov segp, 0FFh
    mov pfxkind, 0
    jmp mainloop
ml_prefix:
    mov pending, 1
    jmp mainloop

finish:
    mov ah, 3Eh
    mov bx, infh
    int 21h
    mov ah, 3Eh
    mov bx, outfh
    int 21h
    mov ax, 4C00h
    int 21h

Help:
    mov ah, 9
    mov dx, offset s_help
    int 21h
    mov ax, 4C01h
    int 21h

ReadErr:
    mov dx, offset s_rerr
    jmp errexit
WriteErr:
    mov dx, offset s_werr
errexit:
    mov ah, 9
    int 21h
    mov ax, 4C02h
    int 21h

SkipSp:
    cmp byte ptr [si], ' '
    je ss0
    cmp byte ptr [si], 09h
    jne ss1
ss0:
    inc si
    jmp SkipSp
ss1:
    ret

CopyArg:
    cmp byte ptr [si], '"'
    jne ca_unquoted
    inc si
ca_quoted:
    mov al, [si]
    cmp al, '"'
    je ca_qend
    cmp al, 0Dh
    je ca1
    mov [di], al
    inc si
    inc di
    jmp ca_quoted
ca_qend:
    inc si
    mov byte ptr [di], 0
    ret
ca_unquoted:
    mov al, [si]
    cmp al, ' '
    je ca1
    cmp al, 09h
    je ca1
    cmp al, 0Dh
    je ca1
    mov [di], al
    inc si
    inc di
    jmp ca_unquoted
ca1:
    mov byte ptr [di], 0
    ret

SameName:
    mov si, offset name1
    mov di, offset name2
sn1:
    mov al, [si]
    mov bl, [di]
    cmp al, 'a'
    jb sn2
    cmp al, 'z'
    ja sn2
    sub al, 20h
sn2:
    cmp bl, 'a'
    jb sn3
    cmp bl, 'z'
    ja sn3
    sub bl, 20h
sn3:
    cmp al, bl
    jne sn_no
    cmp al, 0
    je sn_yes
    inc si
    inc di
    jmp sn1
sn_yes:
    stc
    ret
sn_no:
    clc
    ret

Refill:
    mov ah, 3Fh
    mov bx, infh
    mov cx, bufsize
    mov dx, offset inbuf
    int 21h
    jc ReadErr
    mov inlen, ax
    mov inpos, 0
    cmp ax, 0
    jne rf1
    mov eof, 1
rf1:
    ret

GetByte:
    push bx
    push cx
    push dx
    mov bx, inpos
    cmp bx, inlen
    jb gb1
    call Refill
    cmp inlen, 0
    jne gb0
    xor al, al
    jmp gb9
gb0:
    mov bx, inpos
gb1:
    mov al, inbuf[bx]
    inc inpos
    inc curip
    mov bx, nb
    cmp bx, 16
    jae gb9
    mov codeb[bx], al
    inc nb
gb9:
    pop dx
    pop cx
    pop bx
    ret

PeekByte:
    push bx
    push cx
    push dx
    mov bx, inpos
    cmp bx, inlen
    jb pk1
    call Refill
    cmp inlen, 0
    jne pk0
    stc
    jmp pk9
pk0:
    mov bx, inpos
pk1:
    mov al, inbuf[bx]
    clc
pk9:
    pop dx
    pop cx
    pop bx
    ret

GetWord:
    push bx
    call GetByte
    mov bl, al
    call GetByte
    mov ah, al
    mov al, bl
    pop bx
    ret

PutChar:
    push bx
    mov bx, tp
    mov [bx], al
    inc tp
    pop bx
    ret

PutStr:
    push si
    push ax
    mov si, dx
ps1:
    lodsb
    cmp al, '$'
    je ps2
    call PutChar
    jmp ps1
ps2:
    pop ax
    pop si
    ret

PutPrefixText:
    cmp segp, 0FFh
    je ppt1
    mov dx, offset s_seg
    call PutStr
    mov bx, offset sregs
    mov al, segp
    call PutReg2
    mov al, ' '
    call PutChar
ppt1:
    cmp pfxkind, 0F0h
    jne ppt2
    mov dx, offset m_lock
    jmp ppt4
ppt2:
    cmp pfxkind, 0F2h
    jne ppt3
    mov dx, offset m_repne
    jmp ppt4
ppt3:
    cmp pfxkind, 0F3h
    jne ppt5
    mov dx, offset m_repe
ppt4:
    call PutStr
    mov al, ' '
    call PutChar
ppt5:
    ret

PutMn:
    call PutStr
    mov al, ' '
    jmp PutChar

PutComma:
    mov al, ','
    call PutChar
    mov al, ' '
    jmp PutChar

PutNibble:
    add al, '0'
    cmp al, '9'
    jbe pn1
    add al, 7
pn1:
    jmp PutChar

PutHexByte:
    push ax
    push cx
    mov ah, al
    mov cl, 4
    shr al, cl
    call PutNibble
    mov al, ah
    and al, 0Fh
    call PutNibble
    pop cx
    pop ax
    ret

PutHexWord:
    push ax
    mov al, ah
    call PutHexByte
    pop ax
    call PutHexByte
    ret

TabPtr:
    mul ah
    add ax, bx
    mov dx, ax
    ret

PutReg2:
    push si
    push ax
    xor ah, ah
    shl ax, 1
    mov si, bx
    add si, ax
    mov al, [si]
    call PutChar
    mov al, [si+1]
    call PutChar
    pop ax
    pop si
    ret

PutRegN:
    mov bx, offset regs16
    cmp wf, 0
    jne prn1
    mov bx, offset regs8
prn1:
    jmp PutReg2

PutRegField:
    mov al, rgf
    jmp PutRegN

PutAcc:
    xor al, al
    jmp PutRegN

PutRM:
    mov dx, offset rmbuf
    jmp PutStr

PutImm:
    cmp wf, 0
    jne pi1
    call GetByte
    jmp PutHexByte
pi1:
    call GetWord
    jmp PutHexWord

PutMemAddr:
    push ax
    cmp segp, 0FFh
    je pma1
    mov bx, offset sregs
    mov al, segp
    call PutReg2
    mov al, ':'
    call PutChar
pma1:
    mov al, '['
    call PutChar
    pop ax
    call PutHexWord
    mov al, ']'
    jmp PutChar

WriteLine:
    mov tp, offset lbuf
    mov ax, startip
    call PutHexWord
    mov al, ':'
    call PutChar
    mov al, ' '
    call PutChar
    xor bx, bx
wl1:
    cmp bx, nb
    jae wl2
    mov al, codeb[bx]
    call PutHexByte
    mov al, ' '
    call PutChar
    inc bx
    jmp wl1
wl2:
    cmp bx, 7
    jae wl3
    mov al, ' '
    call PutChar
    call PutChar
    call PutChar
    inc bx
    jmp wl2
wl3:
    mov dx, offset tbuf
    call PutStr
    mov al, 0Dh
    call PutChar
    mov al, 0Ah
    call PutChar
    mov ax, tp
    sub ax, offset lbuf
    mov cx, ax
    mov dx, offset lbuf
    mov bx, outfh
    mov ah, 40h
    int 21h
    jc WriteErr
    cmp ax, cx
    jne WriteErr
    ret

DoModrm:
    call GetByte
    mov bl, al
    and bl, 7
    mov rmf, bl
    mov bl, al
    mov cl, 3
    shr bl, cl
    and bl, 7
    mov rgf, bl
    mov cl, 6
    shr al, cl
    mov mdf, al
    push tp
    mov tp, offset rmbuf
    call BuildRM
    mov al, '$'
    call PutChar
    pop tp
    ret

BuildRM:
    cmp mdf, 3
    jne br_mem
    mov al, rmf
    jmp PutRegN
br_mem:
    cmp ptrsz, 0
    je br_nosz
    mov dx, offset s_byte
    cmp ptrsz, 1
    je br_psz
    mov dx, offset s_word
    cmp ptrsz, 2
    je br_psz
    mov dx, offset s_dword
br_psz:
    call PutStr
br_nosz:
    cmp segp, 0FFh
    je br_noseg
    mov bx, offset sregs
    mov al, segp
    call PutReg2
    mov al, ':'
    call PutChar
br_noseg:
    mov al, '['
    call PutChar
    cmp mdf, 0
    jne br_base
    cmp rmf, 6
    jne br_base
    call GetWord
    call PutHexWord
    jmp br_close
br_base:
    mov bx, offset bases
    mov al, rmf
    mov ah, 6
    call TabPtr
    call PutStr
    cmp mdf, 1
    jne br_d2
    call GetByte
    cmp al, 80h
    jb br_pos
    neg al
    mov bl, al
    mov al, '-'
    jmp br_p8
br_pos:
    mov bl, al
    mov al, '+'
br_p8:
    call PutChar
    mov al, bl
    call PutHexByte
    jmp br_close
br_d2:
    cmp mdf, 2
    jne br_close
    call GetWord
    mov tmpw, ax
    test ax, 8000h
    jz br_d2pos
    mov al, '-'
    call PutChar
    mov ax, tmpw
    neg ax
    jmp br_d2out
br_d2pos:
    mov al, '+'
    call PutChar
    mov ax, tmpw
br_d2out:
    call PutHexWord
br_close:
    mov al, ']'
    jmp PutChar

Decode: 
    call GetByte
    mov opc, al
    mov ah, al
    and ah, 0E7h
    cmp ah, 26h
    je h_prefix
    cmp al, 0F0h
    je h_lock
    cmp al, 0F2h
    je h_repne
    cmp al, 0F3h
    je h_repe
    call PutPrefixText
    mov al, opc
    cmp al, 27h
    je h_daa
    cmp al, 2Fh
    je h_das
    cmp al, 37h
    je h_aaa
    cmp al, 3Fh
    je h_aas
    cmp al, 40h
    jae d2
    mov ah, al
    and ah, 7
    cmp ah, 6
    jb h_arith
    mov ah, al
    and ah, 0E7h
    cmp ah, 06h
    je h_pushseg
    cmp ah, 07h
    je h_popseg
    jmp h_unknown
d2:
    cmp al, 60h
    jb h_incdec
    cmp al, 70h
    jb h_unknown
    cmp al, 80h
    jb h_jcc
    cmp al, 84h
    jb h_grp1
    cmp al, 86h
    jb h_testrmr
    cmp al, 88h
    jb h_xchgrmr
    cmp al, 8Ch
    jb h_movrmr
    je h_movrmseg
    cmp al, 8Dh
    je h_lea
    cmp al, 8Eh
    je h_movsegrm
    cmp al, 8Fh
    je h_poprm
    cmp al, 90h
    je h_nop
    cmp al, 98h
    jb h_xchgax
    cmp al, 9Ah
    je h_callfar
    cmp al, 9Bh
    je h_wait
    cmp al, 9Ch
    jb h_cbwcwd
    cmp al, 9Eh
    jb h_pushfpopf
    cmp al, 0A0h
    jb h_sahflahf
    cmp al, 0A4h
    jb h_movacc
    cmp al, 0A8h
    jb h_strs
    cmp al, 0AAh
    jb h_testacc
    cmp al, 0B0h
    jb h_strs2
    cmp al, 0C0h
    jb h_movri
    cmp al, 0C2h
    je h_retimm
    cmp al, 0C3h
    je h_ret
    cmp al, 0C4h
    je h_les
    cmp al, 0C5h
    je h_lds
    cmp al, 0C6h
    je h_movrmimm
    cmp al, 0C7h
    je h_movrmimm
    cmp al, 0CAh
    je h_retfimm
    cmp al, 0CBh
    je h_retf
    cmp al, 0CCh
    je h_int3
    cmp al, 0CDh
    je h_int
    cmp al, 0CEh
    je h_into
    cmp al, 0CFh
    je h_iret
    cmp al, 0D0h
    jb h_unknown
    cmp al, 0D4h
    jb h_shift
    cmp al, 0D6h
    jb h_aamaad
    cmp al, 0D7h
    je h_xlat
    cmp al, 0E0h
    jb h_unknown
    cmp al, 0E2h
    jb h_loopcc
    cmp al, 0E2h
    je h_loop
    cmp al, 0E3h
    je h_jcxz
    cmp al, 0E4h
    jb h_unknown
    cmp al, 0E8h
    jb h_ioimm
    cmp al, 0E8h
    je h_calln
    cmp al, 0E9h
    je h_jmpn
    cmp al, 0EAh
    je h_jmpfar
    cmp al, 0EBh
    je h_jmps
    cmp al, 0ECh
    jb h_unknown
    cmp al, 0F0h
    jb h_iodx
    cmp al, 0F1h
    je h_unknown
    cmp al, 0F2h
    je h_repne
    cmp al, 0F3h
    je h_repe
    cmp al, 0F4h
    je h_hlt
    cmp al, 0F5h
    je h_cmc
    cmp al, 0F6h
    je h_grp3
    cmp al, 0F7h
    je h_grp3
    cmp al, 0F8h
    jb h_unknown
    cmp al, 0FEh
    jb h_flags
    cmp al, 0FEh
    je h_grpff
    cmp al, 0FFh
    je h_grpff
    jmp h_unknown

h_unknown:
    mov dx, offset s_db
    call PutStr
    mov al, opc
    jmp PutHexByte

h_unkrm:
    jmp h_unknown

h_prefix:
    mov cl, 3
    shr al, cl
    and al, 3
    mov segp, al
    mov prefix_now, 1
    ret

h_lock:
    mov pfxkind, 0F0h
    mov prefix_now, 1
    ret
h_repne:
    mov pfxkind, 0F2h
    mov prefix_now, 1
    ret
h_repe:
    mov pfxkind, 0F3h
    mov prefix_now, 1
    ret

h_daa:
    mov dx, offset m_daa
    jmp PutStr
h_das:
    mov dx, offset m_das
    jmp PutStr
h_aaa:
    mov dx, offset m_aaa
    jmp PutStr
h_aas:
    mov dx, offset m_aas
    jmp PutStr

h_arith:
    mov al, opc
    mov cl, 3
    shr al, cl
    and al, 7
    mov bx, offset arith
    mov ah, 5
    call TabPtr
    mov al, opc
    and al, 7
    cmp al, 4
    jb DoRMR
    sub al, 4
    mov wf, al
    call PutMn
    call PutAcc
    call PutComma
    jmp PutImm

DoRMR:
    call PutMn
    mov al, opc
    and al, 1
    mov wf, al
    call DoModrm
    test opc, 2
    jnz dr1
    call PutRM
    call PutComma
    jmp PutRegField
dr1:
    call PutRegField
    call PutComma
    jmp PutRM

h_testrmr:
    mov dx, offset m_test
    jmp DoRMR

h_xchgrmr:
    mov al, opc
    and al, 1
    mov wf, al
    mov dx, offset m_xchg
    call PutMn
    call DoModrm
    call PutRM
    call PutComma
    jmp PutRegField

h_lea:
    call PeekByte
    jc h_unkrm
    mov cl, 6
    shr al, cl
    cmp al, 3
    je h_unkrm
    mov wf, 1
    mov dx, offset m_lea
    call PutMn
    call DoModrm
    call PutRegField
    call PutComma
    jmp PutRM

h_pushseg:
    mov dx, offset m_push
    jmp ps_common
h_popseg:
    mov dx, offset m_pop
ps_common:
    call PutMn
    mov al, opc
    mov cl, 3
    shr al, cl
    and al, 3
    mov bx, offset sregs
    jmp PutReg2

h_incdec:
    mov al, opc
    mov cl, 3
    shr al, cl
    and al, 3
    mov bx, offset m_ipp
    mov ah, 5
    call TabPtr
    call PutMn
    mov wf, 1
    mov al, opc
    and al, 7
    jmp PutRegN

h_jcc:
    mov al, opc
    sub al, 70h
    jmp jrel8
h_jcxz:
    mov al, 16
    jmp jrel8
h_loop:
    mov al, 17
jrel8:
    mov bx, offset jnames
    mov ah, 5
    call TabPtr
    call PutMn
    call GetByte
    cbw
    add ax, curip
    jmp PutHexWord

h_grp1:
    mov al, opc
    and al, 1
    mov wf, al
    inc al
    mov ptrsz, al
    call PeekByte
    jc h_unkrm
    mov cl, 3
    shr al, cl
    and al, 7
    mov bx, offset arith
    mov ah, 5
    call TabPtr
    call PutMn
    call DoModrm
    call PutRM
    call PutComma
    cmp opc, 83h
    jne g1_a
    call GetByte
    cbw
    jmp PutHexWord
g1_a:
    jmp PutImm

h_movrmr:
    mov dx, offset m_mov
    jmp DoRMR

h_movrmseg:
    call PeekByte
    jc h_unkrm
    mov cl, 3
    shr al, cl
    and al, 7
    cmp al, 3
    ja h_unkrm
    mov wf, 1
    mov dx, offset m_mov
    call PutMn
    call DoModrm
    call PutRM
    call PutComma
    mov bx, offset sregs
    mov al, rgf
    and al, 3
    jmp PutReg2

h_movsegrm:
    call PeekByte
    jc h_unkrm
    mov cl, 3
    shr al, cl
    and al, 7
    cmp al, 3
    ja h_unkrm
    cmp al, 1
    je h_unkrm
    mov wf, 1
    mov dx, offset m_mov
    call PutMn
    call DoModrm
    mov bx, offset sregs
    mov al, rgf
    and al, 3
    call PutReg2
    call PutComma
    jmp PutRM

h_movacc:
    mov al, opc
    and al, 1
    mov wf, al
    mov dx, offset m_mov
    call PutMn
    call GetWord
    mov tmpw, ax
    test opc, 2
    jnz ma1
    call PutAcc
    call PutComma
    mov ax, tmpw
    jmp PutMemAddr
ma1:
    mov ax, tmpw
    call PutMemAddr
    call PutComma
    jmp PutAcc

h_movri:
    mov al, opc
    mov wf, 0
    cmp al, 0B8h
    jb mr1
    mov wf, 1
mr1:
    and al, 7
    mov rgf, al
    mov dx, offset m_mov
    call PutMn
    call PutRegField
    call PutComma
    jmp PutImm

h_movrmimm:
    call PeekByte
    jc h_unkrm
    and al, 38h
    jnz h_unkrm
    mov al, opc
    and al, 1
    mov wf, al
    inc al
    mov ptrsz, al
    mov dx, offset m_mov
    call PutMn
    call DoModrm
    call PutRM
    call PutComma
    jmp PutImm

h_poprm:
    call PeekByte
    jc h_unkrm
    and al, 38h
    jnz h_unkrm
    mov wf, 1
    mov ptrsz, 2
    mov dx, offset m_pop
    call PutMn
    call DoModrm
    jmp PutRM

h_nop:
    mov dx, offset m_nop
    jmp PutStr

h_xchgax:
    mov wf, 1
    mov al, opc
    and al, 7
    mov rgf, al
    mov dx, offset m_xchg
    call PutMn
    call PutAcc
    call PutComma
    mov al, rgf
    jmp PutRegN

h_cbwcwd:
    mov dx, offset m_cbw
    cmp opc, 99h
    jne cw1
    mov dx, offset m_cwd
cw1:
    jmp PutStr

h_wait:
    mov dx, offset m_wait
    jmp PutStr

h_pushfpopf:
    mov dx, offset m_pushf
    cmp opc, 9Dh
    jne pf1
    mov dx, offset m_popf
pf1:
    jmp PutStr

h_sahflahf:
    mov dx, offset m_sahf
    cmp opc, 9Fh
    jne sf1
    mov dx, offset m_lahf
sf1:
    jmp PutStr

h_strs:
    mov al, opc
    and al, 3
    mov bx, offset strs1
    mov ah, 6
    call TabPtr
    jmp PutStr

h_testacc:
    mov al, opc
    and al, 1
    mov wf, al
    mov dx, offset m_test
    call PutMn
    call PutAcc
    call PutComma
    jmp PutImm

h_strs2:
    mov al, opc
    sub al, 0AAh
    mov bx, offset strs2
    mov ah, 6
    call TabPtr
    jmp PutStr

h_les:
    mov dx, offset m_les
    jmp les1
h_lds:
    mov dx, offset m_lds
les1:
    call PeekByte
    jc h_unkrm
    mov cl, 6
    shr al, cl
    cmp al, 3
    je h_unkrm
    mov wf, 1
    mov ptrsz, 3
    call PutMn
    call DoModrm
    call PutRegField
    call PutComma
    jmp PutRM

h_ret:
    mov dx, offset m_ret
    jmp PutStr
h_retf:
    mov dx, offset m_retf
    jmp PutStr
h_retimm:
    mov dx, offset m_ret
    jmp ri1
h_retfimm:
    mov dx, offset m_retf
ri1:
    call PutMn
    call GetWord
    jmp PutHexWord

h_int3:
    mov dx, offset m_int
    call PutMn
    mov al, '3'
    jmp PutChar
h_int:
    mov dx, offset m_int
    call PutMn
    call GetByte
    jmp PutHexByte

h_into:
    mov dx, offset m_into
    jmp PutStr
h_iret:
    mov dx, offset m_iret
    jmp PutStr

h_shift:
    mov al, opc
    and al, 1
    mov wf, al
    inc al
    mov ptrsz, al
    call PeekByte
    jc h_unkrm
    mov cl, 3
    shr al, cl
    and al, 7
    mov bx, offset shifts
    mov ah, 4
    call TabPtr
    call PutMn
    call DoModrm
    call PutRM
    call PutComma
    cmp opc, 0D2h
    jae sh1
    mov al, '1'
    jmp PutChar
sh1:
    mov al, 'C'
    call PutChar
    mov al, 'L'
    jmp PutChar

h_aamaad:
    mov dx, offset m_aam
    cmp opc, 0D5h
    jne aa1
    mov dx, offset m_aad
aa1:
    call PutMn
    call GetByte
    jmp PutHexByte

h_xlat:
    mov dx, offset m_xlat
    jmp PutStr

h_loopcc:
    mov dx, offset m_loopnz
    cmp opc, 0E1h
    jne lc1
    mov dx, offset m_loopz
lc1:
    call PutMn
    call GetByte
    cbw
    add ax, curip
    jmp PutHexWord

h_ioimm:
    mov al, opc
    and al, 1
    mov wf, al
    mov dx, offset m_in
    test opc, 2
    jz io1
    mov dx, offset m_out
io1:
    call PutMn
    test opc, 2
    jz io2
    call GetByte
    call PutHexByte
    call PutComma
    jmp PutAcc
io2:
    call PutAcc
    call PutComma
    call GetByte
    jmp PutHexByte

h_iodx:
    mov al, opc
    and al, 1
    mov wf, al
    mov dx, offset m_in
    test opc, 2
    jz io3
    mov dx, offset m_out
io3:
    call PutMn
    test opc, 2
    jz io4
    mov al, 'D'
    call PutChar
    mov al, 'X'
    call PutChar
    call PutComma
    jmp PutAcc
io4:
    call PutAcc
    call PutComma
    mov al, 'D'
    call PutChar
    mov al, 'X'
    jmp PutChar

h_hlt:
    mov dx, offset m_hlt
    jmp PutStr
h_cmc:
    mov dx, offset m_cmc
    jmp PutStr

h_flags:
    mov al, opc
    and al, 7
    mov bx, offset flags
    mov ah, 4
    call TabPtr
    jmp PutStr

h_calln:
    mov dx, offset m_call
    jmp rel16
h_jmpn:
    mov dx, offset m_jmp
rel16:
    call PutMn
    call GetWord
    add ax, curip
    jmp PutHexWord

h_jmps:
    mov dx, offset m_jmp
    call PutMn
    call GetByte
    cbw
    add ax, curip
    jmp PutHexWord

h_callfar:
    mov dx, offset m_call
    jmp far1
h_jmpfar:
    mov dx, offset m_jmp
far1:
    call PutMn
    call GetWord
    mov tmpw, ax
    call GetWord
    call PutHexWord
    mov al, ':'
    call PutChar
    mov ax, tmpw
    jmp PutHexWord

h_grp3:
    call PeekByte
    jc h_unkrm
    mov cl, 3
    shr al, cl
    and al, 7
    cmp al, 1
    je h_unkrm
    mov bx, offset g3names
    mov ah, 5
    call TabPtr
    mov al, opc
    and al, 1
    mov wf, al
    inc al
    mov ptrsz, al
    call PutMn
    call DoModrm
    call PutRM
    cmp rgf, 1
    ja g3x
    call PutComma
    jmp PutImm
g3x:
    ret

h_grpff:
    call PeekByte
    jc h_unkrm
    mov ah, al                
    mov cl, 3
    shr al, cl
    and al, 7
    cmp al, 2
    jb gf1
    cmp opc, 0FEh
    je h_unkrm
    cmp al, 7
    je h_unkrm
    cmp al, 3                  
    je gf_far
    cmp al, 5
    jne gf1
gf_far:
    mov al, ah
    and al, 0C0h              
    cmp al, 0C0h
    je h_unkrm
    mov al, ah
    mov cl, 3
    shr al, cl
    and al, 7
gf1:
    mov wf, 1
    mov ptrsz, 2
    cmp opc, 0FEh
    jne gf2
    mov wf, 0
    mov ptrsz, 1
gf2:
    cmp al, 3
    je gf3
    cmp al, 5
    jne gf4
gf3:
    mov ptrsz, 3
gf4:
    mov bx, offset m_ff
    mov ah, 5
    call TabPtr
    call PutMn
    call DoModrm
    jmp PutRM

end start