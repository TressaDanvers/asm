| width |                            prefix |                                                                             registers |
|-------|-----------------------------------|---------------------------------------------------------------------------------------|
|    64 |                                48 |                         rax rcx rdx rbx rsp rbp rsi rdi r8 r9 r10 r11 r12 r13 r14 r15 |
|    32 |                              none |                 eax ecx edx ebx esp ebp esi edi r8d r9d r10d r11d r12d r13d r14d r15d |
|    16 |                                66 |                         ax cx dx bx sp bp si di r8w r9w r10w r11w r12w r13w r14w r15w |
|     8 | 40 for spl bpl sil dil, else none |                     al cl dl bl spl bpl sil dil r8b r9b r10b r11b r12b r13b r14b r15b |
| float |                              none | xmm0 xmm1 xmm2 xmm3 xmm4 xmm5 xmm6 xmm7 xmm8 xmm9 xmm10 xmm11 xmm12 xmm13 xmm14 xmm15 |

|                 register | number |
|--------------------------|--------|
|       rax eax ax al xmm0 |      0 |
|       rcx ecx cx cl xmm1 |      1 |
|       rdx edx dx dl xmm2 |      2 |
|       rbx ebx bx bl xmm3 |      3 |
|      rsp esp sp spl xmm4 |      4 |
|      rbp ebp bp bpl xmm5 |      5 |
|      rsi esi si sil xmm6 |      6 |
|      rdi edi di dil xmm7 |      7 |
|      r8 r8d r8w r8b xmm8 |      8 |
|      r9 r9d r9w r9b xmm9 |      9 |
| r10 r10d r10w r10b xmm10 |     10 |
| r11 r11d r11w r11b xmm11 |     11 |
| r12 r12d r12w r12b xmm12 |     12 |
| r13 r13d r13w r13b xmm13 |     13 |
| r14 r14d r14w r14b xmm14 |     14 |
| r15 r15d r15w r15b xmm15 |     15 |

|                  REX for a register 8 to 15 | value |
|---------------------------------------------|-------|
|                                  fixed bits |    40 |
|             added where the encoding has 48 |     8 |
|      added for the register multiplied by 8 |     4 |
| added for the other register, base included |     1 |

|      register 8 to 15 |                                                                rule |
|-----------------------|---------------------------------------------------------------------|
| number in an encoding |                                                          number - 8 |
|          REX position | in place of 40 or 48, else after 66, F2 or F3 and before the opcode |

|    operand |                                 form | size in bytes |
|------------|--------------------------------------|---------------|
|        reg |                        register name |             0 |
|       &reg |         64-bit register name after & |             0 |
|  &reg+imm8 |                &reg, +, 2 hex digits |             1 |
| &reg+imm32 | &reg, +, 8 hex digits, little endian |             4 |
|       imm8 |                            hex bytes |             1 |
|      imm16 |             hex bytes, little endian |             2 |
|      imm32 |             hex bytes, little endian |             4 |
|      imm64 |             hex bytes, little endian |             8 |
|      rel32 |             hex bytes, little endian |             4 |
|     :label |                     name (rasm only) |             4 |

|                                          base |      modrm | extra bytes |
|-----------------------------------------------|------------|-------------|
| rax rcx rdx rbx rsi rdi r8 r9 r10 r11 r14 r15 | 00 reg*8+n |        none |
|                                       rsp r12 | 00 reg*8+4 |          24 |
|                                       rbp r13 | 40 reg*8+5 |          00 |

