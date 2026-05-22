# Smart Super Shop Billing System (8086 Assembly)

## Overview

This project is a menu-driven **Smart Super Shop Billing System** developed using **8086 Assembly Language** in **EMU8086**.

The program simulates a small supermarket cashier system where customers can:

* Browse product categories
* Purchase products
* Generate bills
* Apply discount codes
* Play a lucky game for rewards

The project was built as an academic learning project to practice:

* 8086 Assembly Language
* DOS Interrupts
* Conditional branching
* Loops and arithmetic operations
* String handling
* User input/output

---

# Features

## Product Categories

The system contains multiple shopping categories:

* Stationary
* Dairy
* Chocolate

Each category contains multiple products with predefined prices.

---

## Billing System

The program can:

* Take product quantity input
* Calculate subtotal
* Calculate total bill
* Apply discount
* Generate final bill

---

## Discount System

If the total bill is greater than or equal to 50 Tk, users can apply a discount code.

### Discount Code

```text
SEU10
```

The code provides:

```text
10% Discount
```

---

## Lucky Game Zone

After bill generation, users can play a small guessing game.

### Reward System

* Correct Guess → 1 Tk Reduced
* Wrong Guess → 2 Tk Added

A pseudo-random number is generated using DOS system time interrupt.

---

# Technologies Used

* 8086 Assembly Language
* EMU8086 Emulator
* DOS Interrupts (INT 21H, INT 10H)

---

# DOS Interrupts Used

| Interrupt      | Purpose              |
| -------------- | -------------------- |
| INT 21H AH=09H | Print String         |
| INT 21H AH=01H | Take Character Input |
| INT 21H AH=2CH | Get System Time      |
| INT 21H AH=4CH | Exit Program         |
| INT 10H        | Clear Screen         |

---

# Project Structure

```text
Main Menu
│
├── Stationary Section
├── Dairy Section
├── Chocolate Section
│
├── Quantity Input
├── Bill Generation
├── Discount System
├── Lucky Game Zone
│
└── Final Bill Output
```

---

# Sample Console Output

```text
========================================
        SOUTHEAST SHOPPING MALL
             Tejgaon, Dhaka
========================================
[1] Stationary
[2] Dairy
[3] Chocolate
[4] Generate Bill
----------------------------------------
Enter Choice :
```

---

# How To Run

## Using EMU8086

1. Open EMU8086
2. Create a new ASM file
3. Paste the source code
4. Compile the program
5. Run the emulator

---

# Learning Objectives

This project helped practice:

* Menu-driven programming
* Arithmetic operations in Assembly
* Register manipulation
* User interaction using DOS interrupts
* Conditional logic and branching
* Basic game logic implementation

---

# Future Improvements

Possible future improvements:

* Add more product categories
* Store bill history
* Multi-digit quantity input
* Better random number generation
* Colored console interface
* Database/file support
* Admin panel

---

# Author

**Abid Hasan**
* CSE Student
* Southeast University
