<a id="top"></a>

<div align="center">
  <a href="README.md"><b>English</b></a> &nbsp;·&nbsp; <a href="README.tr.md">Türkçe</a>
</div>

<p align="center">
  <a href="images/00-banner.png">
    <img src="images/00-banner.png" alt="Zera UI — Action Bar, Buff/Debuff Tracking, Sets Cooldowns" width="100%">
  </a>
</p>

## What is Zera UI?

Zera UI is a combat HUD for **The Elder Scrolls Online** that keeps the information you need on the skill you are already watching. No extra window, no separate tracker to babysit — timers, stacks, buffs and proc states live on the icons and around the action bar.

| **Action Bar** | **Buff / Debuff Tracking** | **Sets & Cooldowns** |
|:---:|:---:|:---:|
| Skill timers, stacks, secondary timers, fake effects and ultimate charge. | Group buffs, class passives, toggles, filters, whitelists and Off Balance. | Ready loops, proc animations, wrong-bar warnings and set cooldown state. |

Buffs and debuffs can be filtered, hidden or whitelisted, so the HUD only shows what matters for your build.

[Install](#installation) &nbsp;·&nbsp; [User guide](UserGUIDE.md) &nbsp;·&nbsp; [Support](#support)

> [!NOTE]
> **Project status:** No critical bugs are currently known and the core features work. Zera UI has not been tested in every UI and setting combination in-game yet, so unexpected edge cases can still appear. If you find one, please report it via [GitHub Issues](../../issues), Discord or email.

### A personal project, grown by the community

Zera UI began as a personal HUD for one player. As more people asked for specific timers, set tracking and class-specific readouts, it grew module by module into the addon it is today. It is a **voluntary project with no monetization** — no subscriptions, no paid tiers, no ads. AI tools were used to help with code and visual assets; every feature is reviewed and tested by hand.

The visual language of the modules is inspired by **Hyperioxes**' UI work, used with permission. If you are looking for ESO builds and combat guides, visit [hyperioxes.com](https://hyperioxes.com).

## General preview

<p align="center">
  <img src="images/01-general-preview.gif" alt="Zera UI combat HUD in game" width="640">
</p>

The HUD in combat: action bar timers, tracked buffs and debuffs, group frames and resource bars. Zera UI keeps the information on the skills and around the action bar instead of opening another window.

## Stack tracking

When a stacked skill reaches its final stack, the icon pulses. This works for Arcanist's 3 Crux, Molten Whip's 3 stacks, and any skill with a configured stack threshold. The stack count stays visible in the corner, so you can see both the count and the "cast now" moment.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/02-stack-pulse.gif" alt="Max-stack pulse on Molten Whip" width="100%"><br>
  <sub><b>Max-stack pulse</b> — the icon glows when the last stack is ready.</sub>
</td>
<td align="center" width="50%">
  <img src="images/03-skill-stacks.png" alt="Skill stack counters" width="100%"><br>
  <sub><b>Multiple counters</b> — main timer, a purple stack badge and a green secondary counter.</sub>
</td>
</tr>
</table>

## Ulfsild ready state

When Ulfsild's Contingency is primed, a blue edge wraps the icon. After it triggers, the edge disappears and the remaining effect timer and fill take over — so you can see both "ready to proc" and "effect running" without looking at a buff bar.

<p align="center">
  <img src="images/04-ulfsild-ready.gif" alt="Ulfsild ready proc" width="360">
</p>

## Class and passive tracking

Class mechanics use the same visual language as skill timers. Arcanist mastery (A/F), Nothing Wasted, Landslide stacks and Vampire's Strike from the Shadows each get their own counter and expiry behavior. Ultimate-generation passives are also exposed as text, so you can read them without opening the character sheet.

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

Group buffs show how many allies each cast reached. The gold badge is the recipient count; the main timer keeps the duration. Works for Combat Prayer, Echoing Vigor, Igneous Weapons and other group effects.

<p align="center">
  <img src="images/09-group-buffs.png" alt="Group buff recipients" width="720">
</p>

## Toggle and Vampire tracking

Toggle effects such as Banner Bearer, Blood Frenzy and Vampire passives are tracked as toggles. A blue glow marks an active toggle, so you can tell at a glance whether the effect is on. The Vampire passive uses the same badge system for its remaining duration.

<p align="center">
  <img src="images/10-strike-from-the-shadows.gif" alt="Strike from the Shadows toggle" width="360">
</p>

## Ultimate and Overload

Overload gets a blue lightning ring while it is active, so it is instantly distinguishable from a normal ultimate. The current ultimate value is printed on the ultimate icon; the slotted ultimate's cost sits beside the bar and turns **green** when you can pay it and **red** when you cannot. A ready aura appears the moment the ultimate becomes castable.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/11-overload-ultimate.gif" width="100%" alt="Overload active"><br>
  <sub><b>Overload active</b> — blue lightning outside the gold charge arc</sub>
</td>
<td align="center" width="50%">
  <img src="images/12-ultimate.png" width="100%" alt="Ultimate cost"><br>
  <sub><b>Ultimate cost</b> — 206 available; 175 green, 250 red</sub>
</td>
</tr>
</table>

## Off Balance tracker

The Off Balance tracker follows your current target and shows the state that matters: the proc/wait window, active Off Balance, and immunity. The ring colour tells you which state you are in, so you know when to hold or commit your burst.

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

## Powerful Assault

With a Powerful Assault set slotted, Zera UI puts the PA duration and the number of players hit directly on the skill. The feature can be switched off. It works on Vigor and the other four Assault skills, not just Vigor. Open the PA visual editor with `/zera pa` to drag each value, set its font size or use Auto fitting, swap the two readouts, preview active and inactive states, and reset the layout.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/16-powerful-assault.png" width="100%" alt="Powerful Assault on Vigor"><br>
  <sub><b>On the skill</b> — PA timer, recipient count and Vigor timer</sub>
</td>
<td align="center" width="50%">
  <img src="images/17-pa-tracker.png" width="100%" alt="PA Tracker editor"><br>
  <sub><b>PA Tracker</b> — move values, font size, swap and preview</sub>
</td>
</tr>
</table>

## Skill tracking and effect IDs

Each slotted skill can have a main timer plus two independent secondary timers (lower left and lower right). Assign a different effect ID, duration and behaviour to each one. A chosen corner timer can move into the centre when the main countdown ends, so a shorter follow-up effect takes over the readable spot.

The built-in **Find the Effect ID** tool records a cast, lists the effects and lets you assign the right one to a slot. Thanks to **@SkullElf** — this feature was inspired by the **DebuffTracker** addon.

**More options** can disable every flash for a specific skill. **Fake Effect** lets you add a duration that is not reported by the game; the timer will always run when you cast the skill.

<table>
<tr>
<td align="center" width="68%">
  <img src="images/19-skill-tracking-panel.png" width="100%" alt="Skill tracking panel"><br>
  <sub><b>Skill Tracking</b> — custom IDs, positions, fake effects and the effect finder</sub>
</td>
<td align="center" width="32%">
  <img src="images/18-skill-secondary-timer.gif" width="100%" alt="Secondary timer"><br>
  <sub><b>Secondary timer</b> — main countdown and an independent corner timer</sub>
</td>
</tr>
</table>

## Set tracking

The set tracker shows when a set is ready to proc with a golden loop. When the set procs, a second combat animation plays. If the set is on the wrong bar, its icon greys out, so you can see why it is not firing.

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
  <sub><b>Wrong bar</b> — greyed out</sub>
</td>
</tr>
</table>

## Resource bars

Choose between **stacked**, **native** and **pyramid** resource bar layouts. The custom bars can be disabled completely if you prefer ESO's own resource bars.

<p align="center">
  <img src="images/23-custom-resource-bar.png" alt="Custom resource bars in game" width="100%">
</p>

<p align="center">
  <img src="images/24-resource-bars.png" alt="Stacked resource bars" width="640">
</p>

## Installation

> [!TIP]
> **Requirements:** The Elder Scrolls Online on PC/Mac and **LibAddonMenu-2.0** (revision 40 or later).

1. Download this repository (**Code → Download ZIP**) or the latest release.
2. Copy the **`ZeraUI`** folder into:
   `Documents/Elder Scrolls Online/live/AddOns/`
3. The manifest must be at `AddOns/ZeraUI/ZeraUI.txt` — do not nest a second `ZeraUI` folder.
4. Enable **Zera UI** and **LibAddonMenu-2.0** at character select.
5. In game, open **Settings → Addons → Zera UI** or type `/zeraset`. If the addon was already enabled, run `/reloadui`.

## Documentation

- **[English user guide](UserGUIDE.md)** — every setting, command and module.
- **[Türkçe kullanım rehberi](UserGUIDE.tr.md)** — tüm ayarlar, komutlar ve modüller.

## Credits and transparency

| Credit | Contribution |
| --- | --- |
| **[Hyperioxes](https://hyperioxes.com)** | Special thanks to **Hyperioxes** for kindly allowing me to take inspiration from his UI designs. His work has been a great source of inspiration while developing Zera UI. He also creates amazing builds and guides, which you can find on his website. |
| **@SkullElf** | The **Find the Effect ID** workflow was inspired by the **DebuffTracker** addon. |
| **AI tools** | Assistance with code and visual assets; every feature is reviewed and tested by hand. |
| **The ESO community** | Requests, feedback and testing that shaped the modules. |

Zera UI started as a personal project and grew through player requests. It is **free, voluntary and has no monetization**.

## Support

If something looks wrong, please report it. Include your Zera UI version, ESO version, a screenshot and, if possible, the exact steps to reproduce.

- **Discord:** `Zerakthion`
- **Email:** [selmanvural@outlook.com](mailto:selmanvural@outlook.com)
- **GitHub:** [Issues](../../issues) — use the **Report** template if available.

## Disclaimer

<p align="center"><sub>Zera UI is a free, fan-made addon. It is not affiliated with or endorsed by ZeniMax Online Studios. The Elder Scrolls Online and related assets are trademarks of ZeniMax Media Inc. Game icons and textures remain the property of their respective owners.</sub></p>

<p align="center"><sub>Made with care for the ESO community · <a href="#top">Back to top</a></sub></p>