| mnemonic |          operands |     widths |                encoding |
|----------|-------------------|------------|-------------------------|
|       db | bytes and strings |            |        bytes as written |
|      ret |                   |            |                      C3 |
|      sys |                   |            |                   0F 05 |
|     push |               reg |         64 |                    50+n |
|      pop |               reg |         64 |                    58+n |
|     call |             rel32 |            |                E8 rel32 |
|      jmp |             rel32 |            |     EB rel8 or E9 rel32 |
|      jmp |               reg |         64 |                 FF E0+n |
|      jmp |              &reg |         64 |                 FF 20+n |
|      not |               reg | 64 32 16 8 |          prefix F7 D0+n |
|      mul |               reg | 64 32 16 8 |          prefix F7 E0+n |
|     imul |               reg | 64 32 16 8 |          prefix F7 E8+n |
|      div |               reg | 64 32 16 8 |          prefix F7 F0+n |
|     idiv |               reg | 64 32 16 8 |          prefix F7 F8+n |
|      shl |          reg imm8 | 64 32 16 8 |     prefix C1 E0+n imm8 |
|      shr |          reg imm8 | 64 32 16 8 |     prefix C1 E8+n imm8 |
|      sar |          reg imm8 | 64 32 16 8 |     prefix C1 F8+n imm8 |
|     movi |           reg imm | 64 32 16 8 |                see movi |
|     cmpi |           reg imm | 64 32 16 8 |                see cmpi |
|     addi |           reg imm | 64 32 16 8 |                see addi |
|      ori |           reg imm | 64 32 16 8 |                see addi |
|     andi |           reg imm | 64 32 16 8 |                see addi |
|     subi |           reg imm | 64 32 16 8 |                see addi |
|     xori |           reg imm | 64 32 16 8 |                see addi |
|      mov |           reg reg | 64 32 16 8 |  prefix 89 C0+src*8+dst |
|      add |           reg reg | 64 32 16 8 |  prefix 01 C0+src*8+dst |
|      sub |           reg reg | 64 32 16 8 |  prefix 29 C0+src*8+dst |
|      and |           reg reg | 64 32 16 8 |  prefix 21 C0+src*8+dst |
|       or |           reg reg | 64 32 16 8 |  prefix 09 C0+src*8+dst |
|      xor |           reg reg | 64 32 16 8 |  prefix 31 C0+src*8+dst |
|      cmp |           reg reg | 64 32 16 8 |  prefix 39 C0+src*8+dst |
|     load |          reg &reg | 64 32 16 8 |    prefix 8B dst*8+base |
|    loadb |          reg &reg |   64 32 16 | prefix 0F B6 dst*8+base |
|    store |          &reg reg | 64 32 16 8 |    prefix 89 src*8+base |
|   storeb |          &reg reg |          8 |           88 src*8+base |

|                   mnemonic |  8-bit change |
|----------------------------|---------------|
| mov add sub and or xor cmp |    opcode − 1 |
|                 load store |    opcode − 1 |
|      not mul imul div idiv | F7 becomes F6 |
|                shl shr sar | C1 becomes C0 |

|                      movi width | imm size |         encoding |
|---------------------------------|----------|------------------|
|            64, value below 2^32 |        8 |       B8+n imm32 |
| 64, value sign-extended from 32 |        8 | 48 C7 C0+n imm32 |
|                       64, other |        8 |    48 B8+n imm64 |
|                              32 |        4 |       B8+n imm32 |
|                              16 |        2 |    66 B8+n imm16 |
|                               8 |        1 |        B0+n imm8 |

| cmpi width | imm size |                             encoding |
|------------|----------|--------------------------------------|
|         64 |        4 | 48 83 F8+n imm8, or 48 81 F8+n imm32 |
|         32 |        4 |       83 F8+n imm8, or 81 F8+n imm32 |
|         16 |        2 | 66 83 F8+n imm8, or 66 81 F8+n imm16 |
|          8 |        1 |                         80 F8+n imm8 |

| mnemonic | group byte |
|----------|------------|
|     addi |         C0 |
|      ori |         C8 |
|     andi |         E0 |
|     subi |         E8 |
|     xori |         F0 |

| width | imm size |            encoding |
|-------|----------|---------------------|
|    64 |        4 | 48 81 group+n imm32 |
|    32 |        4 |    81 group+n imm32 |
|    16 |        2 | 66 81 group+n imm16 |
|     8 |        1 |     80 group+n imm8 |

