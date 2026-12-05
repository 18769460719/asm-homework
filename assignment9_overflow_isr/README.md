# 作业 9：重写溢出中断服务程序（INT 4 / INTO）

## 一、题目要求

1. 了解标志寄存器；
2. 了解中断服务程序的调用过程、中断号和中断向量在实模式下的对应关系；
3. 了解重写中断服务程序的基本流程；
4. 理解 CF（无符号进位/借位）和 OF（有符号溢出）的区别，OF=1 表示有符号运算结果错误；
5. 分析“除零中断”和“溢出中断”在硬件层、操作系统层、语言层分别是怎样处理的；
6. 了解 C 语言对溢出的处理方式及其风险。

编程要求：

1. C 语言中用内联汇编解决溢出报错；
2. 不用 `JO` / `JNO` 逻辑；
3. 重写 `INTO`（4 号中断）的中断服务程序（原来的 4 号中断服务程序没有实际内容，见题目截图里的 `0070:0008 FE38 ... IRET`）。

## 二、运行环境与编译

| 项目 | 说明 |
| --- | --- |
| 操作系统环境 | DOSBox 0.74 |
| C 编译器 | Turbo C 2.0（`TCC.EXE`） |
| 汇编器 | Turbo Assembler 4.1（TC 的内联汇编需要它把生成的 `.ASM` 再汇编一遍） |
| 编译命令 | `tcc -ms -Ic:\include -Lc:\lib ovf.c` |
| 运行 | `ovf` |

程序是 16 位 DOS 实模式程序（small 模式）。

## 三、文件说明

| 文件 | 说明 |
| --- | --- |
| `ovf.c` | 源程序：主程序 + 自己写的 INT 4 中断服务程序（内联汇编） |
| `bin/OVF.EXE` | 编译好的可执行文件 |
| `docs/run.png` | 运行结果截图 |
| `docs/ovf_tc.asm` | Turbo C 把内联汇编展开后的汇编源（`tcc -S` 生成） |
| `docs/ovf.lst` | TASM 汇编清单，里面有 `into` 的机器码 `CE` |
| `verification.txt` | 编译、运行、断点检查记录 |

## 四、程序流程

```
main()
 ├─ 取原 INT 4 向量：oldvect = getvect(4)
 ├─ 换成自己的处理程序：setvect(4, handler)
 ├─ 打印原向量、新向量、IVT[4] 的内容、原处理程序的前几个字节
 ├─ 内联汇编（必须连续，中间不能插 printf）：
 │     mov ax, 30000
 │     add ax, 30000     ; 30000+30000=60000，超出 32767，OF=1
 │     mov result, ax
 │     pushf
 │     pop  ax
 │     mov  flags, ax
 │     into              ; OF=1 时硬件产生 4 号中断
 ├─ 中断服务程序 handler()：
 │     打印 “[INT 4] overflow caught by my handler”
 │     IRET 返回（Turbo C 的 interrupt 函数会自动生成 IRET 并恢复寄存器）
 ├─ 打印结果、FLAGS（CF/OF/SF/ZF）
 ├─ 恢复原中断向量：setvect(4, oldvect)
 └─ 等待按键退出
```

## 五、关键概念与结论

### 1. 标志寄存器：CF 和 OF 不是一回事

`30000 + 30000 = 60000`：

- 按**无符号**看：60000 没超过 65535，**没有进位，CF = 0**；
- 按**有符号**看：60000 超过 32767，结果变成 `60000 - 65536 = -5536`，**OF = 1**。

实测 `FLAGS = 0x7A86`：

| 位 | 名称 | 值 | 含义 |
| --- | --- | --- | --- |
| bit 0 | CF | 0 | 无符号没有进位 |
| bit 11 | OF | 1 | 有符号溢出 |
| bit 7 | SF | 1 | 结果为负（-5536） |
| bit 6 | ZF | 0 | 结果不为 0 |

这正说明“一次加法会同时给出 CF 和 OF 两套结论”，判断有符号是否溢出要看 OF，不能看 CF。

### 2. 实模式中断向量表

实模式下，中断号 n 的入口地址存在内存 `0000:(n*4)` 处，连续 4 个字节：

```
低 2 字节 = 偏移 IP，高 2 字节 = 段 CS
```

所以 `INT 4` 的向量在 `0000:0010`（4*4 = 10H）。程序里用 `MK_FP(0x0000, 0x0010)` 读出来，和 `getvect(4)` 的结果对照，两者一致：

```
IVT[4] 0000:0010 -> 01A2:01FA
new INT 4 vector : 01A2:01FA
```

原来的 4 号中断入口是 `0070:0006`，程序读出的前 4 个字节是 `FE 38 2C 00`，对应题目截图里的

```
0070:0008  FE38      ???        [BX+SI]
0070:000A  2C00      SUB        AL,00
0070:000C  CF        IRET
```

也就是说，原来的处理程序只是几条没有意义的指令加一条 `IRET`，并没有真正处理溢出——**这正是本题要重写它的原因**。

### 3. 重写中断服务程序的基本流程

1. 保存旧向量（`getvect`，或直接读 IVT）；
2. 把自己的处理程序地址写进向量表（`setvect`，或直接写 `0000:0010`）；
3. 触发中断，让自己的处理程序运行；
4. 处理程序结束用 `IRET` 返回（`interrupt` 类型的函数由编译器负责保存/恢复寄存器并生成 `IRET`）；
5. 程序结束前恢复旧向量，避免影响后续程序。

