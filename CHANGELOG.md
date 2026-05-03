# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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