| mnemonic |                 condition |        long |   short |
|----------|---------------------------|-------------|---------|
|       je |                     equal | 0F 84 rel32 | 74 rel8 |
|      jne |                 not equal | 0F 85 rel32 | 75 rel8 |
|       jl |               signed less | 0F 8C rel32 | 7C rel8 |
|      jge |   signed greater or equal | 0F 8D rel32 | 7D rel8 |
|      jle |      signed less or equal | 0F 8E rel32 | 7E rel8 |
|       jg |            signed greater | 0F 8F rel32 | 7F rel8 |
|       jb |             unsigned less | 0F 82 rel32 | 72 rel8 |
|      jae | unsigned greater or equal | 0F 83 rel32 | 73 rel8 |
|      jbe |    unsigned less or equal | 0F 86 rel32 | 76 rel8 |
|       ja |          unsigned greater | 0F 87 rel32 | 77 rel8 |

| mnemonic |  operands |              encoding |
|----------|-----------|-----------------------|
|     movf |   xmm xmm | F3 0F 10 C0+dst*8+src |
|     addf |   xmm xmm | F3 0F 58 C0+dst*8+src |
|     subf |   xmm xmm | F3 0F 5C C0+dst*8+src |
|     mulf |   xmm xmm | F3 0F 59 C0+dst*8+src |
|     divf |   xmm xmm | F3 0F 5E C0+dst*8+src |
|     movd |   xmm xmm | F2 0F 10 C0+dst*8+src |
|     addd |   xmm xmm | F2 0F 58 C0+dst*8+src |
|     subd |   xmm xmm | F2 0F 5C C0+dst*8+src |
|     muld |   xmm xmm | F2 0F 59 C0+dst*8+src |
|     divd |   xmm xmm | F2 0F 5E C0+dst*8+src |
|     cmpf |   xmm xmm |    0F 2E C0+dst*8+src |
|     cmpd |   xmm xmm | 66 0F 2E C0+dst*8+src |
|   convdf |   xmm xmm | F2 0F 5A C0+dst*8+src |
|   convdi | reg32 xmm | F2 0F 2C C0+dst*8+src |
|   convfd |   xmm xmm | F3 0F 5A C0+dst*8+src |
|   convfi | reg32 xmm | F3 0F 2C C0+dst*8+src |
|   convid | xmm reg32 | F2 0F 2A C0+dst*8+src |
|   convif | xmm reg32 | F3 0F 2A C0+dst*8+src |
|    loadf |  xmm &reg |   F3 0F 10 dst*8+base |
|   storef |  &reg xmm |   F3 0F 11 src*8+base |
|    loadd |  xmm &reg |   F2 0F 10 dst*8+base |
|   stored |  &reg xmm |   F2 0F 11 src*8+base |
|    sqrtf |   xmm xmm | F3 0F 51 C0+dst*8+src |
|    sqrtd |   xmm xmm | F2 0F 51 C0+dst*8+src |
|     minf |   xmm xmm | F3 0F 5D C0+dst*8+src |
|     mind |   xmm xmm | F2 0F 5D C0+dst*8+src |
|     maxf |   xmm xmm | F3 0F 5F C0+dst*8+src |
|     maxd |   xmm xmm | F2 0F 5F C0+dst*8+src |
|     andf |   xmm xmm |    0F 54 C0+dst*8+src |
|     andd |   xmm xmm | 66 0F 54 C0+dst*8+src |
|     xorf |   xmm xmm |    0F 57 C0+dst*8+src |
|     xord |   xmm xmm | 66 0F 57 C0+dst*8+src |

|                                          base | with &reg+imm8 | with &reg+imm32 | extra bytes |
|-----------------------------------------------|----------------|-----------------|-------------|
| rax rcx rdx rbx rsi rdi r8 r9 r10 r11 r14 r15 |     40 reg*8+n |      80 reg*8+n |        disp |
|                                       rsp r12 |     40 reg*8+4 |      80 reg*8+4 |     24 disp |
|                                       rbp r13 |     40 reg*8+5 |      80 reg*8+5 |        disp |
