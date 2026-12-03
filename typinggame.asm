; =====================================================================
; Project: MASM Assembly Typing Test Game
; Author: Thomas Do & Madison Sujanani 
; Environment: Irvine32 Library (MASM / x86 Win32 Console)
; Description: A typing test featuring timer selection (30s/1m), 
;              real-time word prompts, WPM stats, and replay options.
; =====================================================================

.386
.model flat, stdcall
.stack 4096
ExitProcess PROTO, dwExitCode:DWORD
INCLUDE Irvine32.inc

.data
INCLUDE phrases.inc ; use our phrase bank

; title of game diplayed in cyan, menu and gameplay in light gray
msgTitle BYTE "========================================",0Dh,0Ah
         BYTE "       ESCAPE THE CPU // TERMINAL       ",0Dh,0Ah
         BYTE "========================================",0Dh,0Ah
         BYTE "        SYSTEM STATUS: ONLINE           ",0Dh,0Ah,0

msgTimeUp BYTE "Time's up, you didn't ESCAPE THE CPU!",0Dh,0Ah
          BYTE "How'd you do?",0Dh,0Ah,0

; Timer menu (Irvine, Chapter 3.4)
msgMenu BYTE "Select timer:",0Dh,0Ah
        BYTE "[1] 30 seconds",0Dh,0Ah
        BYTE "[2] 60 seconds",0Dh,0Ah,0

timerSeconds DWORD 0
msgSelected BYTE "Selected duration (seconds): ",0

msgReady BYTE "Press SPACEBAR to start...",0Dh,0Ah,0
msgStarted BYTE "Let's begin!",0Dh,0Ah,0
msgReplay BYTE "Press R to replay, press any other key to exit.",0Dh,0Ah,0

; for displaying progress for each lock
msgProgressLabel BYTE "PROGRESS: ", 0
msgSlash BYTE "/", 0

; escape room progress and lock variables
currentLock DWORD 1
lock1Unlocked BYTE 0       ; changed to 1 when unlocked
lock2Unlocked BYTE 0       ; changed to 1 when unlocked
lock3Unlocked BYTE 0       ; changed to 1 when unlocked

targetPerLock DWORD 3      ; must successfully 3 phrases to move on to next lock
lockSuccessCount DWORD 0    ; tracks the successes on the current lock
msgLockProgress BYTE "LOCK UNLOCKED! Moving onto the next security tier...", 0Dh, 0Ah, 0
msgIncorrect BYTE 0Dh, 0Ah, "INCORRECT! Moving to next prompt...", 0Dh, 0Ah, 0
msgEscapeWin BYTE "ACCESS GRANTED: YOU ESCAPED THE CPU!", 0Dh, 0Ah, 0
msgLockTop    BYTE "=========================================", 0Dh, 0Ah
              BYTE " >>> SECURITY BREACH ACTIVE: LOCK #", 0
msgLockBottom BYTE " <<<", 0Dh, 0Ah
              BYTE "=========================================", 0Dh, 0Ah, 0

msgWinTop    BYTE "========================================", 0Dh, 0Ah, 0
msgWinBottom BYTE "========================================", 0Dh, 0Ah, 0
msgFailTop    BYTE "########################################", 0Dh, 0Ah, 0
msgFailBottom BYTE "########################################", 0Dh, 0Ah, 0


; Timer values (Irvine, Ch. 5, Sec. 5.4.3)
startTime DWORD 0
durationMs DWORD 0
userBuffer BYTE 64 DUP(0)  ; 64-byte buffer initialized to zero
inputIndex DWORD 0         ; tracks number of characters tyoed
targetPtr DWORD 0          ; stores address of chosen phrase
correctCount DWORD 0       ; # of correctly typed phrases
correctChars DWORD 0       ; characters from correct submission 
elapsedMs DWORD 0          ; actual duration in ms

msgCountdown BYTE "TIME LEFT: ",0 ; countdown display and cursor position
msgClear BYTE "   ",0
lastSeconds DWORD -1
outHandle HANDLE ?
consoleInfo CONSOLE_SCREEN_BUFFER_INFO <>

