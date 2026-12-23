Assignment 2

A. Overview

This program uses the SASM debugger to look directly at registers and memory. It does four things: loads data of different sizes into 8/16/32/64-bit registers to show how sub-registers alias and how zero-extension works, and also checks special registers like RIP, RSP, and RFLAGS; tries out register, immediate, direct memory, register-indirect, based-indexed, and indexed-with-displacement addressing on an array of 64-bit integers; triggers the ZF, CF, SF, and OF flags with arithmetic operations and analyzes what happens; and performs 8-bit AND, OR, XOR, and NOT, storing the results in memory.

B. Registers

General-purpose registers

The old GPRs can be accessed at different widths that overlap in the same 64-bit register:

| 64-bit | Lower 32 | Lower 16 | High 8 (bits 8–15) | Low 8 (bits 0–7) |
| :--- | :--- | :--- | :--- | :--- |
| `RAX` | `EAX` | `AX` | `AH` | `AL` |
| `RBX` | `EBX` | `BX` | `BH` | `BL` |
| `RCX` | `ECX` | `CX` | `CH` | `CL` |
| `RDX` | `EDX` | `DX` | `DH` | `DL` |

Starting from `mov rax, 0x123456789ABCDEF0`, changing smaller parts gives:

| Step | Instruction | `RAX` after | What happened to upper bits |
| :--- | :--- | :--- | :--- |
| 1 | `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` | initial value |
| 2 | `mov al, 0x55` | `0x123456789ABCDE55` | upper 56 bits kept |
| 3 | `mov ax, 0x1122` | `0x123456789ABC1122` | upper 48 bits kept |
| 4 | `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` | **upper 32 bits cleared** |

Special-purpose registers

| Register | Role |
| :--- | :--- |
| `RIP` | Address of the next instruction to fetch and run. |
| `RFLAGS` | Status flags (`ZF`, `CF`, `SF`, `OF`, etc.) updated by ALU operations. |
| `RSP` | Top of the current stack. `PUSH`/`CALL` decrease it, `POP`/`RET` increase it. |
| `RBP` | Base of the current stack frame, used for local variables and arguments. |
| `CS`, `DS`, `SS`, `ES` | Segment selectors. Base is fixed at `0` in 64-bit mode; user programs don't change them. |

`RIP` during execution: `RIP` advances by the byte length of each executed instruction or jumps to the target address on a branch, call, or return. Screenshots stored in docs/screenshots: screenshots 1-3

C. Addressing modes

Register and immediate

```nasm
mov rax, rbx      ; register -> register
mov rcx, 100      ; immediate -> register
mov rdx, 0x1234   ; immediate -> register
```

- Register addressing: both operands are registers; data moves inside the CPU
- Immediate addressing: the source is a constant encoded in the instruction bytes. An immediate can only be a source, never a destination

Memory addressing

The program uses:

```nasm
numbers dq 10, 20, 30, 40, 50
```

Effective address formula:

```text
Effective Address = Base + (Index * Scale) + Displacement
```

Here Base (`RBX`) is the start address of `numbers`, Index (`RCX`) is the element index, Scale (`8`) is the size of one `dq` element in bytes, and displacement is a constant byte offset.

| Mode | Instruction(s) | Effective address | Element | Variable | Value |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Direct memory | `mov rax, [numbers]` | `numbers + 0` | `numbers[0]` | `direct_result` | `10` |
| Register indirect | `lea rbx, [numbers]` / `mov rax, [rbx]` | `RBX` | `numbers[0]` | `indirect_result` | `10` |
| Based-indexed | `mov rcx, 2` / `mov rax, [rbx + rcx*8]` | `RBX + 16` | `numbers[2]` | `based_indexed_res` | `30` |
| Displacement | `mov rax, [rbx + 8]` | `RBX + 8` | `numbers[1]` | `disp_second_elem` | `20` |
| Indexed + disp | `mov rcx, 1` / `mov rax, [rbx + rcx*8 + 8]` | `RBX + 16` | `numbers[2]` | `disp_third_elem` | `30` |
| Indexed + disp | `mov rcx, 2` / `mov rax, [rbx + rcx*8 + 16]` | `RBX + 32` | `numbers[4]` | `disp_fifth_elem` | `50` |

