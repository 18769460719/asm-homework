/*
 * ovf.c —— 重写 INTO（4 号中断）的中断服务程序
 *
 * 作业题目 9：C 语言里用内联汇编触发并捕获溢出中断
 *   1. 用一个会溢出的加法让 OF=1（30000 + 30000，16 位有符号数）；
 *   2. 紧接着执行 INTO，由硬件判断 OF 并产生 4 号中断（不用 JO / JNO）；
 *   3. 自己写的 INT 4 服务程序接管，打印提示后 IRET 返回；
 *   4. 返回后主程序打印结果与 CF/OF 标志，再恢复原来的中断向量。
 *
 * 注意：add 和 into 之间不能插入任何会改标志位的代码（包括 printf），
 *       否则 OF 被清掉，INTO 就不会触发。
 *
 * 编译：tcc -ms -Ic:\include -Lc:\lib ovf.c
 */

#include <stdio.h>
#include <conio.h>
#include <dos.h>

int caught = 0;             /* 中断服务程序里置 1 */
unsigned flags = 0;         /* 加法执行后的标志寄存器 */
int result = 0;             /* 加法结果（按 16 位有符号解释） */

/*
 * INT 4 的中断服务程序。
 * 用 cprintf 直接写显示缓冲区，不走 DOS 的 21h 中断，
 * 避免在中断处理里重入 DOS。
 */
void interrupt far handler(void)
{
    caught = 1;
    cprintf("\r\n[INT 4] overflow caught by my handler (OF was 1)\r\n");
}

int main(void)
{
    void interrupt (*oldvect)(void);

    clrscr();
    cprintf("INT 4 (INTO) handler demo\r\n");
    cprintf("====================================\r\n");

    /* 保存原来的 4 号中断向量，换成自己的处理程序 */
    oldvect = getvect(4);
    setvect(4, handler);
    cprintf("old INT 4 vector : %Fp\r\n", oldvect);
    cprintf("new INT 4 vector : %Fp\r\n", handler);

    /* 实模式中断向量表：INT n 的入口在 0000:(n*4)，INT 4 就是 0000:0010 */
    {
        unsigned far *ivt4 = (unsigned far *)MK_FP(0x0000, 0x0010);
        unsigned char far *p = (unsigned char far *)oldvect;
        cprintf("IVT[4] 0000:0010 -> %04X:%04X\r\n", ivt4[1], ivt4[0]);
        cprintf("old handler bytes: %02X %02X %02X %02X\r\n",
                p[0], p[1], p[2], p[3]);
    }

    cprintf("\r\ncompute 30000 + 30000 (signed 16-bit), then INTO:\r\n");

    /* 这几条 asm 必须连续：中间不能插入会改标志位的 C 语句 */
    asm mov ax, 30000
    asm add ax, 30000
    asm mov result, ax
    asm pushf
    asm pop ax
    asm mov flags, ax
    asm into

    cprintf("  result = %d  (0x%04X)\r\n", result, result);
    cprintf("  FLAGS  = 0x%04X  CF=%d  OF=%d  SF=%d  ZF=%d\r\n",
            flags,
            (flags & 0x0001) ? 1 : 0,
            (flags & 0x0800) ? 1 : 0,
            (flags & 0x0080) ? 1 : 0,
            (flags & 0x0040) ? 1 : 0);

    if (caught)
        cprintf("back in main: handler returned, result still %d\r\n", result);
    else
        cprintf("back in main: handler did NOT run!\r\n");

    /* 恢复原来的中断向量，养成好习惯 */
    setvect(4, oldvect);
    cprintf("\r\nold vector restored. press any key...\r\n");
    getch();
    return 0;
}
