<div align="center">

<img src="docs/banner.svg" alt="Southeast Shopping Mall — 8086 Assembly billing system banner" width="100%">

# Southeast Shopping Mall

### Smart Super Shop Billing System in 8086 Assembly

A menu-driven supermarket cashier simulation built with **8086 Assembly**, **EMU8086**, and **DOS interrupts** — browse categories, build a cart, generate a bill, apply a discount code, and play the lucky-number game.

[![8086 Assembly](https://img.shields.io/badge/8086-Assembly-0b2a4a?style=for-the-badge)](#technologies)
[![EMU8086](https://img.shields.io/badge/Emulator-EMU8086-065f46?style=for-the-badge)](#how-to-run)
[![DOS Interrupts](https://img.shields.io/badge/DOS-INT%2021H%20%2F%2010H-0369a1?style=for-the-badge)](#dos-interrupts-used)
[![License](https://img.shields.io/badge/License-Apache--2.0-blue?style=for-the-badge)](LICENSE)

[How to run](#how-to-run) · [Features](#features) · [Products](#product-catalogue) · [Flow](#program-flow) · [Interrupts](#dos-interrupts-used)

</div>

---

<img src="images/ai-generated-microprocessor-illustration.svg" alt="AI-generated illustration of an 8086 shopping mall billing terminal — not a real photo or screenshot" width="100%">

<p align="center"><em>AI-generated illustration — not a real photo or screenshot.</em></p>

## Overview

This academic microprocessor project simulates a small supermarket checkout in a DOS text console. The customer chooses a department, selects a product and quantity, keeps shopping or checks out, and receives an itemised final bill.

It was built to practise:

- 8086 Assembly and register manipulation
- DOS and BIOS interrupts
- Conditional branching and loops
- String handling and console input/output
- Arrays, arithmetic, and basic game logic

## Features

- **Three departments** — Stationery, Dairy, and Chocolate
- **11 products** with predefined prices in Tk
- **Quantity selection** from 1 to 5 per product
- **Cart tracking** for up to 10 purchased entries, with product names and quantities shown on the bill
- **Itemised bill** with total, discount, and final amount
- **Discount code** — bills of at least **50 Tk** can use `SEU10` for **10% off** (integer Tk)
- **Lucky game** — guess a number from 1 to 9; a correct guess reduces the bill by 1 Tk, a wrong guess adds 2 Tk
- **Input recovery** — invalid menu, quantity, shopping, and game choices are rejected and re-prompted instead of corrupting the cart or bill

## Product catalogue

| Department | Product | Price |
| --- | --- | ---: |
| Stationery | Pen | 2 Tk |
| Stationery | Notebook | 3 Tk |
| Stationery | Pencil | 2 Tk |
| Stationery | Highlighter | 3 Tk |
| Dairy | Milk | 5 Tk |
| Dairy | Cheese | 6 Tk |
| Dairy | Butter | 6 Tk |
| Chocolate | Kitkat | 2 Tk |
| Chocolate | DairyMilk | 3 Tk |
| Chocolate | KinderJoy | 6 Tk |
| Chocolate | Snickers | 5 Tk |

## Program flow

```mermaid
flowchart TD
    A[Main menu] --> B[Stationery]
    A --> C[Dairy]
    A --> D[Chocolate]
    A --> G[Generate bill]
    B --> E[Select product]
    C --> E
    D --> E
    E --> F[Quantity 1-5]
    F --> H{More shopping?}
    H -->|Yes| A
    H -->|No| G
    G --> I{Total at least 50 Tk?}
    I -->|Yes| J[Enter discount code]
    I -->|No| K[Final amount]
    J --> K
    K --> L{Play lucky game?}
    L -->|Yes| M[Guess 1-9]
    L -->|No| N[Exit]
    M --> O[Updated bill]
    O --> N
```

## Sample console output

```text
======================================
         Southeast Shopping Mall
             Tejgaon,Dhaka
======================================
**************************************
             WELCOME BACK
**************************************
1. Stationery
2. Dairy
3. Chocolate
4. Generate Bill
---------------------------------------
Choice :
```

## Technologies

- 8086 Assembly Language
- EMU8086 emulator
- DOS interrupts (`INT 21H`) and BIOS video interrupt (`INT 10H`)

## DOS interrupts used

| Interrupt | Purpose |
| --- | --- |
| `INT 10H AH=00H` | Set text mode / clear screen |
| `INT 21H AH=09H` | Print a `$`-terminated string |
| `INT 21H AH=01H` | Read one character with echo |
| `INT 21H AH=02H` | Print one character |
| `INT 21H AH=2CH` | Get system time for the lucky number |
| `INT 21H AH=4CH` | Exit the program |

## How to run

1. Install and open **EMU8086**.
2. Open [`seu_mall.asm`](seu_mall.asm) in EMU8086.
3. Compile the program.
4. Run it in the emulator.
5. Use the number keys to move through the menus.

> The source is a DOS `.COM`-style program (`org 100h`), so it needs EMU8086 or a compatible DOS environment — it does not run directly as a modern Windows/Linux executable.

## Project structure

```text
Microprocessor-project/
├── seu_mall.asm                                      # Complete 8086 program
├── README.md                                         # Project documentation
├── LICENSE                                           # Apache License 2.0
├── docs/
│   └── banner.svg                                    # README banner
└── images/
    └── ai-generated-microprocessor-illustration.svg  # AI-generated illustration
```

## Logic notes

The billing values are stored as words and printed as three-digit amounts, so a full cart can correctly reach 300 Tk instead of overflowing a byte or being truncated to two digits. The cart stops at its 10-entry array limit, the discount code is read completely before it is checked, and the lucky number is generated in the same 1–9 range the prompt asks for.

## Limitations and future improvements

- Product names and prices are hard-coded in the assembly source.
- Quantity is a single digit from 1 to 5.
- Bills are not saved between runs.
- Possible extensions: more categories, bill history, multi-digit quantities, coloured console output, file/database support, and an admin panel.

## Author

**Abid Hasan** — CSE student, Southeast University

[![Portfolio](https://img.shields.io/badge/Portfolio-abidhasan27.me-0b2a4a?style=flat-square)](https://abidhasan27.me)
[![GitHub](https://img.shields.io/badge/GitHub-hasan2733-181717?style=flat-square&logo=github)](https://github.com/hasan2733)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Abid%20Hasan-0a66c2?style=flat-square&logo=linkedin)](https://www.linkedin.com/in/abid-hasan-592083282)

## License

Licensed under the [Apache License 2.0](LICENSE).
