elf 01 00 00 02 00 3E 00 78 00 40 00 00 00 00 00
    00 00 00 00 01 00 00 00 05 00 00 00
    00 00 40 00 00 00 00 00 00 00 40 00 00 00 00 00
    A6 00 00 00 00 00 00 00 00 10 00 00 00 00 00 00

write:
movi rax 01 00 00 00 00 00 00 00
movi rdi 01 00 00 00 00 00 00 00
movi rsi :message
movi rdx 0E 00 00 00 00 00 00 00
sys

exit:
movi rax 3C 00 00 00 00 00 00 00
xor rdi rdi
sys

message:
db "Hello, World!" 0A