.code
main PROC

   call Clrscr    
   mov eax, lightCyan      ; clear console screen and display title in cyan (Chapter 5)
   call SetTextColor
   mov edx, OFFSET msgTitle
   call WriteString
   mov eax, lightGray
   call SetTextColor
   call Crlf

   call Randomize ; Irvine32 random number generator (Chapter 5)

   INVOKE GetStdHandle, -11 ; get windows output handle (Chapter 11)
   mov outHandle, eax
   
   mov timerSeconds, 30
   mov eax, timerSeconds
   mov ebx, 1000
   mul ebx
   mov durationMs, eax
   mov lastSeconds, -1

   mov edx, OFFSET msgReady
   call WriteString

    WaitForSpace:
       call ReadChar
       cmp al, ' '
       jne WaitForSpace
   
    mov edx, OFFSET msgStarted
    call WriteString
    call Crlf
    call GetMseconds
    mov startTime, eax

    PickPhrase: 
        call GetMseconds      ; check time left before choosing another phrase
        sub eax, startTime
        cmp eax, durationMs
        jae GameTimeup

        ; adjusting movement through locks
        mov eax, currentLock
        cmp eax, 1
        je Tier1Pool
        cmp eax, 2
        je Tier2Pool
        jmp Tier3Pool

    ; adjusting which phrases to pick from depending on tier
    Tier1Pool:
        mov eax, 12
        call RandomRange
        jmp ValidatePhrase

    Tier2Pool:
        mov eax, 12
        call RandomRange
        add eax, 12
        jmp ValidatePhrase

    Tier3Pool:
        mov eax, 20
        call RandomRange
        add eax, 24
    
    ; adding veritifcation for phrases to make sure theyre unqiue
    ValidatePhrase:
        mov ebx, eax
        cmp usedFlags[ebx], 0
        jne PickPhrase
        mov usedFlags[ebx], 1

   ; displaying the lock #
   call Clrscr
   mov eax, yellow
   call SetTextColor
   mov edx, OFFSET msgLockTop
   call WriteString
   mov eax, currentLock
   call WriteDec
   mov edx, OFFSET msgLockBottom
   call WriteString
   mov eax, lightGray
   call SetTextColor

   mov dh, 4
   mov dl, 0
   call Gotoxy

   ; for displaying progress for each lock
   mov edx, OFFSET msgProgressLabel
   call WriteString
   mov eax, lockSuccessCount
   call WriteDec
   mov edx, OFFSET msgSlash
   call WriteString
   mov eax, targetPerLock
   call WriteDec
   call crlf
   call crlf

   ; moving the cursor for space for header
   mov dh, 6
   mov dl, 0
   call Gotoxy

   ; adjusting target and phrase table 
   mov eax, ebx
   shl eax, 2
   mov edx, phraseTable[eax]
   mov targetPtr, edx
   call WriteString
   call Crlf

    GameTimerLoop: 
       call GetMseconds    ; current time in eax
       sub eax, startTime  ; calculates elaspsed time (milliseconds)
       cmp eax, durationMs
       jae GameTimeUp      ; exits when the elapsed time >= duration selected (unsigned) 
       
       call ShowCountdown
       call ReadKey        ; sets zero flag when no key is available; check input, timer's still going
       jz NoKeyPressed     ; ZF = 1 means no input given
       cmp al, 0
       je NoKeyPressed     ; ignore special keys
       cmp al, 13
       je SubmitPhrase     ; hitting enter submits the phrase 
       cmp al, 8
       je ProcessBackspace 
       mov esi, inputIndex
       cmp esi, 63
       jae NoKeyPressed

       mov ebx, targetPtr
       mov dl, [ebx+esi]
       cmp al, dl
       jne InstantFail

       mov userBuffer[esi], al  ; each char is put into userBuffer and displayed
       mov BYTE PTR userBuffer[esi+1], 0 ; end input
       call ColorTypedChar
       inc inputIndex
       jmp NoKeyPressed

   InstantFail:
       ; showing the incorrect character triggering incorrect message
       push eax
       mov eax, lightRed
       call SetTextColor
       pop eax
       call WriteChar

       mov eax, lightGray
       call SetTextColor
   
       mov edx, OFFSET msgIncorrect
       call WriteString
       call Crlf

       mov eax, 740
       call Delay

   FlushBuffer:
       call ReadKey
       jz BufferCleared
       jmp FlushBuffer

   BufferCleared:
       mov inputIndex, 0
       mov BYTE PTR userBuffer, 0
       jmp PickPhrase

    NoKeyPressed:
       
       mov eax, 10
       call Delay          ; pause for 10ms before checking again
       jmp GameTimerLoop   

    ProcessBackspace:
        call HandleBackspace ; decreases inputIndex, clears last character, and removes from display
        jmp NoKeyPressed

    SubmitPhrase:
        INVOKE Str_compare, ADDR userBuffer, targetPtr   ; compare entered text with the target (Chapter 9.3)
        jne IncorrectPhrase

        inc lockSuccessCount
        inc correctCount
        INVOKE Str_length, targetPtr
        add correctChars, eax

        ; checking if 3 phrases is met
        mov eax, lockSuccessCount
        cmp eax, targetPerLock
        jge AdvanceLock
        jmp NextPhrase
    
    IncorrectPhrase:
        mov edx, OFFSET msgIncorrect
        call WriteString
        call Crlf
        mov inputIndex, 0
        mov BYTE PTR userBuffer, 0
        jmp PickPhrase

    AdvanceLock:
        mov edx, OFFSET msgLockProgress
        call WriteString
        call Crlf
        mov lockSuccessCount, 0
        mov eax, currentLock
        cmp eax, 1
        je UnlockLock1
        cmp eax, 2
        je UnlockLock2
        jmp WinEscapeRoom

    UnlockLock1:
        mov lock1Unlocked, 1
        mov currentLock, 2
        jmp ResetForNextLock

    UnlockLock2:
        mov lock2Unlocked, 1
        mov currentLock, 3
        jmp ResetForNextLock

   ResetForNextLock:
        call Clrscr
        mov edx, OFFSET msgLockProgress
        call WriteString
        call Crlf

        call Clrscr
        mov eax, yellow
        call SetTextColor
        mov edx, OFFSET msgLockTop
        call WriteString
        mov eax, currentLock
        call WriteDec
        mov edx, OFFSET msgLockBottom
        call WriteString
        mov eax, lightGray
        call SetTextColor

        mov edx, OFFSET msgReady
        call WriteString
   
   WaitForNextSpace:
        call ReadChar
        cmp al, ' '
        jne WaitForNextSpace

        mov edx, OFFSET msgStarted
        call WriteString
        call Crlf

        mov inputIndex, 0
        mov BYTE PTR userBuffer, 0
        call GetMseconds
        mov startTime, eax
        mov lastSeconds, -1
        jmp PickPhrase

    WinEscapeRoom:
        mov lock3Unlocked, 1
        call Clrscr

        ; green victory banner
        mov eax, lightGreen
        call SetTextColor
        mov edx, OFFSET msgWinTop
        call WriteString
        mov edx, OFFSET msgEscapeWin
        call WriteString
        call Crlf
        mov edx, OFFSET msgWinBottom
        call WriteString
        mov eax, lightGray
        call SetTextColor

        call GetMseconds
        sub eax, startTime
        mov elapsedMs, eax

        call Crlf
        call ShowScore
        call ShowWPM

        mov edx, OFFSET msgReplay
        call WriteString
        jmp WaitForReplay

    NextPhrase:
        call Crlf
        mov inputIndex, 0
        mov BYTE PTR userBuffer, 0
        jmp PickPhrase     ; choose another, unused, phrase

    GameTimeUp:
       call GetMseconds
       sub eax, startTime
       cmp eax, durationMs
       jbe SaveElapsed
       mov eax, durationMs

    SaveElapsed:
       mov elapsedMs, eax
       call Crlf

       mov eax, lightRed
       call SetTextColor
       mov edx, OFFSET msgFailTop
       call WriteString
       mov edx, OFFSET msgTimeUp
       call WriteString
       call crlf
       mov edx, OFFSET msgFailBottom
       call WriteString
       mov eax, lightGray
       call SetTextColor

       call ShowScore      ; display correct phrase count
       call ShowWPM        ; display words per minute
       call Crlf
       
       mov edx, OFFSET msgReplay
       call WriteString
       jmp WaitForReplay

    WaitForReplay:
       mov eax, 20
       call Delay         ; give Windows time to process keys
       call ReadKey       ; check keyboard without blocking
       jz WaitForReplay   ; keep on checking until a key arrives
       cmp al, 'r'
       je ReplayGame
       cmp al, 'R'
       jne ExitGame

    ReplayGame:
       call ResetPhrases    ; clears all the used flags
       mov correctCount, 0  ; resets stats and input
       mov correctChars, 0
       mov elapsedMs, 0
       mov inputIndex, 0
       mov currentLock, 1
       mov lockSuccessCount, 0
       mov BYTE PTR userBuffer, 0

       mov eax, timerSeconds
       mov ebx, 1000
       mul ebx
       mov durationMs, eax
       mov lastSeconds, -1

       call Clrscr
       mov eax, lightCyan
       call SetTextColor
       mov edx, OFFSET msgTitle
       call WriteString
       mov eax, lightGray
       call SetTextColor
       call Crlf


       mov edx, OFFSET msgReady
       call WriteString
       jmp WaitForSpace       ; jump back to start prompt

    ExitGame:
       INVOKE ExitProcess, 0

main ENDP

INCLUDE phrase_logic.inc    ; phrase reset
INCLUDE typing_feedback.inc ; text color feedback
INCLUDE backspace.inc       ; backspace handling
INCLUDE stats.inc           ; stats for end of game
INCLUDE wpm.inc             ; wpm calculation
INCLUDE game_ui.inc         ; live countdown

END main