### 4. 为什么不用 JO / JNO

`JO` 是按 OF 跳转，属于“先判断再处理”，中断根本没有发生。

本题用 `INTO` 指令：只有 OF=1 时才产生 4 号中断，OF=0 时相当于空操作。**判断交给硬件做**，C 代码里不出现任何条件跳转，符合“不用 JO/JNO”的要求。

`INTO` 的机器码是 `CE`（`docs/ovf.lst` 里可以看到 `00EC CE into`）；它和 `INT 4`（机器码 `CD 04`）进入的是同一个中断向量，区别是 `INTO` 带 OF 判断。

### 5. 一个实际踩到的坑：add 和 into 之间不能插 printf

第一版程序写成：

```c
c = a + b;          /* 编译成 add，OF=1 */
printf("...");      /* 这条语句内部的运算会把 OF 清 0 */
asm into            /* 此时 OF 已经是 0，中断不触发 */
```

结果运行显示 `handler did NOT run!`。

原因是 **`printf`/`cprintf` 内部也要做加减和比较，会改写标志寄存器**。所以必须把 `add` 和 `into` 放在连续的几条内联汇编里，中间不能插入任何 C 语句。

改成连续汇编后，INTO 正常触发，处理程序打印提示并返回。

### 6. 除零中断与溢出中断：硬件层 / 操作系统层 / 语言层

| 层次 | 除零（INT 0，除法错） | 溢出（OF=1 / INTO，INT 4） |
| --- | --- | --- |
| 硬件层 | `DIV`/`IDIV` 发现除数为 0 或商超出范围，产生 0 号中断；CPU 把 FLAGS、CS、IP 压栈，转到 IVT[0] | 算术指令按结果置 OF；`INTO` 在 OF=1 时产生 4 号中断，同样压栈 FLAGS/CS/IP 后转 IVT[4] |
| 操作系统层 | DOS 默认的 INT 0 处理程序打印 `Divide overflow` 并终止程序；Linux 把它转成 `SIGFPE` 信号；Windows 结构化异常为 `EXCEPTION_INT_DIVIDE_BY_ZERO` | DOS 的 INT 4 只是一个空的 `IRET` 桩（本题见到的就是），等于不处理；Linux 下 `INTO` 一般触发 `SIGSEGV`；Windows 为 `EXCEPTION_INTEGER_OVERFLOW` |
| 语言层 | C 的除零是未定义行为（通常直接崩）；Java 抛 `ArithmeticException`；Python 抛 `ZeroDivisionError` | C 的有符号溢出是未定义行为，不报错、直接回绕；Java 溢出静默回绕；Python 整数是任意精度，不会溢出；C# 的 `checked` 块会抛 `OverflowException` |

要点：

- **硬件只负责“置标志、发中断”**，怎么处理由中断服务程序决定；
- DOS 对溢出基本不处理（空的 INT 4），所以溢出在 DOS 下是“静默”的；
- 高级语言为了性能，多数不检查溢出；C 更是把有符号溢出定义为未定义行为。

### 7. C 语言对溢出的处理及风险

C 标准规定**有符号整数溢出是未定义行为（UB）**，编译器可以假设“不会溢出”，从而：

- 直接回绕成错误的值（本程序里 60000 变成 -5536）；
- 优化时把“溢出检查”整段删掉（例如 `if (a + b < a)` 这种检查可能被优化掉）；
- 不同编译器、不同优化级别结果不一致，调试困难。

所以工程上要么用无符号数并自己检查，要么用编译器内建函数（如 GCC 的 `__builtin_add_overflow`），要么像本程序这样用 `INTO` + 自定义中断处理把错误“显式化”。

## 六、运行结果

```
INT 4 (INTO) handler demo
====================================
old INT 4 vector : 0070:0006
new INT 4 vector : 01A2:01FA
IVT[4] 0000:0010 -> 01A2:01FA
old handler bytes: FE 38 2C 00

compute 30000 + 30000 (signed 16-bit), then INTO:

[INT 4] overflow caught by my handler (OF was 1)
  result = -5536  (0xEA60)
  FLAGS  = 0x7A86  CF=0  OF=1  SF=1  ZF=0
back in main: handler returned, result still -5536

old vector restored. press any key...
```

截图见 `docs/run.png`。

结果说明：

- 加法把 OF 置 1，CF 仍为 0（无符号没进位）；
- `INTO` 触发 4 号中断，进入自己写的处理程序；
- 处理程序打印提示后 `IRET` 返回，主程序继续执行；
- 最后恢复原来的中断向量。

## 七、踩坑记录

1. **Turbo C 2.0 的内联汇编要调用 TASM**：第一次编译报 `Unable to execute command 'tasm.exe'`，把 TASM 4.1 放进 TC 目录后才通过。
2. **源码必须用 CRLF 换行**：用 LF 换行的 `.c` 文件，TC 2.0 汇编出来是空目标文件，链接时报 `Undefined symbol '_main' in module C0S`，换成 CRLF 后正常。
3. **add 和 into 之间不能插入 C 语句**：`printf`/`cprintf` 会改标志位，导致 OF 被清零、INTO 不触发。
4. **中断处理程序里不要调用 DOS 的 21h 中断**：本程序用 `cprintf` 直接写显示缓冲区，避免重入 DOS。
5. **记得恢复中断向量**：程序退出前 `setvect(4, oldvect)`，否则会影响后续运行的程序。
