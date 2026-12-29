@echo off
setlocal EnableDelayedExpansion

set /p User=Enter a number to Factorialize: 
set /a Number=User
set /a LoopNumber=User-1

for /l %%v in (!LoopNumber!,-1,1) do (
	echo !Number! * %%v
	set /a "Number*=%%v"
)

echo Factorial of %User% is %Number%
pause