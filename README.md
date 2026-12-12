<a id="top"></a>

<div align="center">
  <a href="README.md"><b>English</b></a> &nbsp;·&nbsp; <a href="README.tr.md">Türkçe</a>
</div>

<p align="center">
  <a href="images/00-banner.png">
    <img src="images/00-banner.png" alt="Zera UI — combat HUD for The Elder Scrolls Online" width="100%">
  </a>
</p>

<p align="center">
  <strong><a href="https://github.com/selmanvural/ZeraUI/releases/latest">Download ZeraUI v1.2.16</a></strong> &nbsp;·&nbsp;
  <a href="UserGUIDE.md">User guide</a> &nbsp;·&nbsp;
  <a href="CHANGELOG.md">Changelog</a> &nbsp;·&nbsp;
  <a href="https://www.esoui.com/downloads/info7-LibAddonMenu-2.0.html">LibAddonMenu-2.0</a>
</p>

<p align="center">
  <sub>PC / MAC &nbsp;·&nbsp; KEYBOARD &amp; GAMEPAD &nbsp;·&nbsp; v1.2.16</sub>
</p>

## What is Zera UI?

Zera UI is a modular combat HUD for **The Elder Scrolls Online**, built around high-readability action bar timers, stack and passive telemetry, configurable buff/debuff grids, unified resource bars, and native set cooldown tracking.

| **Action Bar** | **Buff / Debuff Tracking** | **Sets & Cooldowns** |
| :---: | :---: | :---: |
| Primary & corner timers, stack badges, cast bar, custom rules, and ultimate charge. | Group buff counters, class passives, toggles, whitelist/blacklist grids, and Off Balance. | Ready loops, proc animations, bar-mismatch indicators, and native set suppression awareness. |

