# Real-Time Robot Control in Ada

This project demonstrates real-time programming concepts using the **Ada** programming language and the **Webots** robot simulator. It features two distinct scheduling models: **Event-Driven Scheduling** for manual control and **Periodic Scheduling** for autonomous line following and obstacle avoidance.

---

## 🚀 Project Overview

The project is divided into two main architectural implementations for an e-puck robot:

### Part 1: Event-Driven Manual Control
- **Goal:** Control the robot using keyboard directional keys while ensuring it never crosses a black line.
- **Architecture:** Uses a **Protected Object** (`Event`) to synchronize communication between an `EventDispatcherTask` and a `MotorControlTask`.
- **Key Features:**
  - Event-driven polling (10ms) to detect state changes[cite: 136].
  - Interrupt-like behavior using Ada entries and guards (`when signalled`).

### Part 2: Periodic Autonomous Line Follower
- **Goal:** Simultaneously follow a black line and maintain a constant distance from obstacles.
- **Architecture:** Implements **Periodic Scheduling** with multiple tasks running at different frequencies:
  - `LineFollowingTask` (50Hz).
  - `DistanceTask` (33Hz).
  - `MotorControlTask` (50Hz).
- **Key Features:**
  - **Shared Data Object:** Uses a protected object to safely pass motor commands between tasks without race conditions.
  - **Safety Override:** The distance task can override movement if an obstacle is detected.

---

## 📽️ Demonstrations

### Autonomous Line Following (Part 3)
[![Line Follower Demo](https://img.youtube.com/vi/ZsX1Lbx_nKc/0.jpg)](https://youtu.be/ZsX1Lbx_nKc)
*Description: The robot uses three ground-facing light sensors to calculate steering and distance sensors to avoid collisions.*

### Event-Driven Manual Control (Part 2)
[![Manual Control Demo](https://img.youtube.com/vi/lAR3xL5RBVA/0.jpg)](https://youtu.be/lAR3xL5RBVA)
*Description: Demonstrating the keyboard control and the safety logic that prevents the robot from crossing black boundaries.*

---

## 🛠️ Technical Stack
- **Language:** Ada (Real-Time features)
- **Simulator:** Webots 2020b
- **Key Ada Features:** Tasks, Protected Objects, `delay until`, Pragma Priority.

## 📋 How to Run
1. Open Webots and load `e-puck/worlds/e-puck_line.wbt`.
2. Compile the Ada project:
   ```bash
   gnatmake src/main.adb
   ```
3. Start the Webots simulation and then run the generated main.exe.