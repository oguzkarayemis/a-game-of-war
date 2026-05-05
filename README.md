# A Game of War — Godot P2P Edition

A digital, peer-to-peer multiplayer adaptation of Guy Debord's 1978 tabletop board game,  
**"A Game of War"** *(Le Jeu de la Guerre)*, built with **Godot Engine 4** and **WebRTC**.

---

## Download

> **v0.1.2-alpha** — First playable release. Requires an active internet connection for matchmaking.

| Platform | File | Notes |
|----------|------|-------|
| 🐧 Linux (x86_64) | `A_Game_of_War_linux.zip` | Extract, run `.x86_64` |
| 🪟 Windows (x86_64) | `A_Game_of_War_windows.zip` | Extract, run `.exe` |
| 🤖 Android | `A_Game_of_War.apk` | Enable "Install from unknown sources" |

**Linux / Windows:** Both archives contain two files — the executable and the WebRTC native library (`.so` / `.dll`). Keep them in the same folder. Do not move the executable without its library.

**Android:** Single `.apk` file. Install directly.

---

## How to Play

1. **Host (South):** Opens the app, clicks **"Host Game"**, and shares the 4-letter room code with the opponent.
2. **Client (North):** Opens the app, enters the code, clicks **"Join Game"**.
3. Both players are connected via WebRTC P2P. Deploy your units on your half of the board.
4. Click **"Finish Placement"** when your army is set. The battle begins when both are ready.

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="screenshots/Screenshot 1.png" width="480"/><br/><sub>Lobby — awaiting connection</sub></td>
    <td align="center"><img src="screenshots/Screenshot 2.png" width="480"/><br/><sub>Room created, waiting for opponent</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/Screenshot 3.png" width="480"/><br/><sub>Deployment phase — placing units</sub></td>
    <td align="center"><img src="screenshots/Screenshot 4.png" width="480"/><br/><sub>Full army deployed — communication lines visible</sub></td>
  </tr>
</table>

<p align="center">
  <img src="screenshots/Screenshot 5.png" width="960"/><br/>
  <sub>Battle underway — both armies on the board, North (silver) vs South (brass)</sub>
</p>


## Overview

Guy Debord, the French Marxist theorist and founder of the Situationist International, designed this game in 1965 (published 1977) to model the strategic logic of 18th-century Napoleonic warfare. Dice are absent by design: combat is resolved through pure power calculation, severed communication lines, and absolute strategic positioning.

This project reconstructs Debord's original fixed map within a **Brutalist / Industrial 3D aesthetic** and connects two players across the internet via **WebRTC P2P** — no dedicated game server required.

---

## Features

- **Deterministic Combat:** No RNG. Every engagement is resolved by summing the offensive and defensive strength of all units in range.
- **Communication Lines (BFS):** Units must maintain an unbroken line back to their Arsenal to act. Mountains block signals; Relay units propagate them.
- **WebRTC P2P Multiplayer:** Direct peer-to-peer connection brokered by a lightweight Node.js signaling server. Once connected, all game data flows directly between players.
- **Simultaneous Blind Deployment:** Both players deploy their armies independently. Neither side sees the other's formation until the battle begins.
- **Cross-Platform:** Linux, Windows, and Android. A Linux host can play against an Android client without modification.

---

## Building from Source

This is a standard Godot 4 project with a GDExtension dependency (WebRTC).

1. Install [Godot Engine 4.x](https://godotengine.org/).
2. Clone the repository.
3. Import `a-game-of-war/project.godot`.
4. Click **Play** — the Lobby scene will open.

The WebRTC native libraries are included under `webrtc/lib/`. No separate installation is required.

---

## Credits & Attribution

- **Rules & Game Design:** Alice Becker-Ho and Guy Debord, *A Game of War*, trans. Donald Nicholson-Smith, Atlas Press, 2007.
- **Development:** Coded autonomously by **Gemini** and **Claude** within the **Antigravity** agentic IDE environment, via collaborative pair-programming with the author.

---

## License

**GNU General Public License v3.0 (GPLv3)**. See `LICENSE` for full terms.  
You are free to study, fork, and redistribute this project. Any derivative work must remain open-source under the same terms.
