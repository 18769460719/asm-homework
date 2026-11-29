; main.asm —— 主模块：调用填表过程和打印过程
        EXTRN fill_table:FAR, print_table:FAR

STACK   SEGMENT PARA STACK 'STACK'
        DW 256 DUP (?)
STACK   ENDS

CODE    SEGMENT PARA PUBLIC 'CODE'
        ASSUME CS:CODE, SS:STACK

start:  CALL FAR PTR fill_table
        CALL FAR PTR print_table
        MOV AX, 4C00H
        INT 21H

CODE    ENDS
        END start
