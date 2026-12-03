# Escape the CPU 2.0
Thomas Do and Madison Sujanani - CSE3120 Contest 2

An escape room built on the Contest 1 MASM/Irvine32 typing game. A corrupted AI has trapped the player inside a CPU. Breach three locks: Authentication, System Corruption, and Critical Breach.

## How to play
Choose Rookie, Engineer, or Nightmare. Press Space to start each lock. Type the displayed phrase exactly and press Enter. Rookie and Engineer allow corrections using Backspace; Nightmare discards a prompt immediately after a wrong character or incorrect submission. Complete the required phrases before the lock timer expires. R reboots and lets you select a mode again; Q exits.

## Implementation
- 44 unique, null-terminated ASCII phrases, arranged in three disjoint pools (12, 12, 20).
- `PickUnusedPhrase` counts unused entries, chooses a random rank, and scans for that rank. A displayed phrase is marked used even if the player fails. Flags reset only on a new game. An exhausted pool ends the run rather than selecting forever.
- `SetLockBudget` scans the current pool with `Str_length`. The fixed budget in milliseconds is `baseMs + maxLength * targetPerLock * msPerChar + (currentLock - 1) * 10000`. A failed attempt does not extend the timer.
- `GetLockElapsed` handles midnight wrap; `AddLockElapsed` accumulates time across all three locks, excluding inter-lock screens. WPM uses correct submitted characters divided by total active time.
- ASCII console graphics, cursor-preserving live countdown, colored character feedback, and difficulty-specific game-over messages are implemented with Irvine32 and the Win32 console API.

## Build
Use the existing 32-bit MASM/Irvine32 environment. Copy the ASM and seven INC files together into the existing source directory; keep the existing project/build configuration. Rebuild rather than relying on the old executable in `bin/`.

## Smoke test before presenting
1. Choose Rookie, solve two phrases in lock 1, and verify lock 2 begins only after Space.
2. Type a wrong character, correct with Backspace, and verify with Enter.
3. Reboot after a loss or victory and confirm progress returns to zero.
4. Choose Nightmare and intentionally mistype; the rejected phrase must not return during that run.
5. Verify that timeout shows the selected difficulty's game-over message and the final stats.

Source-only update; the executable must be built and tested in the local Windows environment.
