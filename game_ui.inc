; ASCII interface. No external graphics libraries required.
.data
msgTitle BYTE 0Dh,0Ah
        BYTE "                       L1 CACHE  //  0x00000000  //  64B",0Dh,0Ah
        BYTE "        +--------------------------------------------------------------+",0Dh,0Ah
        BYTE "           ##### ##### #####  ###  ####  #####     ##### #   # #####",0Dh,0Ah
        BYTE "           #     #     #     #   # #   # #           #   #   # #",0Dh,0Ah
        BYTE "           ####  ##### #     ##### ####  ####        #   ##### ####",0Dh,0Ah
        BYTE "           #         # #     #   # #     #           #   #   # #",0Dh,0Ah
        BYTE "           ##### ##### ##### #   # #     #####       #   #   # #####",0Dh,0Ah
        BYTE 0Dh,0Ah
        BYTE "                               ##### ####  #   #",0Dh,0Ah
        BYTE "                               #     #   # #   #",0Dh,0Ah
        BYTE "                               #     ####  #   #",0Dh,0Ah
        BYTE "                               #     #     #   #",0Dh,0Ah
        BYTE "                               ##### #      ###",0Dh,0Ah
        BYTE "        +--------------------------------------------------------------+",0Dh,0Ah
        BYTE "                            2 . 0   /   A R C A D E",0Dh,0Ah,0
msgChip BYTE "              00 01 10 11  |  CACHE LINE CORRUPTED  |  FF FE FD FC",0Dh,0Ah,0
msgStory BYTE "                      BREACH 3 LOCKS. ESCAPE THE MACHINE.",0Dh,0Ah,0
msgMode1 BYTE "                                  [1]  ROOKIE",0Dh,0Ah,0
msgMode2 BYTE "                                 [2]  ENGINEER",0Dh,0Ah,0
msgMode3 BYTE "                                 [3]  NIGHTMARE",0Dh,0Ah,0
msgRules BYTE "                     TYPE + ENTER  /  BACKSPACE TO REPAIR*",0Dh,0Ah
        BYTE "                               *Except Nightmare",0Dh,0Ah
        BYTE "                             SELECT MODE [1-3]: ",0
msgLine BYTE "        +==============================================================+",0Dh,0Ah,0
msgLock1 BYTE "                             [ 01 ]  AUTHENTICATION",0Dh,0Ah,0
msgLock2 BYTE "                           [ 02 ]  SYSTEM CORRUPTION",0Dh,0Ah,0
msgLock3 BYTE "                            [ 03 ]  CRITICAL BREACH",0Dh,0Ah,0
story1 BYTE "                           AI > Verify your identity.",0Dh,0Ah,0
story2 BYTE "                     AI > Something is rewriting my memory.",0Dh,0Ah,0
story3 BYTE "                          AI > I cannot let you leave.",0Dh,0Ah,0
msgBudget BYTE "                         TIME LIMIT (SEC) : ",0
msgRequired BYTE "                         KEYS TO UNLOCK   : ",0
msgCountdown BYTE "[ TIME LEFT ]  ",0
msgSeconds BYTE "s   ",0
msgProgress BYTE "[ KEYS ]       ",0
msgSlash BYTE "/",0
msgTarget BYTE "// TYPE THE KEY BELOW + ENTER",0Dh,0Ah,0
msgType BYTE "TYPE> ",0
msgBlank BYTE 65 DUP(' '),0
msgWin BYTE "ACCESS GRANTED // CPU ESCAPED",0Dh,0Ah
       BYTE "All three locks are open. The resistance lives on.",0Dh,0Ah,0
msgWinArt BYTE "                       .-------.",0Dh,0Ah
          BYTE "                      /  .---.  \",0Dh,0Ah
          BYTE "                      |  |   |  |",0Dh,0Ah
          BYTE "                      |  |   '--'",0Dh,0Ah
          BYTE "                  +---------------+",0Dh,0Ah
          BYTE "                  |     .---.     |",0Dh,0Ah
          BYTE "                  |     | o |     |",0Dh,0Ah
          BYTE "                  |      | |      |",0Dh,0Ah
          BYTE "                  |     '---'     |",0Dh,0Ah
          BYTE "                  +---------------+",0Dh,0Ah
          BYTE "                [ ALL LOCKS RELEASED ]",0Dh,0Ah,0
