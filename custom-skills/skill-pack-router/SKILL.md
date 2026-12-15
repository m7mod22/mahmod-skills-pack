---
name: skill-pack-router
description: Use when a task clearly needs a domain pack (KiCad/PCB, PCB pipeline, embedded/firmware, ROS2/robotics, Qt/QML, security/CI/perf, architecture/APIs/ADRs, or skill authoring) that is not currently active, to ask the user before enabling it.
---

# Skill Pack Router

Optional domain skills are managed in toggleable packs via `skill-pack` (`~/.config/skill-packs.json`) to save always-loaded prompt tokens.

## Domain Packs
- **`kicad`**: KiCad layout, high-current/high-speed rules, SPICE/EMC simulation, BOM & JLCPCB/LCSC/DigiKey/Mouser fab checks (`kicad-core`, `kicad-10-workflow`, `kicad-highcurrent`, `kicad-highspeed`, `kicad-newpart`, `kicad-rf-lowpower`, `pcb-routing-best-practices`, `kicad`, `spice`, `emc`, `bom`, `datasheets`, `jlcpcb`, `lcsc`, `digikey`, `mouser`, `element14`, `pcbway`)
- **`pcb-pipeline`**: End-to-end schematic & PCB generation/checking pipeline (`pcb-setup`, `project-init`, `circuit-design`, `component-preparing`, `component-selecting-CN`, `component-selecting-JP`, `draw-schematic`, `check-schematic`, `draw-pcb`, `check-pcb`, `pcb-release`)
- **`embedded`**: Embedded microcontroller, firmware-to-schematic sanity checks, telemetry & sensor calibration (`embedded-micro`, `embedded-triage`, `kicad-schematic`, `read-telemetry`, `sensor-calibration`)
- **`ros2`**: ROS 2 nodes, launch files, systemd bringup, robotics testing (`robot-bringup`, `robotics-testing`, `ros2-engineering-skills`)
- **`qt`**: Qt6 C++, QML, Qt UI design (`qt-cpp-review`, `qt-qml-review`, `qt-qml`, `qt-ui-design`)
- **`security`**: Security hardening, constraints, observability, performance, CI/CD (`security-and-hardening`, `constraint-driven-development`, `observability-and-instrumentation`, `performance-optimization`, `ci-cd-and-automation`)
- **`architecture`**: Specs, source-driven docs, API contracts, ADRs, migrations, git/release workflows (`spec-driven-development`, `source-driven-development`, `api-and-interface-design`, `documentation-and-adrs`, `deprecation-and-migration`, `git-workflow-and-versioning`)
- **`meta`**: Finding, creating, or auditing skills (`find-skills`, `skill-creator`, `skill-collision-audit`)

## Protocol
1. When a user request clearly belongs to one of the domains above and those skills are not active in your current skill list, **ask the user** in plain language if they want you to enable that pack (e.g., *"This task touches KiCad / PCB layout — do you want me to enable the `kicad` skill pack?"*).
2. Only run `skill-pack enable <pack>` if the user says yes (and remind them to start a new conversation if they want the newly enabled skills loaded into the system prompt, or read the needed `SKILL.md` directly for the current session).