Screenshot stored in docs/screenshots: screenshot 4

D. Processor flags

`RFLAGS` records arithmetic status after `ADD` and `SUB`. `MOV` does not change flags.

- ZF (bit 6): `1` when the result is `0`.
- CF (bit 0): `1` on unsigned carry out of the MSB, or unsigned borrow.
- SF (bit 7): copies the MSB of the result.
- OF (bit 11): `1` when a signed operation overflows the signed range.

Results

| Operation | Width | Result | ZF | CF | SF | OF |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| `25 - 25` | 64-bit | `0` | `1` | `0` | `0` | `0` |
| `3 - 5` | 16-bit | `0xFFFE` | `0` | `1` | `1` | `0` |
| `127 + 1` | 8-bit | `0x80` | `0` | `0` | `1` | `1` |

What each result means

In `25 - 25` the result is `0` so only `ZF = 1`. In 16-bit `3 - 5` the result is `0xFFFE` (`-2` signed / `65534` unsigned): the unsigned borrow sets `CF = 1` and the MSB sets `SF = 1`, while `OF = 0` since `-2` fits in signed 16-bit. In 8-bit `127 + 1`, the result is `0x80` (`-128` signed / `128` unsigned): two positives yield a negative (`OF = 1`, `SF = 1`) while `CF = 0` since unsigned `128` fits in 8 bits. The CPU sets both independently `CF` catches unsigned carry/borrow, while `OF` catches signed overflow.

Screenshots stored in docs/screenshots: screenshots 5-7

E. Bitwise operations

Using `bit_a = 0x3C` (`00111100b`) and `bit_b = 0x0F` (`00001111b`) in `AL`:
| Operation | A | B | Result | Variable |
| :--- | :--- | :--- | :--- | :--- |
| `AND` | `0x3C` | `0x0F` | `0x0C` (`00001100`) | `and_result` |
| `OR` | `0x3C` | `0x0F` | `0x3F` (`00111111`) | `or_result` |
| `XOR` | `0x3C` | `0x0F` | `0x33` (`00110011`) | `xor_result` |
| `NOT` | `0x3C` | — | `0xC3` (`11000011`) | `not_result` |

- AND: `1` only where both bits are `1`. Upper nibble masked off.
- OR: `1` where at least one bit is `1`. Combines all active bits.
- XOR: `1` only where bits differ.
- NOT: flips every bit.
- Why `NOT` doesn't touch flags:** the x86 ISA defines `NOT` as leaving `RFLAGS` unchanged, unlike `AND`/`OR`/`XOR`, which update `ZF`, `SF`, `PF` and clear `CF`/`OF`. This lets you invert masks without disturbing existing comparison flags.

Screenshot stored in docs/screenshots: screenshot 8

F. Build and run

Setup: SASM, NASM, mode `x64`, source `src/register_analyzer.asm`.
1. Open SASM, check Settings → Build → NASM and x64.
2. Open `src/register_analyzer.asm`.
3. Build → Build this (`Ctrl+F9`).
4. Set breakpoints on the `nop` lines after each block.
5. Debug → Debug (`F5`).
6. Open Registers and Memory panels to inspect values.
7. Step with Step over (`F10`) or Continue (`F5`).

G. What I learned

Registers are really overlapping slices of the same 64-bit storage and details like 32-bit write zero-extension matter when you mix operand sizes. Watching `RIP`, `RSP`, and `RFLAGS` change in SASM turned abstract ideas like effective address calculation into real byte offsets which is exactly how high-level languages access arrays in memory. The hardest part was matching operand sizes and setting breakpoints right after arithmetic instructions before the next operations changed `RFLAGS`. I fixed that by isolating each test with explicit `nop` inspection points.