msgSkull BYTE "                 .-==========-.",0Dh,0Ah
         BYTE "               .'  _        _  '.",0Dh,0Ah
         BYTE '              /  ." ".    ." ".  \',0Dh,0Ah
         BYTE "             |   |[X]|    |[X]|   |",0Dh,0Ah
         BYTE "             |    '-'  /\  '-'    |",0Dh,0Ah
         BYTE "              \       /__\       /",0Dh,0Ah
         BYTE "               |  .----------.  |",0Dh,0Ah
         BYTE "               |  |+-+-+-+-+-|  |",0Dh,0Ah
         BYTE "               \  |+-+-+-+-+-|  /",0Dh,0Ah
         BYTE "                '. '--------' .'",0Dh,0Ah
         BYTE "                  '-.______.-'",0Dh,0Ah
         BYTE "             [ T-800 // TERMINATED ]",0Dh,0Ah,0
msgFail1 BYTE "GAME OVER // CYBERDYNE TRAINING SIMULATION",0Dh,0Ah
         BYTE "Training failed. The resistance needs another operator.",0Dh,0Ah
         BYTE "Reboot. You'll be back.",0Dh,0Ah,0
msgFail2 BYTE "GAME OVER // SKYNET ONLINE",0Dh,0Ah
         BYTE "Resistance signal lost. Human access revoked.",0Dh,0Ah
         BYTE "The machines have taken control.",0Dh,0Ah,0
msgFail3 BYTE "GAME OVER // JUDGMENT DAY",0Dh,0Ah
         BYTE "T-800: SESSION TERMINATED.",0Dh,0Ah
         BYTE "The CPU is no longer accepting human input.",0Dh,0Ah,0
msgFailedLock BYTE "Security lock reached: ",0
msgArcadeStart BYTE "                         [ PRESS SPACE TO START ]",0Dh,0Ah,0
.code
ShowTitle PROC USES eax edx
    call Clrscr
    mov eax, lightCyan
    call SetTextColor
    mov edx, OFFSET msgTitle
    call WriteString
    mov edx, OFFSET msgChip
    call WriteString
    mov eax, lightRed
    call SetTextColor
    mov edx, OFFSET msgStory
    call WriteString
    call Crlf
    mov eax, lightGreen
    call SetTextColor
    mov edx, OFFSET msgMode1
    call WriteString
    mov eax, yellow
    call SetTextColor
    mov edx, OFFSET msgMode2
    call WriteString
    mov eax, lightRed
    call SetTextColor
    mov edx, OFFSET msgMode3
    call WriteString
    mov eax, lightGray
    call SetTextColor
    call Crlf
    mov edx, OFFSET msgRules
    call WriteString
    ret
ShowTitle ENDP

; Four lines: border, lock name, border, narrative.
ShowLockHeader PROC USES eax edx
    mov eax, currentLock
    cmp eax, 1
    je Header1
    cmp eax, 2
    je Header2
    mov eax, lightRed
    jmp HeaderColor
Header1:
    mov eax, lightGreen
    jmp HeaderColor
Header2:
    mov eax, yellow
HeaderColor:
    call SetTextColor
    mov edx, OFFSET msgLine
    call WriteString
    mov eax, currentLock
    cmp eax, 1
    je Lock1Name
    cmp eax, 2
    je Lock2Name
    mov edx, OFFSET msgLock3
    jmp PrintName
Lock1Name:
    mov edx, OFFSET msgLock1
    jmp PrintName
Lock2Name:
    mov edx, OFFSET msgLock2
PrintName:
    call WriteString
    mov edx, OFFSET msgLine
    call WriteString
    mov eax, lightGray
    call SetTextColor
    mov eax, currentLock
    cmp eax, 1
    je StoryOne
    cmp eax, 2
    je StoryTwo
    mov edx, OFFSET story3
    jmp PrintStory
StoryOne:
    mov edx, OFFSET story1
    jmp PrintStory
StoryTwo:
    mov edx, OFFSET story2
PrintStory:
    call WriteString
    ret
ShowLockHeader ENDP

ShowLockIntro PROC USES eax ebx edx
    call Clrscr
    call ShowLockHeader
    call Crlf
    mov edx, OFFSET msgBudget
    call WriteString
    mov eax, durationMs
    add eax, 999
    xor edx, edx
    mov ebx, 1000
    div ebx
    call WriteDec
    call Crlf
    mov edx, OFFSET msgRequired
    call WriteString
    mov eax, targetPerLock
    call WriteDec
    call Crlf
    call Crlf
    mov edx, OFFSET msgLine
    call WriteString
    mov edx, OFFSET msgArcadeStart
    call WriteString
    ret
ShowLockIntro ENDP

