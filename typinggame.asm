; =====================================================================
; Escape the CPU 2.0 - Thomas Do & Madison Sujanani
; MASM / x86 Win32 console, Irvine32
; Three security locks, randomized phrases, adaptive lock timers.
; =====================================================================
.386
.model flat, stdcall
.stack 4096
ExitProcess PROTO, dwExitCode:DWORD
INCLUDE Irvine32.inc

.data
INCLUDE phrases.inc

; Difficulty settings (milliseconds per character and base allowance).
paceTable DWORD 1000, 500, 250
baseTable DWORD 25000, 15000, 8000
requiredTable DWORD 2, 3, 3
gameMode DWORD 1
msPerChar DWORD 1000
baseMs DWORD 25000
currentLock DWORD 1
lock1Unlocked BYTE 0
lock2Unlocked BYTE 0
lock3Unlocked BYTE 0
targetPerLock DWORD 2
lockSuccessCount DWORD 0
poolFirst DWORD 0
poolSize DWORD 0

startTime DWORD 0
durationMs DWORD 0
elapsedMs DWORD 0           ; sum of active time in all locks
lastSeconds DWORD -1
outHandle HANDLE ?
consoleInfo CONSOLE_SCREEN_BUFFER_INFO <>
userBuffer BYTE 64 DUP(0)
inputIndex DWORD 0
targetPtr DWORD 0
targetLen DWORD 0
correctCount DWORD 0
correctChars DWORD 0

msgReady BYTE "Press SPACE to breach this lock...",0Dh,0Ah,0
msgReplay BYTE "[R] Reboot / choose mode    [Q] Exit",0Dh,0Ah,0
msgUnlocked BYTE "LOCK UNLOCKED. The next firewall is waiting...",0Dh,0Ah,0
msgIncorrect BYTE "SIGNAL REJECTED. New phrase incoming...",0
msgCorrection BYTE "Mismatch: use BACKSPACE, then ENTER to verify.",0
msgTimeout BYTE "TIME EXPIRED - the firewall sealed the exit.",0
msgExhausted BYTE "NO UNUSED KEYS LEFT - the firewall sealed the exit.",0
endReason DWORD 0

.code
main PROC
    call Randomize
    INVOKE GetStdHandle, -11
    mov outHandle, eax

ReplayGame:
    call ResetPhrases
    mov currentLock, 1
    mov lock1Unlocked, 0
    mov lock2Unlocked, 0
    mov lock3Unlocked, 0
    mov correctCount, 0
    mov correctChars, 0
    mov elapsedMs, 0
    mov lockSuccessCount, 0
    call ResetInput
    call ShowTitle

ChooseMode:
    call ReadChar
    cmp al, '1'
    jb ChooseMode
    cmp al, '3'
    ja ChooseMode
    movzx eax, al
    sub eax, '0'
    mov gameMode, eax
    dec eax
    mov ebx, paceTable[eax*4]
    mov msPerChar, ebx
    mov ebx, baseTable[eax*4]
    mov baseMs, ebx
    mov ebx, requiredTable[eax*4]
    mov targetPerLock, ebx

BeginLock:
    ; Compute the lock budget before starting the clock.
    call SetLockBudget
    call ShowLockIntro
    call FlushKeys
WaitForSpace:
    call ReadChar
    cmp al, ' '
    jne WaitForSpace
    call GetMseconds
    mov startTime, eax

PickPhrase:
    call GetLockElapsed
    cmp eax, durationMs
    jae GameTimeup
    call PickUnusedPhrase
    cmp eax, -1
    je NoPhrasesLeft
    ; DWORD addresses are four bytes each (Irvine Ch. 4).
    mov edx, phraseTable[eax*4]
    mov targetPtr, edx
    INVOKE Str_length, targetPtr
    mov targetLen, eax
    call ResetInput
    call ShowGameScreen
    ; Screen was cleared, so force the countdown to redraw.
    mov lastSeconds, -1

GameTimerLoop:
    call GetLockElapsed
    cmp eax, durationMs
    jae GameTimeup
    call ShowCountdown
    call ReadKey
    jz NoKeyPressed
    cmp al, 13
    je SubmitPhrase
    cmp al, 8
    je ProcessBackspace
    cmp al, 32
    jb NoKeyPressed
    cmp al, 126
    ja NoKeyPressed
    mov esi, inputIndex
    cmp esi, 63
    jae NoKeyPressed
    ; Avoid reading beyond the target's null terminator.
    mov dl, 0
    cmp esi, targetLen
    jae CompareChar
    mov ebx, targetPtr
    mov dl, [ebx+esi]
CompareChar:
    cmp al, dl
    je StoreChar
    cmp gameMode, 3
    je InstantFail
StoreChar:
    mov userBuffer[esi], al
    mov BYTE PTR userBuffer[esi+1], 0
    inc inputIndex
    call ColorTypedChar
    jmp GameTimerLoop

InstantFail:
    call ColorTypedChar
RejectPrompt:
    mov edx, OFFSET msgIncorrect
    call ShowStatus
    mov eax, 500
    call Delay
    call FlushKeys
    jmp PickPhrase

NoKeyPressed:
    mov eax, 10
    call Delay
    jmp GameTimerLoop

ProcessBackspace:
    call HandleBackspace
    jmp GameTimerLoop

SubmitPhrase:
    INVOKE Str_compare, ADDR userBuffer, targetPtr
    jne IncorrectPhrase
    inc lockSuccessCount
    inc correctCount
    mov eax, targetLen
    add correctChars, eax
    mov eax, lockSuccessCount
    cmp eax, targetPerLock
    jae AdvanceLock
    jmp PickPhrase

IncorrectPhrase:
    cmp gameMode, 3
    je RejectPrompt
    ; Rookie / Engineer can repair their current attempt.
    mov edx, OFFSET msgCorrection
    call ShowStatus
    jmp GameTimerLoop

AdvanceLock:
    call AddLockElapsed
    mov eax, currentLock
    cmp eax, 1
    je UnlockLock1
    cmp eax, 2
    je UnlockLock2
    mov lock3Unlocked, 1
    call ShowVictory
    jmp ShowResults

UnlockLock1:
    mov lock1Unlocked, 1
    jmp NextLock
UnlockLock2:
    mov lock2Unlocked, 1
NextLock:
    call Crlf
    mov edx, OFFSET msgUnlocked
    call ShowStatus
    mov eax, 700
    call Delay
    inc currentLock
    mov lockSuccessCount, 0
    jmp BeginLock

GameTimeup:
    mov endReason, OFFSET msgTimeout
    jmp LoseGame
NoPhrasesLeft:
    mov endReason, OFFSET msgExhausted
LoseGame:
    call AddLockElapsed
    call ShowGameOver

ShowResults:
    call ShowScore
    call ShowWPM
    call Crlf
    mov edx, OFFSET msgReplay
    call WriteString
    call FlushKeys
WaitForReplay:
    call ReadChar
    cmp al, 'r'
    je ReplayGame
    cmp al, 'R'
    je ReplayGame
    cmp al, 'q'
    je ExitGame
    cmp al, 'Q'
    jne WaitForReplay
ExitGame:
    INVOKE ExitProcess, 0
main ENDP

INCLUDE phrase_logic.inc
INCLUDE typing_feedback.inc
INCLUDE backspace.inc
INCLUDE stats.inc
INCLUDE wpm.inc
INCLUDE game_ui.inc
END main
