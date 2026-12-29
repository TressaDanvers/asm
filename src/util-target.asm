print-target:
push rsi
movi esi :platform-str
call :print
movi esi :target-separator-str
call :print
movi esi :arch-str
call :println
pop rsi
ret
target-separator-str:
db "-" 00