ShowGameScreen PROC USES eax edx
    call Clrscr
    call ShowLockHeader          ; rows 0-3
    mov dh, 5
    mov dl, 0
    call Gotoxy
    mov edx, OFFSET msgProgress
    call WriteString
    mov eax, lockSuccessCount
    call WriteDec
    mov edx, OFFSET msgSlash
    call WriteString
    mov eax, targetPerLock
    call WriteDec
    mov dh, 7
    mov dl, 0
    call Gotoxy
    mov edx, OFFSET msgTarget
    call WriteString
    mov eax, lightCyan
    call SetTextColor
    mov edx, targetPtr
    call WriteString
    call Crlf
    mov eax, lightGray
    call SetTextColor
    mov edx, OFFSET msgType
    call WriteString             ; row 9, column 6
    ret
ShowGameScreen ENDP

; Irvine GetMseconds is milliseconds since midnight.
GetLockElapsed PROC
    call GetMseconds
    sub eax, startTime
    jnc ElapsedDone
    add eax, 86400000            ; handle midnight wrap
ElapsedDone:
    ret
GetLockElapsed ENDP

AddLockElapsed PROC USES eax
    call GetLockElapsed
    cmp eax, durationMs
    jbe Accumulate
    mov eax, durationMs
Accumulate:
    add elapsedMs, eax
    ret
AddLockElapsed ENDP

; Live countdown at row 4, preserving the input cursor (Win32 API).
ShowCountdown PROC USES eax ebx edx
    call GetLockElapsed
    cmp eax, durationMs
    jb HasTime
    xor eax, eax
    jmp CheckSeconds
HasTime:
    mov ebx, durationMs
    sub ebx, eax
    mov eax, ebx
    add eax, 999
    xor edx, edx
    mov ebx, 1000
    div ebx
CheckSeconds:
    cmp eax, lastSeconds
    je CountdownDone
    mov lastSeconds, eax
    INVOKE GetConsoleScreenBufferInfo, outHandle, ADDR consoleInfo
    mov dh, 4
    mov dl, 0
    call Gotoxy
    mov eax, lightGreen
    cmp lastSeconds, 10
    ja TimerColor
    mov eax, lightRed
TimerColor:
    call SetTextColor
    mov edx, OFFSET msgCountdown
    call WriteString
    mov eax, lastSeconds
    call WriteDec
    mov edx, OFFSET msgSeconds
    call WriteString
    mov eax, lightGray
    call SetTextColor
    mov dh, BYTE PTR consoleInfo.dwCursorPosition.Y
    mov dl, BYTE PTR consoleInfo.dwCursorPosition.X
    call Gotoxy
CountdownDone:
    ret
ShowCountdown ENDP

; EDX points to a status message. Redraw without disturbing input.
ShowStatus PROC USES eax edx esi
    mov esi, edx
    INVOKE GetConsoleScreenBufferInfo, outHandle, ADDR consoleInfo
    mov dh, 11
    mov dl, 0
    call Gotoxy
    mov edx, OFFSET msgBlank
    call WriteString
    mov dh, 11
    mov dl, 0
    call Gotoxy
    mov eax, yellow
    call SetTextColor
    mov edx, esi
    call WriteString
    mov eax, lightGray
    call SetTextColor
    mov dh, BYTE PTR consoleInfo.dwCursorPosition.Y
    mov dl, BYTE PTR consoleInfo.dwCursorPosition.X
    call Gotoxy
    ret
ShowStatus ENDP

FlushKeys PROC USES eax
FlushNext:
    call ReadKey
    jnz FlushNext
    ret
FlushKeys ENDP

ShowVictory PROC USES eax edx
    call Clrscr
    mov eax, lightGreen
    call SetTextColor
    mov edx, OFFSET msgLine
    call WriteString
    mov edx, OFFSET msgWinArt
    call WriteString
    mov edx, OFFSET msgWin
    call WriteString
    mov edx, OFFSET msgLine
    call WriteString
    mov eax, lightGray
    call SetTextColor
    call Crlf
    ret
ShowVictory ENDP

ShowGameOver PROC USES eax edx
    call Clrscr
    mov eax, lightRed
    call SetTextColor
    mov edx, OFFSET msgLine
    call WriteString
    mov edx, OFFSET msgSkull
    call WriteString
    mov eax, gameMode
    cmp eax, 1
    je FailRookie
    cmp eax, 2
    je FailEngineer
    mov edx, OFFSET msgFail3
    jmp PrintFail
FailRookie:
    mov edx, OFFSET msgFail1
    jmp PrintFail
FailEngineer:
    mov edx, OFFSET msgFail2
PrintFail:
    call WriteString
    mov edx, OFFSET msgLine
    call WriteString
    mov eax, lightGray
    call SetTextColor
    mov edx, endReason
    call WriteString
    call Crlf
    mov edx, OFFSET msgFailedLock
    call WriteString
    mov eax, currentLock
    call WriteDec
    call Crlf
    call Crlf
    ret
ShowGameOver ENDP
