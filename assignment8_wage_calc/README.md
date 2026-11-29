# 第八次作业：工资计算

## 一、题目要求

某公司 1975—1995 年的收入（千美元）和雇员人数如下表，要求：

1. 将 data 段中的数据写入 table 段，并计算每年的人均收入（取整），结果一并填入 table 段；
2. 将 table 段的数据打印出来，格式参照题目给出的截图；
3. 用多个源程序实现，注意各模块之间相互引用的声明问题；
4. 注意数据类型问题；
5. 注意除法溢出问题。

## 二、运行环境

- 汇编：MASM 5.0（`masm.exe`）
- 链接：LINK 3.60（`link.exe`）
- 运行：DOSBox 0.74（16 位 DOS 环境）

## 三、文件说明

| 文件 | 作用 |
|---|---|
| `data.asm` | 数据模块：定义 21 个年份字符串、21 个收入（dword）、21 个雇员数（word），以及空的 table 段 |
| `calc.asm` | 计算模块：`fill_table` 远过程，把数据写入 table 段，并计算人均收入 |
| `print.asm` | 打印模块：`print_table` 远过程，把 table 段按表格形式输出；内含数字转 ASCII 的子程序 |
| `main.asm` | 主模块：建立堆栈，依次调用 `fill_table` 和 `print_table`，然后返回 DOS |
| `bin/CAL8.EXE` | 链接后生成的可执行文件 |
| `docs/run.png` | 运行结果截图（DOSBox 原生截图，640×400） |
| `docs/output.txt` | 程序输出的文本备份 |
| `verification.txt` | 21 组数据的核对记录和模块编译链接记录 |

## 四、模块划分与相互引用

```
data.asm     DATA 段：years / incomes / employees / nrows
             TSEG 段：tabbuf（21×16 字节）
                ↑ PUBLIC years, incomes, employees, nrows, tabbuf
calc.asm     EXTRN years:BYTE, incomes:DWORD, employees:WORD, nrows:WORD, tabbuf:BYTE
             fill_table（PUBLIC，FAR）
print.asm    EXTRN tabbuf:BYTE, nrows:WORD
             print_table（PUBLIC，FAR）
main.asm     EXTRN fill_table:FAR, print_table:FAR
```

几点说明：

- 数据符号在 `data.asm` 里用 `PUBLIC` 导出，其它模块用 `EXTRN` 声明，类型要和定义一致（`incomes:DWORD`、`employees:WORD`），否则链接时会报类型不匹配。
- `calc.asm` 和 `print.asm` 里都写了空的 `DATA SEGMENT ... DATA ENDS` 和 `TSEG SEGMENT ... TSEG ENDS`，只是为了能写 `ASSUME DS:DATA, ES:TSEG` 并用 `MOV AX, DATA` / `MOV AX, TSEG` 取段基址；同名同 class 的段由 LINK 合并成一个。
- 四个 `.obj` 链接顺序是 `main + data + calc + print`，入口是 `main.asm` 里的 `start`。

## 五、table 段的布局

每行 16 字节，和题目表格的列宽一致：

| 偏移 | 长度 | 内容 |
|---|---|---|
| 0—3 | 4 | 年份（4 个 ASCII 字符，如 `1975`） |
| 4 | 1 | 空格 |
| 5—8 | 4 | 收入（dword，二进制） |
| 9 | 1 | 空格 |
| A—B | 2 | 雇员数（word，二进制） |
| C | 1 | 空格 |
| D—E | 2 | 人均收入（word，二进制，取整） |
| F | 1 | 空格 |

所以每行 16 字节，`21 × 16 = 336` 字节。收入用 4 字节 dword 是因为 1995 年的 5,937,000 超过了 16 位；雇员数和人均收入都不超过 65535，用 word 就够。

## 六、人均收入的计算与除法溢出

`fill_table` 里的核心几行：

```asm
MOV DX, [BX+2]          ; 收入高 16 位
MOV AX, [BX]            ; 收入低 16 位
DIV WORD PTR DS:[BP]    ; DX:AX ÷ 雇员数
MOV ES:[DI+0Dh], AX     ; 商（取整）存回 table
```

- 被除数是 32 位的 `DX:AX`，除数是 16 位的雇员数，`DIV` 做完商在 AX、余数在 DX，正好实现“取整”。
- 除法溢出：`DIV` 要求商不超过 65535，否则触发 0 号中断。这里最大的人均收入是 1995 年的 333，远小于 65535，不会溢出。
- 但如果先把收入换算成美元（×1000）再除，1995 年就是 5,937,000,000 ÷ 17,800 = 333,539，超过 65535，`DIV` 会溢出。所以这里直接按“千美元”为单位计算，和题目输出一致。
- 如果确实需要更大的商，可以改用两次 16 位除法（先除高位、再用余数带低位），或者用 32 位商的写法；本例不需要。

## 七、数字转 ASCII 的处理

`print.asm` 里有两个子程序：

- `num16`：AX 中的 16 位数，反复除以 10 取余，得到各位数字，再按字段宽度补空格输出；
- `num32`：DX:AX 中的 32 位数。因为 32 位数直接除以 10 时，高 16 位可能大于 10，`DIV` 会溢出，所以先除以 10000：商是高位（≤593），余数是低 4 位（<10000）；低位固定输出 4 位（补零），高位不补零，拼起来就是完整的十进制数。

## 八、编译与运行

在 DOSBox 里进入本目录（`D:\huibian\myasm\asm-homework\assignment8_wage_calc`）：

```
masm data.asm;
masm calc.asm;
masm print.asm;
masm main.asm;
link main+data+calc+print,cal8.exe;
cal8
```

## 九、运行结果

```
1975            16         3        5
1976            22         7        3
1977           382         9       42
1978          1356        13      104
1979          2390        28       85
1980          8000        38      210
1981         16000       130      123
1982         24486       220      111
1983         50065       476      105
1984         97479       778      125
1985        140417      1001      140
1986        197514      1442      136
1987        345980      2258      153
1988        590827      2793      211
1989        803530      4037      199
1990       1183000      5635      209
1991       1843000      8226      224
1992       2759000     11542      239
1993       3753000     14430      260
1994       4649000     15257      304
1995       5937000     17800      333
```

和题目截图逐行一致。

## 十、踩过的坑

1. **变量名和段名不能重名**：一开始把 table 段起名 `TABLE`，变量又叫 `table`，MASM 报 `A2015: Symbol already different kind: TABLE`，因为 MASM 不区分大小写、段名和变量名共用一个符号表。把段名改成 `TSEG`、变量改成 `tabbuf` 后正常。
2. **`DIV` 的被除数在 DX:AX**：只写 `MOV AX, [BX]` 就除，DX 里还是上次的垃圾值，商和余数都会错；必须先 `MOV DX, [BX+2]`。
3. **打印顺序反了**：`num32` 一开始先转换高位、再转换低位，写入缓冲区是从后往前，结果输出成“低位+高位”（16000 打成 60001）；改成先放低位 4 位、再放高位才对。
4. **段间共享数据要 `ASSUME` + 显式取段基址**：`calc.asm`、`print.asm` 里都重新 `MOV AX, DATA / MOV DS, AX`、`MOV AX, TSEG / MOV ES, AX`，不能指望主模块设好的 DS 一直有效。
5. **BP 默认用 SS 寻址**：雇员数数组指针放在 BP 里，访问时要写 `DS:[BP]`，否则会去堆栈段找数据，读出来全是乱的。
