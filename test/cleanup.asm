test-exit:
movi edx 01 00 00 00
movi esi :test-failure-count
load ebx &rsi
or ebx ebx
je :test-exit-pass
cmpi ebx 01 00 00 00
je :test-exit-single
movi edi :test-failure-digits
movi esi :err-powers
test-exit-digit:
load ecx &rsi
or ecx ecx
je :test-exit-trim
movi eax 30 00 00 00
test-exit-subtract:
cmp ebx ecx
jl :test-exit-store
sub ebx ecx
add eax edx
jmp :test-exit-subtract
test-exit-store:
storeb &rdi al
add edi edx
movi eax 04 00 00 00
add esi eax
jmp :test-exit-digit
test-exit-trim:
movi ebx :test-failure-digits
test-exit-trim-zero:
loadb eax &rbx
cmpi eax 30 00 00 00
jne :test-exit-fail
add ebx edx
jmp :test-exit-trim-zero
test-exit-single:
movi ebx :test-exit-single-failure
test-exit-fail:
mov rdx rbx
movi ebx :test-subheading
xor esi esi
call :err-fatal
test-exit-pass:
movi esi :test-subheading
movi ebx :test-exit-passed
call :pass
xor esi esi
jmp :exit

test-failure-count:
db 00 00 00 00

err-powers:
db 00 CA 9A 3B 00 E1 F5 05 80 96 98 00 40 42 0F 00
db A0 86 01 00 10 27 00 00 E8 03 00 00 64 00 00 00
db 0A 00 00 00 01 00 00 00 00 00 00 00

test-failure-digits:
db 00 00 00 00 00 00 00 00 00 00
db " tests failed" 00

test-subheading:
db "test: " 00

test-exit-single-failure:
db "1 test failed" 00

test-exit-passed:
db "all tests passed" 00
