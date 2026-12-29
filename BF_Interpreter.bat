
@echo off
setlocal EnableDelayedExpansion

REM ==========================================
REM BRAINFUCK INTERPRETER
REM ==========================================

REM INITIALIZE
set "CurrentCell=0"
set "Length=30000"
set "StackPointer=0"
set "pos=0"
set "ProgramLength=0"

REM ==========================================
REM LOAD PROGRAM
REM ==========================================

for /f "usebackq delims=" %%A in ("%~1") do (
    set "Program=!Program!%%A"
)

REM ==========================================
REM CALCULATE PROGRAM LENGTH
REM ==========================================

:CountLength
if "!Program:~%ProgramLength%,1!"=="" goto Preprocess

set /a ProgramLength+=1
goto CountLength


REM ==========================================
REM PREPROCESS BRACKETS
REM ==========================================

:Preprocess
set /a pos=0

:PreprocessNext
if %pos% GEQ %ProgramLength% goto Execute

set "char=!Program:~%pos%,1!"

REM OPENING BRACKET
if "!char!"=="[" (
    set "LoopStack[!StackPointer!]=!pos!"
    set /a StackPointer+=1
)

REM CLOSING BRACKET
if "!char!"=="]" (
    if !StackPointer! EQU 0 (
        echo ERROR: Unmatched closing bracket at position !pos!
        exit /b 1
    )

    set /a StackPointer-=1

    for %%I in (!StackPointer!) do (
        set "openpos=!LoopStack[%%I]!"
    )

    REM SAVE MATCHING POSITIONS
    set "BracketMatch[!openpos!]=!pos!"
    set "BracketMatch[!pos!]=!openpos!"
)

set /a pos+=1
goto PreprocessNext


REM CHECK FOR UNMATCHED OPENING BRACKETS
:CheckStack
if !StackPointer! NEQ 0 (
    echo ERROR: Unmatched opening bracket.
    exit /b 1
)


REM ==========================================
REM EXECUTION
REM ==========================================

:Execute
if !StackPointer! NEQ 0 goto CheckStack

set /a pos=0

:ExecuteNext
if !pos! GEQ !ProgramLength! goto Finished

set "char=!Program:~%pos%,1!"

REM INCREMENT
if "!char!"=="+" (
    set /a "FeedTape[!CurrentCell!]=(FeedTape[!CurrentCell!]+1) %% 256"
)

REM DECREMENT
if "!char!"=="-" (
    set /a "FeedTape[!CurrentCell!]=(FeedTape[!CurrentCell!]-1+256) %% 256"
)

REM MOVE LEFT
if "!char!"=="<" (
    set /a "CurrentCell=(CurrentCell-1+Length) %% Length"
)

REM MOVE RIGHT
if "!char!"==">" (
    set /a "CurrentCell=(CurrentCell+1) %% Length"
)

REM OUTPUT ASCII CHARACTER
if "!char!"=="." (
    powershell -NoProfile -Command "[Console]::Write([char]!FeedTape[%CurrentCell%]!)"
)

REM INPUT NUMERIC BYTE
if "!char!"=="," (
    set /p "Input=Enter byte (0-255): "

    set /a "Input=Input"

    if !Input! LSS 0 (
        echo ERROR: Input must be between 0 and 255.
        exit /b 1
    )

    if !Input! GTR 255 (
        echo ERROR: Input must be between 0 and 255.
        exit /b 1
    )

    set /a "FeedTape[!CurrentCell!]=Input"
)

REM OPENING BRACKET
if "!char!"=="[" (
    set /a "Cell=FeedTape[!CurrentCell!]"

    if !Cell! EQU 0 (
        for %%I in (!pos!) do (
            set "pos=!BracketMatch[%%I]!"
        )
    )
)

REM CLOSING BRACKET
if "!char!"=="]" (
    set /a "Cell=FeedTape[!CurrentCell!]"

    if !Cell! NEQ 0 (
        for %%I in (!pos!) do (
            set "pos=!BracketMatch[%%I]!"
        )
        set /a pos-=1
    )
)

set /a pos+=1
goto ExecuteNext


REM ==========================================
REM FINISHED
REM ==========================================

:Finished
echo.
echo Program finished.

exit /b 0
