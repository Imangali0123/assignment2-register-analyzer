# Assignment 2: Register and Memory Operations Analyzer

## A. Project Overview
This NASM x86-64 program shows how the processor works with registers, memory and flags. It covers register sizes, addressing modes, the ZF, CF, SF and OF flags, and the AND, OR, XOR and NOT instructions. All results are checked in the SASM debugger.

## B. Register Organization

**General-purpose registers** (RAX, RBX, RCX, RDX, RSI, RDI, RBP, RSP, R8–R15) hold data and addresses. RSP and RBP are formally in this group but are normally reserved for the stack.

| 64-bit | 32-bit | 16-bit | High 8 | Low 8 |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

The smaller names are parts of the same register, not separate storage.

| Step | RAX |
|---|---|
| load 0x123456789ABCDEF0 | 123456789ABCDEF0 (EAX=9ABCDEF0, AX=DEF0, AH=DE, AL=F0) |
| mov al, 0x55 | 123456789ABCDE55 |
| mov ax, 0x1122 | 123456789ABC1122 |
| mov eax, 0xAABBCCDD | 00000000AABBCCDD |

Writing to AL, AH or AX keeps the other bits. Writing to EAX clears bits 63–32: x86-64 defines 32-bit writes to zero-extend, so the new value does not depend on the old upper half, which also helps the CPU avoid a false dependency.

Note: loading `byte_data` into AL after `value_a` replaces the low byte of RAX, so RAX changes from 0x64 to 0x3A.

### Special-purpose registers

| Register | Purpose |
|---|---|
| RIP | Address of the next instruction |
| RFLAGS | Status and control flags |
| RSP | Top of the stack |
| RBP | Base of the current stack frame |
| CS | Code segment |
| DS | Data segment |
| SS | Stack segment |
| ES | Extra segment |

RIP and RFLAGS are special registers that are not used as ordinary operands. In 64-bit mode the bases of CS, DS, SS and ES are treated as zero, and the program does not modify them.

RIP increases by the length of each executed instruction, so the step is not constant. Jumps, calls and returns load a new address into it.

![Registers before modification](docs/screenshots/registers_before.png)
![Registers after modification](docs/screenshots/registers_after.png)
![RIP and RSP](docs/screenshots/rip_rsp.png)

## C. Addressing Modes

| Mode | Example | Meaning |
|---|---|---|
| Register | `mov rax, rbx` | Operand is in a register |
| Immediate | `mov rcx, 100` | Constant is part of the instruction |
| Direct memory | `mov rax, [numbers]` | Address given by a label |
| Register indirect | `mov rax, [rbx]` | Address is in a register |
| Based-indexed | `mov rax, [rbx + rcx*8]` | Base plus scaled index |
| Displacement | `mov rax, [rbx + 8]` | Base plus constant offset |

In `mov rax, rbx` the destination is RAX and the source is RBX. In `mov rcx, 100` and `mov rdx, 0x1234` the destinations are RCX and RDX and the sources are constants. A register operand is read from the CPU; an immediate is encoded in the instruction itself.

**Effective address = base + index × scale + displacement.** The base is the start of the array (RBX), the index is the element number (RCX), the scale is the element size (8 bytes for `dq`), and the displacement is a fixed offset.

| Instruction | Offset | Element | Value |
|---|---|---|---|
| `[rbx]` | 0 | numbers[0] | 10 |
| `[rbx + 8]` | 8 | numbers[1] | 20 |
| `[rbx + rcx*8]`, rcx=2 | 16 | numbers[2] | 30 |
| `[rbx + rcx*8 + 8]`, rcx=1 | 16 | numbers[2] | 30 |
| `[rbx + rcx*8 + 16]`, rcx=2 | 32 | numbers[4] | 50 |

The source uses `default rel` and loads the array address with `lea`.

![Memory access](docs/screenshots/memory.png)

## D. Processor Flags
- **ZF**: the result is zero.
- **CF**: an unsigned carry or borrow happened.
- **SF**: a copy of the result's most significant bit.
- **OF**: the signed result does not fit in the operand.

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 − 25 | 0 | 1 | 0 | 0 | 0 |
| 3 − 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

- 25 − 25 gives exactly zero, so ZF=1.
- 3 − 5: as unsigned numbers, 3 is smaller than 5, so a borrow is needed (CF=1). Bit 15 of 0xFFFE is 1 (SF=1). As signed numbers the answer −2 is correct, so OF=0.
- 127 + 1: the signed 8-bit range is −128…127. The result 0x80 means −128, so OF=1 and SF=1. As unsigned numbers 128 fits in 8 bits, so CF=0.

Unsigned carry (CF) and signed overflow (OF) are independent: they answer the same question for two different interpretations of the bits.

![ZF](docs/screenshots/flag_zf.png)
![CF and SF](docs/screenshots/flag_cf_sf.png)
![OF](docs/screenshots/flag_of.png)

## E. Bitwise Operations

| Operation | Operand A | Operand B | Result |
|---|---|---|---|
| AND | 0x3C (00111100) | 0x0F (00001111) | 0x0C (00001100) |
| OR | 0x3C (00111100) | 0x0F (00001111) | 0x3F (00111111) |
| XOR | 0x3C (00111100) | 0x0F (00001111) | 0x33 (00110011) |
| NOT | 0x3C (00111100) | — | 0xC3 (11000011) |

- **AND** gives 1 only if both bits are 1. Bits 2 and 3 stay set.
- **OR** gives 1 if at least one bit is 1. Bits 0–5 are set.
- **XOR** gives 1 if the bits differ. Bits 0, 1, 4 and 5 differ.
- **NOT** inverts every bit.

AND, OR and XOR update the flags (CF and OF are cleared). NOT is defined by the architecture to leave all flags unchanged.

![AND](docs/screenshots/and.png)
![OR](docs/screenshots/or.png)
![XOR](docs/screenshots/xor.png)
![NOT](docs/screenshots/not.png)

## F. Instructions to Compile and Run
- Environment: SASM with NASM, mode **x64** (Settings → Build).
- Source file: `src/register_analyzer.asm`
1. Open the file in SASM.
2. Press **Ctrl+F9** to build and **F9** to run.
3. Set breakpoints on the `nop` lines and press **F5** to debug.
4. Enable **Debug → Show registers** and **Show memory**.

## G. Reflection
This assignment helped me understand that AL, AX, EAX and RAX are parts of one register. Changing AL or AX keeps the other bits, but writing to EAX clears the upper half of RAX. Addressing modes showed me how to reach data in memory: the program takes the start of the array and adds the element index multiplied by 8. The flags describe the result of an operation. The examples 3 - 5 and 127 + 1 showed that unsigned carry and signed overflow are different things.

Bitwise operations are useful in practice: AND can check or clear bits, OR can set them, XOR can toggle them, and NOT inverts a value, for example when working with permissions or device settings. One difficulty for me was the SASM debugger, because the register window is available only while debugging. I learned to set breakpoints and inspect the state right after each instruction.
