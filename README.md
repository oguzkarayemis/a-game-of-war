# A Game of War (Kriegspiel) - P2P Godot Edition

A digital, peer-to-peer (P2P) multiplayer adaptation of Guy Debord's 1978 tabletop board game, **"A Game of War"** (Le Jeu de la Guerre), built with **Godot Engine 4**.

## Overview
Guy Debord, the French Marxist theorist and founder of the Situationist International, designed this game to simulate the strategic, tactical, and communication mechanics of 18th-century warfare (specifically Napoleonic). The game strips away the randomization of dice, focusing purely on deterministic combat, lines of communication, and absolute strategy.

This project revives Debord's original map and ruleset within a modern, **Brutalist/Industrial 3D aesthetic**, and connects players seamlessly via Godot's built-in **ENet UDP architecture**.

## Features
*   **Deterministic Combat:** No dice, no RNG. Combat is resolved purely by calculating the offensive and defensive strength of units in range.
*   **Communication Lines (BFS):** Units must maintain an unbroken line of communication to their Arsenals to fight and move efficiently. Mountains block signals; Relays extend them.
*   **P2P Multiplayer (ENet):** Play natively over LAN or the Internet without needing a dedicated server.
*   **Simultaneous Blind Deployment:** Both players deploy their armies symmetrically and secretly. The battle only reveals itself when both are ready.
*   **Cross-Platform:** PC (Linux/Windows) and Mobile (Android) compatible.

## Installation & Running
This is a standard Godot 4 project.
1. Download [Godot Engine 4.x](https://godotengine.org/).
2. Import the `a-game-of-war/project.godot` file.
3. Click **Play** to start the Lobby.

### How to play Multiplayer:
1. **Player 1 (South):** Clicks "Host Game". 
2. **Player 2 (North):** Enters Player 1's IP address and clicks "Join Game".
3. Deploy your units on your side of the board (Rows A-J for North, K-T for South).
4. Click "Finish Placement" when your strategy is set.

## Credits & Attribution
*   **Rules & Game Design:** Based entirely on *Alice Becker-Ho and Guy Debord, A Game of War, trans. Donald Nicholson-Smith, Atlas Press, 2007*.
*   **Development:** Coded autonomously by **Gemini 3.1 Pro** within the **Antigravity** agentic IDE environment, via collaborative pair-programming with the user.

## License
This project is licensed under the **GNU General Public License v3.0 (GPLv3)**. See the `LICENSE` file for details. You are free to study, fork, and modify the code, but any distributed derivative works must also be open-source and non-proprietary.
