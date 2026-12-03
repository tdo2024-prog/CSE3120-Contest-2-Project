# Escape the CPU 2.0

**CSE 3120 — Assembly Language | Contest 2**  
**Developed by Thomas Do and Madison Sujanani**

> An unknown AI has taken control of the CPU. Three security locks stand between you and freedom. Your keyboard is your only way out.

```text
              +-------------------+
           ---|    +---------+    |---
           ---|    | CPU_02  |    |---
           ---|    |  FAULT  |    |---
           ---|    +---------+    |---
              +-------------------+
              CRITICAL SYSTEM FAILURE
```

## From Contest 1 to Contest 2

Contest 1 introduced a timed typing game written in x86 assembly using Irvine32. Contest 2 builds on that typing engine to create a terminal-based escape room with a narrative, three progressive security tiers, selectable difficulty, randomized challenges, live feedback, and victory or game-over screens.

## Gameplay

1. Choose a difficulty by pressing `1`, `2`, or `3`.
2. Press `Space` to begin each security lock. Its countdown starts after this prompt.
3. Retype the displayed phrase exactly, including capitalization, spaces, and symbols. Press `Enter` to submit.
4. Complete the required number of phrases before the timer expires to advance to the next lock.
5. Breach all three locks to escape. After the game ends, press `R` to reboot and select a mode again, or `Q` to exit.

Correct characters appear in green and mismatches in red. Rookie and Engineer allow corrections using `Backspace`; Nightmare immediately rejects a phrase after a wrong character or invalid submission. A rejected prompt never returns in the same run.

### Security tiers

| Lock | Story | Example phrase |
| --- | --- | --- |
| 1 — Authentication | Verify your identity | `Keep calm and MOV on` |
| 2 — System Corruption | The AI begins to malfunction | `Someone is rewriting my memory` |
| 3 — Critical Breach | The AI attempts to prevent your escape | `ERR_0xDEAD: SUBJECT STILL ALIVE` |

### Difficulty modes

| Setting | Rookie Operator | System Engineer | Nightmare Protocol |
| --- | ---: | ---: | ---: |
| Successful phrases per lock | 2 | 3 | 3 |
| Time allowance per character | 1,000 ms | 500 ms | 250 ms |
| Lock 1 time (displayed seconds) | 95 | 68 | 35 |
| Lock 2 time (displayed seconds) | 125 | 93 | 52 |
| Lock 3 time (displayed seconds) | 127 | 97 | 59 |
| Error correction | Allowed | Allowed | Immediate rejection |
| Game-over theme | Cyberdyne | Skynet | Judgment Day |

All modes use the same three phrase pools. Difficulty changes time allowances, required completions, and error handling. The narrative and ASCII console graphics are inspired by science-fiction terminal interfaces, with Terminator references in the failure screens.

## Technical implementation

### Non-repeating phrase selection

The 44 null-terminated ASCII phrases are stored in three disjoint pools of 12, 12, and 20 entries. `phraseTable` is a DWORD array of string addresses, while `usedFlags` stores one byte per phrase.

`PickUnusedPhrase` counts unused entries in the current pool, calls Irvine32 `RandomRange` to select a zero-based rank, then scans the unused entries to find that rank. The selected flag is set to 1 before returning the index in EAX. The main procedure retrieves the string address using `phraseTable[eax*4]`. Used flags are reset only when a new game begins. If no unused entries remain, the game ends instead of entering an infinite selection loop.

### Length-aware timer

`SetLockBudget` uses `Str_length` to find the longest phrase in the current pool. The time budget is computed once at the beginning of each lock:

```text
budget_ms = base_ms + max_phrase_length * required_phrases * ms_per_char
            + (current_lock - 1) * 10000
```

Base allowances are 25,000, 15,000, and 8,000 ms for Rookie, Engineer, and Nightmare respectively. This is a fixed per-lock budget based on the phrase pool, not an individual countdown per phrase. Incorrect attempts do not add time.

`GetMseconds` measures active gameplay time, `ReadKey` polls input without blocking the countdown, and `GetConsoleScreenBufferInfo` with `Gotoxy` preserves the player's input cursor during timer updates. `Str_compare` verifies submissions. The input buffer holds up to 63 characters plus a null terminator.

### End-of-game statistics

The game displays successful phrases, locks breached, total active seconds, and effective words per minute. `GetLockElapsed` handles midnight wrap, and `AddLockElapsed` accumulates time across locks, excluding inter-lock waiting screens. Using the standard five-character word convention:

```text
WPM = (accepted_characters * 12000) / total_active_milliseconds
```

## Source files

| File | Purpose |
| --- | --- |
| `typinggame.asm` | Main gameplay, difficulty selection, input and progression |
| `phrases.inc` | Phrase strings, address table, pools and flags |
| `phrase_logic.inc` | Non-repeating selection, reset and time-budget calculation |
| `game_ui.inc` | ASCII graphics, narrative, countdown, timing and ending screens |
| `typing_feedback.inc` | Character-level color feedback |
| `backspace.inc` | Buffer and display correction |
| `stats.inc` | Final score, locks and elapsed time |
| `wpm.inc` | WPM calculation |

## Build and run on Windows

Use the existing 32-bit MASM/Irvine32 project configuration by copying the ASM and seven INC files together into its source directory. Alternatively, build from the repository root using the commands below.

Requirements: Visual Studio 2022 C++ build tools with x86 MASM (`ml.exe`), Windows SDK, and the Irvine32 library. The following commands assume Irvine is installed in `C:\Irvine`; adjust the path if necessary.

Open **x86 Native Tools Command Prompt for VS 2022**, navigate to the repository root using `cd /d`, and execute:

```bat
set "IRVINE=C:\Irvine"
if not exist bin mkdir bin
ml /nologo /c /coff /I"%IRVINE%" /Fobin\typinggame.obj typinggame.asm
link /nologo /SUBSYSTEM:CONSOLE /MACHINE:X86 /LIBPATH:"%IRVINE%" /OUT:bin\typinggame.exe bin\typinggame.obj Irvine32.lib kernel32.lib user32.lib
bin\typinggame.exe
```

Stop if assembly or linking reports errors. The executable in `bin` must be rebuilt after source changes. The `.inc` files are included by the main source file and should not be assembled individually.

## Smoke test before presenting

1. Choose Rookie, solve two phrases in lock 1, and verify lock 2 begins only after Space.
2. Type a wrong character, correct with Backspace, and verify with Enter.
3. Reboot after a loss or victory and confirm progress returns to zero.
4. Choose Nightmare and intentionally mistype; the rejected phrase must not return during that run.
5. Verify that timeout shows the selected difficulty's game-over message and the final stats.

Source-only update; the executable must be built and tested in the local Windows environment.

