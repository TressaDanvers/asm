entry:
jmp :test-setup

test-compare:
movi esi :test-report
store &rsi eax
movi esi :test-expected-end
load ecx &rsi
movi esi :test-expected
sub ecx esi
movi edi :test-output-end
load eax &rdi
movi edi :test-output
add edi ebx
sub eax edi
cmp eax ecx
jne :test-mismatch
test-compare-byte:
or ecx ecx
je :test-compared
loadb eax &rsi
loadb ebx &rdi
cmp eax ebx
jne :test-mismatch
add esi edx
add edi edx
sub ecx edx
jmp :test-compare-byte
test-mismatch:
movi esi :test-report
load ebx &rsi
movi esi :test-subheading
call :err
movi esi :test-case-failed
storeb &rsi dl
test-compared:
ret

test-count-failure:
movi esi :test-case-failed
loadb eax &rsi
or eax eax
je :test-failure-counted
xor eax eax
storeb &rsi al
movi esi :test-failure-count
load eax &rsi
add eax edx
store &rsi eax
test-failure-counted:
ret

test-skip-string:
loadb eax &rsi
add esi edx
or eax eax
jne :test-skip-string
ret

test-copy-string:
loadb eax &rsi
or eax eax
je :test-copied
storeb &rdi al
add esi edx
add edi edx
jmp :test-copy-string

test-copy-bytes:
or ecx ecx
je :test-copied
loadb eax &rsi
storeb &rdi al
add esi edx
add edi edx
sub ecx edx
jmp :test-copy-bytes
test-copied:
ret

test-expected-end:
db 00 00 00 00
test-output-end:
db 00 00 00 00
test-report:
db 00 00 00 00
test-case-failed:
db 00
test-source:
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
test-expected:
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
test-output:
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
db "................................................................"
test-output-limit:

test-setup:
xor eax eax
xor ecx ecx
xor edx edx
xor ebx ebx
xor ebp ebp
xor esi esi
xor edi edi
