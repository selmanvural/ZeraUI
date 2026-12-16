<a id="top"></a>

# Zera UI · Changelog

[Türkçe](CHANGELOG.tr.md) · [Addon overview](README.md) · [User guide](UserGUIDE.md) · [Download v1.2.16](https://github.com/selmanvural/ZeraUI/releases/latest)

## v1.2.16

- **Duration fill:** Fixed Ulfsild's Contingency (including Bloody Contingency) and Fetcher Infection not showing the green timer fill during their active countdown after triggering (while keeping it hidden during the ready/armed glow), and kept active duration fills visible when skills temporarily darken while sprinting, looking away, or low on resources.
- **Mist Form & Bolt Escape:** Fixed Blood Mist stopping after its 4-second Fatigue debuff instead of tracking the full 20-second duration, and added 4-second Fatigue timer tracking for Mist Form, Elusive Mist and Bolt Escape morphs alongside their stack counts.
- **Weapon & bar availability:** Replaced manual weapon-line and elemental-variant tables with ESO's native `CanAbilityBeUsedFromHotbar` check across active and inactive bars (including Scribing skills and Werewolf abilities slotted on non-werewolf bars, which now properly darken and no longer play the press animation), refreshed only on slot or equipment changes.
- **Destruction Staff icons:** Fixed inactive-bar Destruction Staff skills and ultimates reverting to generic icons when switching to another weapon (e.g., Dual Wield on front bar with an Inferno Staff on back bar), preserving elemental icons and active Skill Styles across bar swaps and staff changes without affecting class proc morphs.
- **Sul-Xan's Torment:** Added a dedicated horizontal soul-lifetime bar directly under the icon while keeping the main icon focused solely on the 30-second buff.
- **Localized target & duration matching:** Switched target-type classification and tooltip second-unit matching to prefer ESO's native `GetString(SI_...)` client constants while keeping fallback and collision guards intact.
- **Attribute bar text:** Fixed resource numbers shifting downward and losing vertical alignment on Default and Custom flat attribute bars as font size or face changed; labels now use ESO's native single-line auto-sizing centered directly on the bar, and the 10–28 text size slider is no longer silently capped at 19 pt (while still auto-shrinking to fit narrow bars).
- **Quickslot & Ultimate meters:** Rebuilt the circular meter ring and fill textures with smoother anti-aliased bevels, a crisp thin black outer border, and a clean pure-black semi-transparent unfilled track, and refined default Quickslot, Ultimate, secondary Ultimate, hotkey and active-bar arrow positioning.

## v1.2.15

- **Traveling Knife:** Fixed Warrior's Opportunity (5s) and Assassin's Misery (10s) timers sometimes not appearing on cast, especially in groups when another player already applied the debuff or during recasts and target switches.

## v1.2.14

- **Stampede:** Fixed the ground AoE timer not starting when charging onto your current target, and prevented early target death or recasts from clearing the remaining 15-second countdown.

## v1.2.13

- **Curved resource bars:** Added an option to swap Magicka and Stamina on the curved layout, placing Magicka on the upper arc and Stamina (along with its regeneration, dodge and mount markers) on the lower arc.
- **Fonts & badges:** Refined Rajdhani outlines, added native outline + shadow text styles (with Thick outline + shadow as the new default), and centered icon timers and enlarged stack/corner badges inside skill slots.

## v1.2.12

- **Golden Loop:** Removed unwanted stack glows and gold badges from non-proc skills across classes, while preserving appropriate expiry warnings and 3-Crux proc glows.
- **Necromancer Siphon:** Added an optional corpse-ready Golden Loop (enabled by default) with Skull priority and corpse tracking across weapon swaps. Detonating Siphon glows whenever a corpse is available; Mystic and Shocking Siphon glow near or after expiry.
- **Siphon & Power Lash:** Each cast now plays an instant Golden Loop exit animation and the glow returns if another corpse or charge is available.

## v1.2.11

- **Corpse-required skills:** Fixed icon darkening when the native Action Bar is hidden. Icons brighten as soon as a corpse becomes available.
- **Ground AoE timers:** Fixed missing or disappearing timers for Boneyard, Wall of Elements, Caltrops, Liquid Lightning, Spear Shards, Stampede, Endless Hail, Cleansing Ritual and other ground abilities.

## v1.2.1

- **Corpse-required skills:** Fixed icon darkening for Necromancer corpse-required skills and Templar Repentance, including Vengeance variants.
- **Grim Focus & morphs:** Golden Loop and gold stack badges now activate at 4 stacks for Relentless Focus and 5 for Grim Focus and Merciless Resolve. Cast feedback is instant and the glow returns if another bow proc is ready.
- **Werewolf:** Restored Brutal Pounce / Brutal Carnage Bleed tracking (1–3 stacks, 12/22/32 seconds) across morph switches and targets, including when looking away. Removed obsolete Ruinous Scythe stack tracking.

## v1.2.0

- **Full PC-Gamepad support:** All combat HUD widgets and Default, Custom and Curved resource bars now work in Gamepad mode, with seamless Keyboard ↔ Gamepad switching and native Xbox/PlayStation button icons.
- **HUD customization:** Edit Mode, Preview, Tracking Studio, skill tooltips and supported native prompt movers now work in PC-Gamepad mode.
- **Performance:** Reduced unnecessary processing, memory allocations and game API calls.
- **Skill timers:** Fixed disappearing timers during rapid casts, bar swaps, recasts and buff overrides. Improved Frozen Colossus tracking and preserved timers, charges and stacks across temporary bars.
- **Last-target tracking:** With the option enabled, DoTs and debuffs retain both timers and stacks when looking away, until expiry or target death.
- **Golden Loop:** Improved Flame Lash / Power Lash Off Balance feedback and Molten Whip animations; removed Molten Whip's green duration fill.
- **Action Bar & settings:** Fixed Lucent Citadel puzzle and other cooldown greyouts, Traveling Knife debuff tracking, per-skill visual overrides, Ulfsild's Contingency in Gamepad mode and localization issues.

## v1.1.96

- **General bug fixes.**

## v1.1.95

- **Taunt tracking:** Removed unnecessary stack badges and fixed timers and enemy counts when another player takes over a taunt or the target dies.
- **Golden Loop:** Fixed spent-stack glows and repeated entry animations on weapon swaps. Unavailable skills no longer interrupt ready glows unless the weapon is wrong.
- **Molten Whip:** Full-stack casts now trigger the exit animation immediately. Loops ending on the inactive bar disappear without a delayed exit animation.
- **Stacked skills:** Removed extra after-expiry Golden Loops from stacked skills.
- **Group buffs:** Recipient counts remain accurate when another source refreshes the same Major/Minor buff.
- **Gorethief:** Ready glow and flash now appear only at 10 stacks.
- **Roaring Opportunist + Jorvuld's Guidance:** Fixed the duration bonus being applied twice.
- **Spaulder of Ruin:** Now counts allies currently affected by your aura (up to 6).
- **Symphony of Blades:** Added 18-second cooldown tracking.
- **Oakensoul Ring:** Automatically displays a single skill bar when equipped.
- **Edit Mode & Attribute Bars:** Fixed the color picker closing unexpectedly and a login/scene-change error when Default Attribute Bar glow removal is enabled.

## v1.1.94

- **Anthelmir's Construct:** Added 10-second cooldown and 5-second armor reduction tracking, including the 5-second cooldown reduction when touching the axe.
- **Stack-consuming sets:** Gorethief and similar sets reset spent stacks immediately without incorrectly clearing refreshed buffs.
- **Maintenance:** Internal code cleanup and reliability improvements.

## v1.1.93

- **Warden portals:** Fixed Frozen Gate, Frozen Device and Frozen Retreat counts and repeated expiry flashes when multiple portals are placed.
- **Shield charges:** Recasting Shimmering Shield or Annulment no longer wipes fresh charges.
- **Crystal Weapon:** Recasting preserves all three charges and the six-second timer.
- **Carve:** Improved stack accuracy across bosses and adds.

## v1.1.92

- **Build swaps:** Fixed old skill stacks and glows carrying over to newly equipped skills when switching builds (including Wizard's Wardrobe).
- **Major/Minor buffs:** Personal cast timers survive an external refresh of the same buff while still clearing on genuine expiry or removal.

## v1.1.91

- **HUD layering:** Combat widgets no longer overlap addon and game windows such as Wizard's Wardrobe.
- **Cast Bar:** Improved vertical text alignment and added a text offset slider.
- **Golden Loop:** Added an adjustable after-expiry glow duration (0–10 seconds, default 1 second).
- **Smoother animations:** Upgraded Golden Loop to 128 frames (~111 FPS at default speed), with no additional rendering calls.

## v1.1.9

- **Skill readability:** Unavailable active-bar skills now stay colored while dimmed, matching ESO's native style.
- **Appearance:** Added unavailable skill brightness and opacity sliders and expanded the inactive icon opacity range.
- **Channel Bar:** Added Drain / Fill direction options.
- **Golden Loop:** Inactive-bar glow is enabled by default for new profiles.

## v1.1.8

- **Stack tracking:** Removed unnecessary polling for Crystal Weapon, Bound Armaments and Grim Focus while preserving immediate stack updates and reload recovery.
- **General performance:** Reduced repeated timer formatting, API calls and redundant hotbar refreshes; improved native ESO integration and Banner Bearer tracking.

## v1.1.7

- **Performance & compatibility:** Reduced combat processing spikes and unnecessary HUD updates, improved ESOUI compliance, and updated the LibAddonMenu dependency.

## v1.1.6

- **Active bar position:** Choose Default, Top or Bottom for the active weapon bar, with live Edit Mode and Preview support.
- **Hide idle skills:** Optionally hide idle inactive-bar slots while keeping active timers, stacks, procs and animations visible.
- **Golden Loop redesign:** New radiant gold borders, entry bursts and exit shockwaves for skills and set cooldowns.
- **Proc feedback:** Crystal Fragments now triggers Golden Loop; consuming supported procs plays an immediate exit shockwave.
- **Performance:** Improved effect timer, font and animation efficiency.
- **Stability:** Fixed sample icon flashes, proc-glow flicker, auxiliary counts and Preview/hidden-slot cleanup.

## v1.1.5

- **Active bar on top:** Optional automatic positioning on weapon swaps.
- **Single-bar layouts:** Werewolf and other single-bar skill rows are centered between Potion and Ultimate.
- **Native HUD movers:** Added movable interaction prompts, tutorial tips and NPC dialogue/quest windows in Edit Mode.
- **Compatibility:** Optional AbilityIconsFramework support for skill, Ultimate and Quickslot icons.
- **Resource bars:** Disabled low-health warnings while dead; improved native bar restoration, layout transitions and Quickslot updates.
- **Cast Bar:** Improved queued casts, GCD timing, rapid bar swaps, interruptions and Meditate toggles.
- **Combat tracking:** Fixed group buff counts after resurrection, Synergy alerts, Crystal Weapon, Off Balance and multiple set trackers including Huntsman's Warmask, Turning Tide and Z'en.
- **Edit Mode & Studio:** Improved Preview, dragging, resets, native prompt positioning, tracking controls and Turkish localization.

## v1.1.4

- **Combat HUD performance:** Optimized action bar rendering, skill tracking, Cast Bar, resource bars and effect widgets. In a 30-second dummy benchmark, total addon Lua time fell by 28.7% (592.93 ms → 422.67 ms).
- **Synergy compatibility:** Full coexistence with BSC's Advanced Synergy 2.3.8 without disabling Zera UI Synergy.
- **Reliability:** Improved cast queuing, raid tracking, Off Balance, Power Lash, Class Mastery, Quickslot and Preview behavior; cleaned up unused code.

## v1.1.3

- **HUD efficiency:** Reduced unnecessary updates across action bars, buff/debuff grids, target and group counters, Quickslot, Cast Bar, Ultimate and Set Cooldowns.
- **Power Lash:** Improved charge and duration accuracy during fast weaving and animation cancels; spent charges show the remaining cooldown in red.
- **Preview:** Fixed the sample Cast Bar remaining visible after disabling and re-enabling the addon.

## v1.1.2

- **SavedVariables reset:** Updating to v1.1.2 resets HUD positions, appearance, filters, custom tracking rules and the settings keybind. Reconfigure your layout after updating.
- **Native HUD:** Fixed restoration of ESO's Action Bar, Attribute Bars and buff/debuff containers when switching layouts or disabling Zera UI.
- **Cast Bar:** Fixed consecutive and queued cast timers.
- **Edit Mode:** Fixed color picker interactivity, dragging, arrow offsets and custom UI-scale alignment for interaction prompts and Leave Now.
- **Tracking & Studio:** Improved Off Balance, target ownership, input hints and validation.
- **Performance:** Reduced redundant HUD monitoring, combat effect allocations and layout updates.

## v1.1.1

- **Edit Mode:** Switch Attribute Bar modes directly from HUD Overview, Inspector or context menus, with Settings synchronization and Cancel support.
- **HUD editing:** Improved native context menus, widget selection, drag cancellation, reset behavior and interaction prompt positioning.
- **Settings & tracking:** Fixed default resets, layout refreshes, set ready sounds and Studio/Effect Finder behavior; removed the unused font comparison dialog.

## v1.1.0

- **Interactive HUD Editor & Live Inspector:** Redesigned Edit Mode with a HUD element list, live customization, alignment grid, arrow nudging, resizing, context menus and complete Save/Cancel support.
- **Unified resource bars:** Improved Default, Custom and Curved resource bars with consistent shield, trauma, healing and low-health warnings.
- **Set tracking:** Automatic Perfected set recognition, No-Proc Cyrodiil detection and Jorvuld's Guidance duration scaling.
- **Settings:** Simplified the menu into six sections and moved widget styling to Edit Mode. Removed the unused Action Bar outside-combat toggle; Set Cooldown and Effect Grid options remain.
- **Action Bar & Class Mastery:** Fixed bar-swap flicker and stack-gated skill darkening; improved subclassing and localized tracking, including Landslide and Inexorable Descent.
- **Sets:** Improved Turning Tide, Spaulder of Ruin, Bloodlord's Embrace, Roaring Opportunist, Huntsman's Warmask, Magma Incarnate and ready sounds.
- **Resource bars & UI:** Fixed Curved Bar visibility, shields, mount icons, native bar restoration, UI scaling and Studio/Settings issues.
- **Performance:** Reduced combat, gear and boss-tracking overhead and unnecessary widget updates.

## v1.0.3

- **Curved resource bars:** Added health, stamina and magicka arcs with stamina regeneration ticks, dodge fatigue/mount stamina and post-dodge stamina markers.
- **Flame Lash / Power Lash:** Added green Off Balance and red immunity timers, with Power Lash charges and Golden Loop.
- **Appearance:** Added a Gapless bright core Overload ring and inside/outside Potion count positions.
- **HUD behavior:** Buff/debuff grids now use independent switches. Improved native Action Bar hiding, inactive-bar appearance and 60-second effect handling.
- **Skill tracking:** Improved Ulfsild's Contingency, Traveling Knife, Bolt Escape, taunt counts, icon flicker and Off Balance.
- **Sets & settings:** Improved Z'en counting, localized set detection, Spectre's Eye and Hex Siphon reload tracking, reset behavior and grid direction.
- **Performance:** Reduced target effect scans and Synergy, cast, dodge and taunt processing.

## v1.0.2

- **HUD options:** Added Classic, Large, Left and Double active-bar arrows, class Ultimate-generation cooldown font size and movable Leave Now warning.
- **Powerful Assault:** Added a group coverage counter with the earliest expiry timer.
- **Improvements:** General performance and bug fixes.

## v1.0.1

- **Action Bar & HUD:** Fixed Werewolf keybinds, Synergy positioning, skill dimming, duration fills, incorrect GCD timers, empty Potion glow and resource alignment; increased default Ultimate duration font size to 24.
- **Werewolf:** Improved Blood Hunger, Bloody Gnash and Ferocious Roar tracking, redesigned Rampage Fury/Ultimate rings and added Skill Tracking support.
- **Skill tracking:** Improved Grim Focus morphs, Crystal Fragments, Crystal Weapon, Bound Armaments, Haunting Curse phase indicators, Daedric Mines, Conjured Ward, Runeblade, Off Balance and Siphoning Attacks.
- **Set tracking:** Corrected Roar of Alkosh's 10-second timer and icon; removed its incorrect cooldown and unnecessary CD labels.

## v1.0.0

- Initial public release of **Zera UI** for The Elder Scrolls Online (action bar timers, stacks, cast bar, buff/debuff grids, Off Balance tracker, resource bars, set cooldown tracking, synergy alert, Skill Tracking Studio, and Edit Mode).

## Required dependency

**[LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu-2.0.html)** (revision 43 or later).
