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

msgTimeUp BYTE "Time's up... how'd you do?",0Dh,0Ah,0

; Timer menu (Irvine, Chapter 3.4)
msgMenu BYTE "Select timer:",0Dh,0Ah
        BYTE "[1] 30 seconds",0Dh,0Ah
        BYTE "[2] 60 seconds",0Dh,0Ah,0

timerSeconds DWORD 0
msgSelected BYTE "Selected duration (seconds): ",0

msgReady BYTE "Press SPACEBAR to start...",0Dh,0Ah,0
msgStarted BYTE "Let's begin!",0Dh,0Ah,0
msgReplay BYTE "Press R to replay, press any other key to exit.",0Dh,0Ah,0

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