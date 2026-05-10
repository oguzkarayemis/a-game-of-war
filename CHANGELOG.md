# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [v0.1.5-alpha] - 2026-05-10

### Added
- **End-of-Turn Automatic Combat:** Combat is no longer triggered manually. After a player completes their 5 moves (or clicks "End Turn"), all engagements are resolved simultaneously. Attack power is summed from ALL friendly units in range of each enemy target (multi-unit combined assault).
- **Difference-Based Combat Formula:** Replaced the ratio-based system with Guy Debord's canonical rules: `Attack ≤ Defense` → Resist, `Attack = Defense + 1` → Forced Retreat, `Attack ≥ Defense + 2` → Destroyed.
- **Forced Retreat Mechanic:** Defenders forced to retreat move one square away from the attacker centroid. If all 8 surrounding squares are blocked (mountains, board edge, or ANY unit — friendly or enemy), the unit is destroyed.
- **Victory Conditions:** The game now ends when both of a faction's Arsenals are captured or destroyed. A victory overlay announces the winner.
- **Line of Sight (Bresenham):** Attack range now checks for mountain obstructions using the Bresenham line algorithm. Mountains between attacker and target block fire.
- **End Turn Button:** Players can voluntarily end their turn before using all 5 moves, triggering combat resolution immediately.
- **Enemy Info Display:** Clicking on an enemy unit now shows its stats (class, attack, defense, range, movement) in the status panel.
- **Lobby Solo Mode:** Added a "Solo Test" button in the lobby screen to test the game without a network peer. The player manually deploys the South army, while the North army is deployed randomly for local testing.
- **Custom Boot Splash:** Replaced the generic Godot logo with a custom dark-themed boot splash image.

### Fixed
- **Move Highlight Bug:** Fixed an issue where the valid move and unit selection highlight meshes were clipping inside the 0.2 unit high obsidian floor by properly adjusting their Y axis position.

### Changed
- **Movement Rules:** Units can no longer move onto enemy-occupied squares. Units can pass through friendly-occupied squares but cannot stop on them.
- **Turn Enforcement:** Players can now only act during their own turn. Clicking during the opponent's turn is ignored.

## [v0.1.4-alpha] - 2026-05-10

### Added
- **French Localization (Français):** Full French translation added to `localization.csv` by an anonymous contributor. French language option now available in the Lobby language selector.
- **Trilingual README:** `README.md` restructured into three language sections (English, Français, Türkçe) with anchor-based navigation at the top.

### Changed
- **`project.godot`:** Registered `localization.fr.translation` in the locale configuration.
- **`Lobby.gd`:** Added "Français" to the language dropdown; auto-selects French if the OS locale starts with `fr`.

## [v0.1.3-alpha] - 2026-05-08

### Changed
- **New Game Icon:** Updated `icon.svg` with a new design.
- **Developer Credit:** Added "Developer: Oğuz Karayemiş" label to the Lobby screen, fully localized in English and Turkish.
- **Updated Project Memory:** Marked all completed milestones in `BELLEK.md` roadmap.

## [v0.1.2-alpha] - 2026-05-04

### Added
- **WebRTC P2P Architecture & Cloud Signaling Server:** Replaced the legacy ENet local multiplayer with a full WebRTC P2P network implementation. Successfully integrated and deployed a dedicated Node.js signaling server to Render to enable global matchmaking. Bypassed internal Godot 4 `libdatachannel` bugs by manually invoking `create_offer()` during the handshake.

### Fixed
- **Mobile Double-Tap Issue:** Fixed a bug where placing a unit on mobile immediately undid the action due to Godot's "Emulate Mouse From Touch" causing double inputs. Handled by ignoring redundant touch events in favor of the emulated mouse button events.
- **Desktop Post-Deployment Unit Vanishing:** Fixed a bug where interacting with deployed units while waiting for the opponent's ready signal would trigger the undo mechanism, returning units to the hidden inventory. Map interactions are now locked when in the "Ready" state.

## [v0.1.1-alpha] - 2026-05-04

### Added
- **Multilingual Support (Localization):** Integrated Godot's built-in CSV translation system (`localization.csv`). All static UI texts, dynamic messages, and combat logs are now fully bilingual (English/Turkish). Added a dynamic language switch dropdown to the Lobby screen.

### Fixed
- **Fully Deterministic Combat (RNG Removed):** (Jules' contribution) Completely removed the `1D6` dice rolling mechanic from the combat system to strictly adhere to Guy Debord's original vision. Combat is now 100% deterministic based on power ratios, perfectly resolving P2P desync issues.
- **Static Turn Order:** (Jules' contribution) Removed the coin toss for turn order. The Host (South) now deterministically takes the first turn, fixing initial deployment desynchronization.

## [v0.1.0-alpha] - 2026-05-03

### Added
- **P2P Multiplayer Networking (ENet):** Replaced local hot-seat gameplay with a fully functional Peer-to-Peer architecture using Godot's ENet integration. Added `NetworkManager` Singleton to handle UDP connections.
- **Lobby Screen (`lobby.tscn`):** A minimalist Brutalist lobby allowing players to Host (South) or Join via IP (North).
- **Simultaneous Blind Deployment:** Both players now deploy their units independently and simultaneously. Symmetrical RPC synchronization begins only after both players click "Finish Placement".
- **Dynamic Camera Inversion:** The client (North player) camera is rotated 180 degrees so they can view the board from their natural perspective.
- **Dark Industrial Aesthetic:** Upgraded materials from bright silver to Obsidian/Anthracite. Added a dramatic central `SpotLight3D` and ambient color to emphasize metallic reflections.
- **3D Coordinate System:** Implemented an engraved 3D label system for grid coordinates (A-T on the Y-axis, 1-25 on the X-axis) to facilitate tactical communication.
- **Mobile Compatibility:** Added `InputEventScreenTouch` support and `canvas_items` stretch mode to allow cross-play testing between Android devices and Linux PCs.
- **Global Cursor Fix:** Implemented a universal `CursorFix` Autoload to handle hardware cursor disappearance on Linux/Wayland, while dynamically hiding it on mobile platforms.