[Install](#installation) &nbsp;·&nbsp; [User guide](UserGUIDE.md) &nbsp;·&nbsp; [Changelog](CHANGELOG.md) &nbsp;·&nbsp; [Support](#support)

> [!NOTE]
> **Project status:** Actively maintained for ESO API 101051. Bug reports and edge cases are welcome via Discord or [email](mailto:selmanvural@outlook.com).

### About the project

Zera UI began as a personal combat HUD and grew into a public, community-maintained release. It is completely free with no monetization. AI tools assisted with development and visual assets.

Visual direction was inspired by **Hyperioxes**' UI, with permission ([hyperioxes.com](https://hyperioxes.com)).

## General preview

<p align="center">
  <img src="images/01-general-preview.gif" alt="Zera UI combat HUD in game" width="640">
</p>

Live combat layout featuring the action bar, buff and debuff grids, set tracking, and custom resource bars.

## Interactive HUD Editor

Layout and visual styling are handled directly on screen through the **Interactive HUD Editor**. Every active module can be positioned, resized, aligned to a snap grid, and styled in real time—including typography, outlines, spacing, bar modes, and color schemes—backed by transactional preview and rollback.

<p align="center">
  <img src="images/25-edit-mode-overview.jpg" alt="Zera UI Interactive HUD Editor overview" width="100%">
</p>

<table>
<tr>
<td align="center" width="33%">
  <img src="images/26-edit-mode-panel.png" width="100%" alt="Edit Mode panel and HUD Elements list"><br>
  <sub><b>Edit Mode panel</b> — coordinate readout, snap grid, and active HUD Elements index.</sub>
</td>
<td align="center" width="33%">
  <img src="images/27-edit-inspector.png" width="100%" alt="Live widget Inspector panel"><br>
  <sub><b>Live Inspector</b> — real-time sizing, typography, layout, and color controls.</sub>
</td>
<td align="center" width="33%">
  <img src="images/28-edit-context-menu.png" width="100%" alt="Floating Nudge Bar and right-click context menu"><br>
  <sub><b>Nudge Bar &amp; context menu</b> — pixel-precision alignment, centering, and scoped resets.</sub>
</td>
</tr>
</table>

All visual edits remain synchronized with the streamlined 6-section Settings panel and apply without altering unrelated saved preferences.

## Stack tracking

Stack-driven abilities trigger a ready pulse at their configured threshold (such as 3 Crux or 3 Molten Whip stacks) while keeping the live count legible in the corner badge.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/02-stack-pulse.gif" alt="Max-stack pulse on Molten Whip" width="100%"><br>
  <sub><b>Max-stack pulse</b> — threshold readiness cue on the ability icon.</sub>
</td>
<td align="center" width="50%">
  <img src="images/03-skill-stacks.png" alt="Skill stack counters" width="100%"><br>
  <sub><b>Multi-counter overlay</b> — primary timer, stack badge, and secondary counter.</sub>
</td>
</tr>
</table>

## Ulfsild ready state

Ulfsild's Contingency displays a blue ready frame while primed and transitions to the active effect timer and progress fill once triggered.

<p align="center">
  <img src="images/04-ulfsild-ready.gif" alt="Ulfsild ready proc" width="360">
</p>

## Class and passive tracking

Dedicated telemetry covers Class Mastery and build passives—including Arcanist Mastery (A/F), Nothing Wasted, Landslide / Inexorable Descent, Strike from the Shadows, and ultimate-generation passives—automatically reconciling across Subclassing swaps and skill respecs without requiring a UI reload.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/05-arcanist-mastery.png" width="100%" alt="Arcanist mastery"><br>
  <sub><b>Arcanist</b> — A/F mastery timers</sub>
</td>
<td align="center" width="50%">
  <img src="images/06-nothing-wasted.png" width="100%" alt="Nothing Wasted"><br>
  <sub><b>Necromancer</b> — Nothing Wasted</sub>
</td>
</tr>
<tr>
<td align="center" width="50%">
  <img src="images/07-landslide.png" width="100%" alt="Landslide stacks"><br>
  <sub><b>Dragonknight</b> — Landslide stacks</sub>
</td>
<td align="center" width="50%">
  <img src="images/08-strike-from-the-shadows-1s.png" width="100%" alt="Strike from the Shadows"><br>
  <sub><b>Vampire</b> — Strike from the Shadows</sub>
</td>
</tr>
</table>

## Group buffs

Shared group buffs such as Combat Prayer, Echoing Vigor, and Igneous Weapons pair the primary effect timer with a gold recipient counter.

<p align="center">
  <img src="images/09-group-buffs.png" alt="Group buff recipients" width="720">
</p>

## Toggle and Vampire tracking

Active toggles such as Banner Bearer and Blood Frenzy display a blue active aura, while timed Vampire passives maintain an independent countdown.

<p align="center">
  <img src="images/10-strike-from-the-shadows.gif" alt="Strike from the Shadows toggle" width="360">
</p>

## Ultimate and Overload

The ultimate module displays live charge, readiness glow, and per-bar cost indicators (**green** when castable, **red** when insufficient). Active Overload adds a blue lightning ring around the charge arc, with an optional **Gapless bright core** halo style.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/11-overload-ultimate.gif" width="100%" alt="Overload active"><br>
  <sub><b>Overload active</b> — blue lightning ring around the charge arc</sub>
</td>
<td align="center" width="50%">
  <img src="images/12-ultimate.png" width="100%" alt="Ultimate cost"><br>
  <sub><b>Ultimate cost</b> — 206 available; 175 ready (green), 250 short (red)</sub>
</td>
</tr>
</table>

## Active bar arrow

Four configurable indicator styles distinguish the active weapon bar:

- **Classic** — compact default arrow.
- **Large** — proportional arrow scaled with the action bar.
- **Left** — gold accent strip and large indicator on the left edge.
- **Double** — symmetric gold accent strips and indicators on both sides.

Quickslot and Ultimate offsets automatically clear larger arrow styles only where overlap would occur, leaving custom positions untouched. Choose **Active bar position** (*Default (Front top)*, *Active bar on top* or *Active bar on bottom*) to keep your active bar fixed on either row on every swap, and optionally enable **Hide idle skills on inactive bar** so only inactive-bar skills with active timers, stacks, toggles, procs or warning animations stay visible. Werewolf and single-bar forms automatically center the skill row between Potion (`Q`) and Ultimate (`R`).

## Off Balance tracker

A dedicated target widget tracks the full Off Balance cycle across ready/proc window, active duration, and immunity phases with distinct color-coded rings.

<table>
<tr>
<td align="center" width="33%">
  <img src="images/13-offbalance-wait.png" width="100%" alt="Off Balance wait"><br>
  <sub><b>Wait / proc</b></sub>
</td>
<td align="center" width="33%">
  <img src="images/14-offbalance-active.png" width="100%" alt="Off Balance active"><br>
  <sub><b>Active</b> — 2.8s</sub>
</td>
<td align="center" width="33%">
  <img src="images/15-offbalance-immunity.png" width="100%" alt="Off Balance immunity"><br>
  <sub><b>Immune</b> — 13s</sub>
</td>
</tr>
</table>

## Flame Lash and Power Lash

Flame Lash tracks the target's Off Balance state and your own Power Lash charges and cooldown:

- **Power Lash** — shows up to 5 remaining charges, the countdown of the 20-second activation window, and the gold ready loop. Charges and remaining active time are read directly from the game, without counting skill uses.
- **Power Lash cooldown** — if all charges are used early, the remaining time until Power Lash can be triggered again is shown in red, without the gold loop or stack counter. Switching targets does not reset this cooldown.
- **Off Balance** — once the Power Lash cooldown ends, the target's remaining Off Balance duration is shown in green together with the gold ready loop while Flame Lash can trigger Power Lash, transitioning seamlessly into Power Lash on cast.
- **Immunity** — the target's Off Balance immunity countdown is shown in red when the Power Lash cooldown ends.

## Powerful Assault

Tracks per-member buff ownership directly from game effect events, displaying the active recipient ratio (e.g., **11/12**) and earliest expiration timer on the set icon while preserving individual timers on Assault abilities.

## Skill tracking and effect IDs

Each slotted ability supports a primary timer and two independent corner timers with configurable effect IDs, durations, fallback rules, optional center promotion on expiry, flash overrides, and manual cast-triggered timers (**Fake Effect**).

The integrated **Effect Finder** captures effects during casts for rapid rule assignment (workflow inspired by **@SkullElf**'s **DebuffTracker**).

<table>
<tr>
<td align="center" width="68%">
  <img src="images/19-skill-tracking-panel.png" width="100%" alt="Skill tracking panel"><br>
  <sub><b>Skill Tracking Studio</b> — custom IDs, timer slots, fake effects, and effect finder</sub>
</td>
<td align="center" width="32%">
  <img src="images/18-skill-secondary-timer.gif" width="100%" alt="Secondary timer"><br>
  <sub><b>Secondary timer</b> — primary countdown paired with an independent corner timer</sub>
</td>
</tr>
</table>

## Set tracking

Equipped combat sets display a gold readiness loop, active proc animation, and desaturated off-bar state. Perfected variants and No-Proc Cyrodiil suppression resolve natively via ESO API 101051, Jorvuld's Guidance automatically scales supported Major buff durations by +40%, and release sets (e.g., Turning Tide) account for normal, critical, blocked, and shielded hits.

<table>
<tr>
<td align="center" width="33%">
  <img src="images/20-set-coral-proc.gif" height="210" alt="Set ready"><br>
  <sub><b>Ready</b> — golden loop</sub>
</td>
<td align="center" width="33%">
  <img src="images/21-set-combat-animation.gif" height="210" alt="Set proc animation"><br>
  <sub><b>Proc</b> — combat animation</sub>
</td>
<td align="center" width="33%">
  <img src="images/22-set-off-bar.png" height="210" alt="Set on wrong bar"><br>
  <sub><b>Inactive bar</b> — desaturated</sub>
</td>
</tr>
</table>

## Resource bars

Default, Custom, and Curved resource bars run on a unified `AttributeCore` engine supporting **stacked**, **native**, **pyramid**, and **curved** layouts, with clean native bar restoration and suppressed duplicate warning animations.

The **curved** layout flanks the character with a left health arc and right stamina/magicka arcs, adding:

- **Regeneration tick bar** — 2-second stamina tick indicator covering active regeneration (green), paused regeneration during block or sprint (red), and imminent-tick warning (yellow → orange).
- **Dodge fatigue** — stack progression from yellow (1) to red (5) with an outer decay arc (switches to mount stamina while mounted).
- **Dodge threshold marker** — projects post-dodge stamina and highlights red when a dodge cannot be afforded.

<p align="center">
  <img src="images/23-custom-resource-bar.png" alt="Custom resource bars in game" width="100%">
</p>

<p align="center">
  <img src="images/24-resource-bars.png" alt="Stacked resource bars" width="640">
</p>

## Installation

> [!TIP]
> **Requirements:** The Elder Scrolls Online (PC / Mac — Keyboard & PC-Gamepad) and **[LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu-2.0.html)** (r43+).

1. [Download ZeraUI v1.2.16](https://github.com/selmanvural/ZeraUI/releases/latest) and extract into `Documents/Elder Scrolls Online/live/AddOns/` so the manifest sits at `AddOns/ZeraUI/ZeraUI.txt`.
2. Enable **Zera UI** and **LibAddonMenu-2.0** in Add-Ons.
3. Access configuration in game via `/zeraset` or **Settings → Addons → Zera UI**.

## Documentation

- **[English user guide](UserGUIDE.md)** — complete reference for settings, modules, and slash commands.
- **[Türkçe kullanım rehberi](UserGUIDE.tr.md)** — tüm ayarlar, modüller ve sohbet komutları.

## Credits

| Credit | Contribution |
| --- | --- |
| **[Hyperioxes](https://hyperioxes.com)** | UI design inspiration, used with permission. |
| **@SkullElf** | The **Find the Effect ID** workflow was inspired by the **DebuffTracker** addon. |
| **AI tools** | Assistance with code and visual assets. |
| **Friends** | Feedback and feature suggestions. |

## Support

For bug reports, include your Zera UI version, ESO version, a screenshot, and reproduction steps.

- **Discord:** `Zerakthion`
- **Email:** [selmanvural@outlook.com](mailto:selmanvural@outlook.com)
- **GitHub:** [Issues](../../issues)

## Disclaimer

<p align="center"><sub>Zera UI is a free, fan-made addon. It is not affiliated with or endorsed by ZeniMax Online Studios. The Elder Scrolls Online and related assets are trademarks of ZeniMax Media Inc. Game icons and textures remain the property of their respective owners.</sub></p>

<p align="center"><sub><a href="#top">Back to top</a></sub></p>
