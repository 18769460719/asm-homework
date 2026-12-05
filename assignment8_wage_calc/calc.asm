; calc.asm —— 计算模块：把 data 段的数据写入 table 段，并算出人均收入
        EXTRN years:BYTE, incomes:DWORD, employees:WORD, nrows:WORD, tabbuf:BYTE
        PUBLIC fill_table

DATA    SEGMENT PARA PUBLIC 'DATA'
DATA    ENDS

TSEG    SEGMENT PARA PUBLIC 'TABLE'
TSEG    ENDS

CODE    SEGMENT PARA PUBLIC 'CODE'
        ASSUME CS:CODE, DS:DATA, ES:TSEG

; ------------------------------------------------------------------
; fill_table：逐行填表
;   行内布局（16 字节）：
;     0-3  年份（4 个 ASCII 字符）
;     4    空格
;     5-8  收入（dword）
;     9    空格
;     A-B  雇员数（word）
;     C    空格
;     D-E  人均收入（word，取整）
;     F    空格
; ------------------------------------------------------------------
fill_table PROC FAR
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        PUSH SI
        PUSH DI
        PUSH BP

        MOV AX, DATA
        MOV DS, AX
        MOV AX, TSEG
        MOV ES, AX

        LEA SI, years
        LEA BX, incomes
        LEA BP, employees
        LEA DI, tabbuf
        MOV CX, nrows

row_loop:
        ; ---- 年份 4 字节 ----
        MOV AL, [SI]
        MOV ES:[DI], AL
        MOV AL, [SI+1]
        MOV ES:[DI+1], AL
        MOV AL, [SI+2]
        MOV ES:[DI+2], AL
        MOV AL, [SI+3]
        MOV ES:[DI+3], AL

        ; ---- 收入 dword ----
        MOV AX, [BX]
        MOV ES:[DI+5], AX
        MOV AX, [BX+2]
        MOV ES:[DI+7], AX

        ; ---- 雇员数 word ----
        MOV AX, DS:[BP]
        MOV ES:[DI+0Ah], AX

        ; ---- 人均收入 = 收入 / 雇员数，取整 ----
        ; 被除数在 DX:AX，除数在 DS:[BP]
        MOV DX, [BX+2]
        MOV AX, [BX]
        DIV WORD PTR DS:[BP]
        MOV ES:[DI+0Dh], AX

        ADD SI, 4
        ADD BX, 4
        ADD BP, 2
        ADD DI, 16
        DEC CX
        JNZ row_loop

        POP BP
        POP DI
        POP SI
        POP DX
        POP CX
        POP BX
        POP AX
        RET
fill_table ENDP

CODE    ENDS
        END
