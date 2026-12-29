exit:
push rsi
mov rsi rsp
call :ExitProcess

standard-stream:
push rbx
push rsi
xor ebx ebx
subi rbx 0a 00 00 00
sub rbx rsi
push rbx
mov rsi rsp
call :GetStdHandle
addi rsp 08 00 00 00
pop rsi
pop rbx
ret

open-for-reading:
push rbx
push rsi
xor ebx ebx
push rbx
movi ebx 80 00 00 00
push rbx
movi ebx 03 00 00 00
push rbx
xor ebx ebx
push rbx
movi ebx 01 00 00 00
push rbx
movi ebx 00 00 00 80
push rbx
push rsi
mov rsi rsp
call :CreateFileA
addi rsp 38 00 00 00
pop rsi
pop rbx
jmp :check-handle

open-for-writing:
push rbx
push rsi
xor ebx ebx
push rbx
movi ebx 80 00 00 00
push rbx
movi ebx 02 00 00 00
push rbx
xor ebx ebx
push rbx
movi ebx 00 00 00 00
push rbx
movi ebx 00 00 00 40
push rbx
push rsi
mov rsi rsp
call :CreateFileA
addi rsp 38 00 00 00
pop rsi
pop rbx
jmp :check-handle

check-handle:
cmpi rax ff ff ff ff
je :negative-last-error
ret

close-file:
push rax
push rsi
push rsi
mov rsi rsp
call :CloseHandle
addi rsp 08 00 00 00
pop rsi
pop rax
ret

read-chunk:
push rbx
push rsi
xor eax eax
push rax
push rax
mov rax rsp
addi rax 08 00 00 00
push rax
push rdx
push rbx
push rsi
mov rsi rsp
call :ReadFile
or eax eax
je :read-chunk-failed
load rax &rsp+28
read-chunk-done:
addi rsp 30 00 00 00
pop rsi
pop rbx
ret
read-chunk-failed:
call :negative-last-error
cmpi rax 93 ff ff ff
jne :read-chunk-done
xor eax eax
jmp :read-chunk-done

write-chunk:
push rbx
push rsi
xor eax eax
push rax
push rax
mov rax rsp
addi rax 08 00 00 00
push rax
push rdx
push rbx
push rsi
mov rsi rsp
call :WriteFile
or eax eax
je :write-chunk-failed
load rax &rsp+28
write-chunk-done:
addi rsp 30 00 00 00
pop rsi
pop rbx
ret
write-chunk-failed:
call :negative-last-error
jmp :write-chunk-done

file-size:
push rsi
xor eax eax
push rax
mov rax rsp
push rax
push rsi
mov rsi rsp
call :GetFileSizeEx
or eax eax
je :file-size-failed
load rax &rsp+10
file-size-done:
addi rsp 18 00 00 00
pop rsi
ret
file-size-failed:
call :negative-last-error
jmp :file-size-done

seek-file:
push rbx
push rsi
xor eax eax
push rax
push rax
mov rax rsp
addi rax 08 00 00 00
push rax
push rbx
push rsi
mov rsi rsp
call :SetFilePointerEx
or eax eax
je :seek-file-failed
load rax &rsp+20
seek-file-done:
addi rsp 28 00 00 00
pop rsi
pop rbx
ret
seek-file-failed:
call :negative-last-error
jmp :seek-file-done

make-directory:
push rax
push rbx
push rsi
xor ebx ebx
push rbx
push rsi
mov rsi rsp
call :CreateDirectoryA
addi rsp 10 00 00 00
pop rsi
pop rbx
pop rax
ret

make-executable:
ret

convert-separators:
push rax
push rsi
convert-separators-byte:
loadb eax &rsi
or eax eax
je :convert-separators-done
cmpi eax 5c 00 00 00
jne :convert-separators-next
movi eax 2f 00 00 00
storeb &rsi al
convert-separators-next:
addi rsi 01 00 00 00
jmp :convert-separators-byte
convert-separators-done:
pop rsi
pop rax
ret

negative-last-error:
push rsi
mov rsi rsp
call :GetLastError
mov eax eax
not rax
addi rax 01 00 00 00
pop rsi
ret

errno-table:
db 02 "The system cannot find the file specified" 00
db 03 "The system cannot find the path specified" 00
db 05 "Access is denied" 00
db 06 "The handle is invalid" 00
db 08 "Not enough memory resources are available" 00
db 13 "The media is write protected" 00
db 20 "The file is in use by another process" 00
db 50 "The file exists" 00
db 57 "The parameter is incorrect" 00
db 6D "The pipe has been ended" 00
db 70 "There is not enough space on the disk" 00
db 7B "The file name syntax is incorrect" 00
db B7 "The file already exists" 00
db CE "The file name or extension is too long" 00
db 00
