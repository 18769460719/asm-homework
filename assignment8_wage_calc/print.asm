; print.asm —— 打印模块：把 table 段的 21 行数据按表格形式输出
        EXTRN tabbuf:BYTE, nrows:WORD
        PUBLIC print_table

DATA    SEGMENT PARA PUBLIC 'DATA'
buf     DB 16 DUP (' ')        ; 数字转换缓冲区
wd      DW 0                   ; 当前字段宽度
crlf    DB 0Dh, 0Ah, '$'
DATA    ENDS

TSEG    SEGMENT PARA PUBLIC 'TABLE'
TSEG    ENDS

CODE    SEGMENT PARA PUBLIC 'CODE'
        ASSUME CS:CODE, DS:DATA, ES:TSEG

; ------------------------------------------------------------------
; putc：输出 AL 中的一个字符
; ------------------------------------------------------------------
putc PROC NEAR
        PUSH AX
        PUSH DX
        MOV DL, AL
        MOV AH, 02H
        INT 21H
        POP DX
        POP AX
        RET
putc ENDP

; ------------------------------------------------------------------
; emit：DI 指向数字串首，BP = 位数，[wd] = 字段宽度
;       先补足空格，再输出数字
; ------------------------------------------------------------------
emit PROC NEAR
        PUSH AX
        PUSH CX
        PUSH SI
        MOV CX, [wd]
        SUB CX, BP
        JBE emit_digits
emit_sp:
        MOV AL, ' '
        CALL putc
        LOOP emit_sp
emit_digits:
        MOV CX, BP
        MOV SI, DI
emit_out:
        MOV AL, [SI]
        CALL putc
        INC SI
        LOOP emit_out
        POP SI
        POP CX
        POP AX
        RET
emit ENDP

; ------------------------------------------------------------------
; num16：AX = 数值，CX = 字段宽度
; ------------------------------------------------------------------
num16 PROC NEAR
        PUSH AX
        PUSH BX
        PUSH DX
        PUSH DI
        PUSH BP
        MOV [wd], CX
        MOV DI, OFFSET buf + 16
        XOR BP, BP
        MOV BX, 10
n16_loop:
        XOR DX, DX
        DIV BX
        ADD DL, '0'
        DEC DI
        MOV [DI], DL
        INC BP
        OR AX, AX
        JNZ n16_loop
        CALL emit
        POP BP
        POP DI
        POP DX
        POP BX
        POP AX
        RET
num16 ENDP

; ------------------------------------------------------------------
; num32：DX:AX = 数值（最大 5937000），CX = 字段宽度
;        先除以 10000 拆成高 3 位和低 4 位，避免 32 位除以 10 溢出
; ------------------------------------------------------------------
num32 PROC NEAR
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        PUSH SI
        PUSH DI
        PUSH BP
        MOV [wd], CX
        MOV DI, OFFSET buf + 16
        XOR BP, BP

        MOV CX, 10000
        DIV CX                  ; AX = 高位（≤593），DX = 低 4 位（<10000）
        MOV BX, AX              ; 高位值
        MOV SI, DX              ; 低位值
        OR BX, BX
        JZ n32_low_only

        ; 先放低位 4 位（固定补零），再放高位，保证输出顺序为 高位+低位
        MOV AX, SI
        MOV CX, 4
n32_lo4:
        XOR DX, DX
        MOV SI, 10
        DIV SI
        ADD DL, '0'
        DEC DI
        MOV [DI], DL
        INC BP
        DEC CX
        JNZ n32_lo4

n32_hi:
        MOV AX, BX
        XOR DX, DX
        MOV BX, 10
        DIV BX
        MOV BX, AX
        ADD DL, '0'
        DEC DI
        MOV [DI], DL
        INC BP
        OR BX, BX
        JNZ n32_hi
        JMP n32_done

n32_low_only:
        MOV AX, SI
        MOV BX, 10
n32_lo:
        XOR DX, DX
        DIV BX
        ADD DL, '0'
        DEC DI
        MOV [DI], DL
        INC BP
        OR AX, AX
        JNZ n32_lo

n32_done:
        CALL emit
        POP BP
        POP DI
        POP SI
        POP DX
        POP CX
        POP BX
        POP AX
        RET
num32 ENDP

; ------------------------------------------------------------------
; print_table：输出 21 行
; ------------------------------------------------------------------
print_table PROC FAR
        PUSH AX
        PUSH CX
        PUSH DX
        PUSH SI
        PUSH BP

        MOV AX, DATA
        MOV DS, AX
        MOV AX, TSEG
        MOV ES, AX

        LEA SI, tabbuf
        MOV BP, nrows

prow_loop:
        ; 年份 4 个字符
        MOV AL, ES:[SI]
        CALL putc
        MOV AL, ES:[SI+1]
        CALL putc
        MOV AL, ES:[SI+2]
        CALL putc
        MOV AL, ES:[SI+3]
        CALL putc

        ; 收入（dword），字段宽 14
        MOV AX, ES:[SI+5]
        MOV DX, ES:[SI+7]
        MOV CX, 14
        CALL num32

        ; 雇员数（word），字段宽 10
        MOV AX, ES:[SI+0Ah]
        MOV CX, 10
        CALL num16

        ; 人均收入（word），字段宽 9
        MOV AX, ES:[SI+0Dh]
        MOV CX, 9
        CALL num16

        MOV DL, 0Dh
        MOV AH, 02H
        INT 21H
        MOV DL, 0Ah
        MOV AH, 02H
        INT 21H

        ADD SI, 16
        DEC BP
        JNZ prow_loop

        POP BP
        POP SI
        POP DX
        POP CX
        POP AX
        RET
print_table ENDP

CODE    ENDS
        END

