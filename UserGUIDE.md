# Zera UI · User guide

[Türkçe](UserGUIDE.tr.md) · [Addon overview](README.md)

## Install and open the HUD

Install **LibAddonMenu-2.0 (revision 40 or later)** and place the `ZeraUI` folder in `Documents/Elder Scrolls Online/live/AddOns/`. The manifest should be `AddOns/ZeraUI/ZeraUI.txt`, not inside a second nested folder. Enable both addons at character select. In keyboard mode, open **Settings → Addons → Zera UI** or type `/zeraset`.

Outside combat, preview a skill bar with `/zera preview`; run it again to return to live values. In Edit Mode select a widget, drag it or enter coordinates, then **Save** or **Cancel**. Greyed-out options depend on a parent switch. Buff/debuff switches linked to ESO Combat settings follow the game in both directions.

## Quick workflows

- **Corner timers:** Skill bar → Timers & text → Corner timer. Change X, Y or font size to see both sample values beside the slider. Positive X moves right; positive Y moves down.
- **Powerful Assault:** `/zera pa` opens a sample icon. Drag a value, or click two values in succession to swap them. Click a selected value again to cancel. **Auto** fits its font to the position; the preview switch compares PA active and inactive.
- **Custom timers:** `/zera track` opens Skill Tracking. Choose a bar and skill, record an effect with the finder, then assign its ID to the center or either lower corner. Test the rule and save it. A skill can have up to three entries; automatically managed skills can reserve a position.

## Contents

- [01  GENERAL](#section-01)
- [02  SKILL BAR](#section-02)
- [03  ANIMATIONS](#section-03)
- [04  HUD WIDGETS](#section-04)
- [05  TRACKING](#section-05)
- [06  SETS](#section-06)
- [07  BUFFS & DEBUFFS](#section-07)
- [08  TOOLS](#section-08)
- [Chat commands](#commands)

<a id="section-01"></a>

## 01  GENERAL

| Setting | What it does |
| --- | --- |
| **Language / Dil** | Select the menu language, then reload the UI. **Choices:** English, Türkçe. |
| **Enable Zera UI** | Enables the custom HUD and trackers. Off restores the original ESO controls where Zera UI owns them. |
| **Hide ESO's original action bar** | Native keybinds and casting remain available. |
| **Toggle HUD preview** | Inspect the HUD with sample values outside combat. |
| **Unlock HUD / Edit Mode** | Move the HUD or individual widgets visually. |
| **HUD scale** | Changes the size of the entire Zera UI HUD. Individual widget scales remain available. **Range:** 0.5–1.6. |
| **Move HUD together (linked)** | On: drag any HUD element to move the entire addon. Off: drag each element independently. |
| **Edit snap grid (pixels)** | During Edit Mode, positions snap to this grid. Set 0 for unrestricted placement. **Range:** 0–20. |
| **Font family** | ESO fonts work without setup. Rajdhani Bold and SemiBold require their respective .slug files; missing fonts fall back to Univers 67. **Choices:** Rajdhani Bold, Rajdhani SemiBold, Univers 67, Univers 57. |
| **Compare ESO native fonts** | Shows ESO and Rajdhani fonts at equal size. Missing Rajdhani falls back to Univers 67. |
| **Reset appearance to defaults** | Restore HUD colors, sizes, positioning and animations. Custom skill tracking rules remain intact. |

<a id="section-02"></a>

## 02  SKILL BAR

### Layout

| Setting | What it does |
| --- | --- |
| **Skill icon size** | Changes the size of each skill icon on both weapon bars. **Range:** 36–96. |
| **Horizontal skill spacing** | Changes the horizontal gap between neighboring skill icons. **Range:** 0–20. |
| **Vertical bar spacing** | Changes the vertical gap between the two weapon bars. **Range:** 0–24. |
| **Show active bar arrow** | Shows the arrow that identifies which weapon bar is currently active. |
| **Show keybind labels** | Show Q, 1–5 and R labels without changing keybinds. |
| **Keybind font size** | Changes the size of the Q, 1–5 and R key labels without changing the bindings. **Range:** 8–26. |
| **Show skill tooltips** | Show the native skill tooltip when hovering over either bar or ultimate in cursor mode. |
| **Inactive icon desaturation** | Controls how gray icons on the inactive bar become. Higher values remove more color. **Range:** 0–1. |
| **Inactive icon opacity** | Controls the transparency of the inactive weapon-bar icons. **Range:** 0.1–1. |

### Timers & text

| Setting | What it does |
| --- | --- |
| **Duration font size** | Changes the large main skill countdown in the center of each icon. **Range:** 18–38. |
| **Duration outline** | Thick-outline becomes a thinner outline on the small GCD title and countdown; all other styles apply unchanged. **Choices:** thick-outline, outline, thin-outline, normal, shadow, soft-shadow-thin, soft-shadow-thick. |
| **Color timers orange/red near expiration** | Orange at 3 seconds or less, red at 1 second or less by default. |
| **Soon warning (seconds)** | At or below this remaining time, skill timers use the soon-warning color when warning colors are enabled. **Range:** 1–10. |
| **Last warning (seconds)** | At or below this remaining time, skill timers use the final-warning color when warning colors are enabled. **Range:** 0.1–3. |
| **Show decimals below (seconds)** | Show tenths on ordinary skill timers at or below this threshold. 0 disables ordinary timer decimals. PA and passive badges always use whole seconds. **Range:** 0–15. |
| **Default timer color** | Choose the color and, where supported, opacity for Default timer color. |
| **Soon warning color** | Choose the color and, where supported, opacity for Soon warning color. |
| **Final warning color** | Choose the color and, where supported, opacity for Final warning color. |
| **Second effect color** | Choose the color and, where supported, opacity for Second effect color. |
| **Third effect color** | Choose the color and, where supported, opacity for Third effect color. |

### Timers & text › CORNER TIMER

| Setting | What it does |
| --- | --- |
| **Lower-left timer font size** | Long values automatically shrink to fit their half of the icon. **Range:** 10–22. |
| **Lower-left timer X** | Positive values move right; negative values move left. **Range:** -32–32. |
| **Lower-left timer Y** | Positive values move down. 0 restores the default vertical position. **Range:** -32–32. |
| **Lower-right timer font size** | Long values automatically shrink to fit their half of the icon. **Range:** 10–22. |
| **Lower-right timer X** | Positive values move right; negative values move left. **Range:** -32–32. |
| **Lower-right timer Y** | Positive values move down. 0 restores the default vertical position. **Range:** -32–32. |

### Timers & text › SEVERAL ENEMIES

| Setting | What it does |
| --- | --- |
| **Debuff timers follow your target** | Your DoT/debuff timer shows the time left on the enemy you look at: another enemy shows its own time, an enemy without it shows nothing, and looking away keeps the last target's time. Per skill, the tracking window can switch to Soonest / Latest instead. |
| **Keep the last target's timer when looking away** | With no enemy under the crosshair (or with the cursor shown), keep counting down the last target's debuff timer. |

### Counters & badges

| Setting | What it does |
| --- | --- |
| **Show stack counts** | Shows supported effect stack counts on skill icons. Charge counters have their own setting. |
| **Show usage charges** | Separate counters for charges, placed traps, devices and multi-phase skills. They do not activate the stack threshold glow. |
| **Stack count badge** | Adds a beveled cyan badge; turns gold at the configured stack threshold. |
| **Stack font size** | Changes stack and charge counts in the skill's upper corner; separate from PA and passive timers. **Range:** 10–28. |
| **Target count font size** | Long values automatically shrink to fit their half of the icon. **Range:** 10–22. |
| **External heal application count** | E: counts distinct active effect slots from other players on yourself for supported Vigor and Regeneration morphs. It is not your recipient count or a guaranteed unique-caster count. |
| **Passive and auxiliary badge font size** | Set the size of Vampire, Arcanist, Landslide and external application badges. Large text can overlap nearby icons. **Range:** 10–24. |

### Counters & badges › COLORS

| Setting | What it does |
| --- | --- |
| **Stack counter color** | Choose the color and, where supported, opacity for Stack counter color. |
| **Usage charge color** | Choose the color and, where supported, opacity for Usage charge color. |

### Fill & availability

| Setting | What it does |
| --- | --- |
| **Show green duration fill** | Shows a colored fill inside a skill icon while its tracked duration is active. |
| **Duration fill color / opacity** | Choose the color and, where supported, opacity for Duration fill color / opacity. |
| **Glow for toggled skills** | Shows an active edge instead of the green fill. Also applies to Overload's ultimate ring. |
| **Darken unusable skills** | Master switch for weapon compatibility, resource, corpse and valid-target checks. |
| **Darken low-resource skills** | Only confirmed magicka, stamina or health cost failures. |
| **Darken corpse-required skills** | Retain the last confirmed state of corpse skills on their own bar. |
| **Darken skills without valid target** | Only strict unit-target abilities; self and ground skills ignore misleading target flags. |

<a id="section-03"></a>

## 03  ANIMATIONS

### Skill animations

| Setting | What it does |
| --- | --- |
| **Gold cast / synergy animations** | Master switch for the addon's gold cast, expiry and loop effects. Disabling it removes those visual alerts. |
| **Skill cast flash** | Show the gold flash when a skill is cast. |
| **Pressed button effect** | The skill icon briefly sinks into its frame with a pale edge when you press it, so you can see which button you used. |
| **Weapon bar transition animation** | Fade icon availability when changing weapon bars. |
| **Gold flash when an effect expires** | Flash once when a tracked skill timer reaches zero or is removed. |
| **Glow tint** | Choose the color and, where supported, opacity for Glow tint. |
| **Replay sample glow animations** | Preview cast and synergy flashes without having to cast a skill. |

### Gold border

| Setting | What it does |
| --- | --- |
| **Gold loop near expiration** | Show a repeating gold border near the main timer's expiry. This adds work to the existing render loop while active. |
| **Gold loop warning (seconds)** | Start the repeating gold border when a skill has at most this many seconds remaining. **Range:** 0.2–5. |
| **Gold loop at stack threshold** | Keep the same gold border animation while the skill has at least the selected number of stacks. |
| **Gold loop stack threshold** | Start the gold stack warning at this stack count unless the skill has its own override. **Range:** 2–10. |
| **Gold loop on inactive bar** | Allow the repeating gold warning on the inactive weapon bar as well as the active one. |

### Toggle & proc glow

| Setting | What it does |
| --- | --- |
| **Glow for toggled skills** | Shows an active edge instead of the green fill. Also applies to Overload's ultimate ring. |
| **Repeat pulse while toggled on** | Repeat the glow while a supported toggle is active. This adds work to the existing render loop while visible. |
| **Enable proc highlight** | Persistent glow while the selected player proc effect is active. |
| **Pulse proc highlight** | Animate the glow repeatedly while the tracked proc is active. This adds drawing work while visible. |

### Toggle & proc glow › COLORS

| Setting | What it does |
| --- | --- |
| **Toggle glow color** | Choose the color and, where supported, opacity for Toggle glow color. |
| **Proc glow color** | Choose the color and, where supported, opacity for Proc glow color. |

### Other animations

| Setting | What it does |
| --- | --- |
| **Pulse when ultimate is ready** | Continuous metallic gold pulse when you have enough ultimate. Active Overload takes priority with its own rotating lightning ring. |
| **Metallic ring bloom** | Extra soft glow when the ultimate or potion is ready, or while an ultimate effect is active. Charge and active effect remain independent. |
| **Golden loop when a set can proc** | In combat, shows the skill-bar golden loop while a set's internal cooldown is over and it can proc again. Sets without a cooldown, or with one under 3 seconds, never loop. |
| **Golden fade-out on set proc** | Plays the skill-bar golden fade-out when a set procs, when a set without a cooldown starts, or when a resource or ultimate set reaches its threshold. |
| **Whip Off Balance warning animation** | Show the animated gold warning while a supported Whip detects Off Balance. |
| **Nothing Wasted decay warning** | Gold loop before the passive decays, even on the inactive bar. |
| **Enable synergy fade animation** | Used when Synergy disappearance is set to Fade or Flash + fade, not Instant. |
| **Synergy use flash** | Flash after a confirmed synergy use when instant hide is disabled. |
| **Self buff expiry flash** | Turns Self buff expiry flash on or off. |
| **Self debuff expiry flash** | Turns Self debuff expiry flash on or off. |
| **Target buff expiry flash** | Turns Target buff expiry flash on or off. |
| **Target debuff expiry flash** | Turns Target debuff expiry flash on or off. |
| **Off Balance expiry flash** | Flash the Off Balance icon as its active timer approaches expiration. |

<a id="section-04"></a>

## 04  HUD WIDGETS

### Resource bars

| Setting | What it does |
| --- | --- |
| **Attach native attribute bars** | Off: restore ESO's own layout, appearance and dynamic width. |
| **Attribute bars (ESO setting)** | Same switch as ESO's Settings > Combat > Attribute Bars. Don't Show hides the bars everywhere; with Automatic Zera keeps them visible like Always Show. **Choices:** Don't show, Automatic, Always show. |
| **Custom attribute bars (Cast Classic)** | Off: original ESO textures in Pyramid and Native. On: Cast Classic skin, including Stacked. |
| **Layout** | Stacked is available only with Cast Classic. Switching layouts resets their position. **Choices:** Pyramid, Stacked, Native. |
| **Move attributes individually** | Off: the resource bars form one group. On: drag each bar separately in Zera UI Edit Mode. |
| **Bar scale** | Adjusts Bar scale. Changes apply to the corresponding display. **Range:** 0.5–1.8. |
| **Bar width** | Adjusts Bar width. Changes apply to the corresponding display. **Range:** 100–300. |
| **Gap between bars** | Adjusts Gap between bars. Changes apply to the corresponding display. **Range:** 0–20. |
| **Hide native attribute glow** | Hide native stat-change, regeneration and resource warning visuals while keeping the low-health warning and shield information. |
| **Text size** | Text is limited by the bar height and available width, including room for shield values. Bar scale enlarges the whole bar and its text. **Range:** 10–28. |
| **Text vertical offset** | Moves the resource numbers up (negative) or down (positive) inside the bars. Rajdhani is centered automatically; use this only for fine adjustment. **Range:** -10–10. |
| **Attribute font** | Choose the face used for health, magicka and stamina values. **Choices:** HUD font, Rajdhani Bold, Rajdhani SemiBold, Univers 67, Univers 57. |
| **Attribute text outline** | Set the edge drawn around resource numbers so they remain legible over the fill. **Choices:** thick-outline, outline, thin-outline, normal, shadow, soft-shadow-thin, soft-shadow-thick. |
| **Value format** | Short abbreviates large numbers; Full shows the current amount, and Full / Max adds the maximum. **Choices:** Short, Full, Full / Max. |
| **Show percentage next to value** | Centers the value and percentage together, e.g. 19.7k 100%. |
| **Show damage shield value** | Shows the remaining shield in blue beside health, e.g. 19.7k (8.4k) 100%. |
| **Red text at 25% or lower** | With clean resource visuals enabled, only health turns red. Otherwise applies to all three resources. |
| **Use reference pyramid** | Equal 237-unit bars, centered health, 2-unit seams, centered short numbers and percentages. Restores the reference pyramid position and retains the selected font. |
| **Reset attribute positions** | Return the resource bars to the starting position for the chosen layout. |

### Ultimate & potion

| Setting | What it does |
| --- | --- |
| **Pulse when ultimate is ready** | Continuous metallic gold pulse when you have enough ultimate. Active Overload takes priority with its own rotating lightning ring. |
| **Metallic ring bloom** | Extra soft glow when the ultimate or potion is ready, or while an ultimate effect is active. Charge and active effect remain independent. |
| **Show ultimate active duration** | Shows actual active effect time, separate from your current ultimate points. |
| **Show inactive ultimate** | Shows the other weapon bar's ultimate meter beside the active one. |
| **Show ultimate costs** | Shows ultimate skill costs near their meters. |
| **Ultimate size** | Adjusts Ultimate size. Changes apply to the corresponding display. **Range:** 0.5–1.8. |
| **Ultimate points font** | Changes the text size for Ultimate points font; actual effect durations are unchanged. **Range:** 12–36. |
| **Ultimate cost font** | Changes the text size for Ultimate cost font; actual effect durations are unchanged. **Range:** 10–32. |
| **Ultimate duration font** | Changes the text size for Ultimate duration font; actual effect durations are unchanged. **Range:** 10–32. |
| **Ultimate ring color** | Choose the color and, where supported, opacity for Ultimate ring color. |
| **Active ultimate ring color** | Choose the color and, where supported, opacity for Active ultimate ring color. |
| **Affordable ultimate cost color** | Choose the color and, where supported, opacity for Affordable ultimate cost color. |
| **Unaffordable ultimate cost color** | Choose the color and, where supported, opacity for Unaffordable ultimate cost color. |

### Ultimate & potion › POTION / QUICKSLOT

| Setting | What it does |
| --- | --- |
| **Show potion / quickslot meter** | Shows the quickslot item, count and its cooldown meter. |
| **Quickslot size** | Adjusts Quickslot size. Changes apply to the corresponding display. **Range:** 0.5–1.8. |
| **Quickslot timer font** | Changes the text size for Quickslot timer font; actual effect durations are unchanged. **Range:** 12–36. |
| **Potion count font size** | The count has a bounded size to keep it readable and prevent overlap. **Range:** 8–24. |
| **Potion count position** | Move the item quantity around the quickslot icon without moving the cooldown timer. **Choices:** Bottom, Top, Left, Top left, Top right. |
| **Quickslot ring color** | Choose the color and, where supported, opacity for Quickslot ring color. |

### Cast bar

| Setting | What it does |
| --- | --- |
| **Show global cooldown bar** | Master switch for the cast, channel and GCD widget. |
| **Show instant skill global cooldown** | Show the short global cooldown for instant skills in the cast bar. |
| **Show channeled abilities** | Uses the current ability's channel time instead of the 1s global cooldown. Meditate shows elapsed time. |
| **Show cast-time abilities** | Show the cast bar for skills with a non-instant cast time. |
| **GCD size** | Adjusts GCD size. Changes apply to the corresponding display. **Range:** 0.5–1.8. |
| **GCD font size** | Changes the text size for GCD font size; actual effect durations are unchanged. **Range:** 10–28. |
| **GCD countdown font size** | Changes the text size for GCD countdown font size; actual effect durations are unchanged. **Range:** 10–28. |

### Cast bar › COLORS

| Setting | What it does |
| --- | --- |
| **GCD fill tint** | Choose the color and, where supported, opacity for GCD fill tint. |
| **Channel fill tint** | Choose the color and, where supported, opacity for Channel fill tint. |

### Synergy

| Setting | What it does |
| --- | --- |
| **Show synergy alert** | Display the synergy prompt when ESO reports an available synergy. |
| **Synergy disappearance** | Flash requires a confirmed supported synergy use. The master animation switch disables fade and flash. **Choices:** Instant, Fade, Flash + fade. |
| **Show synergy name** | Turns Show synergy name on or off. |
| **Show synergy key** | Turns Show synergy key on or off. |
| **Synergy key label** | Enter the value used for Synergy key label. |
| **Synergy size** | Adjusts Synergy size. Changes apply to the corresponding display. **Range:** 0.5–1.8. |
| **Synergy name font** | Changes the text size for Synergy name font; actual effect durations are unchanged. **Range:** 10–28. |
| **Synergy key font** | Changes the text size for Synergy key font; actual effect durations are unchanged. **Range:** 10–26. |
| **Preview synergy appearance** | Show a sample synergy prompt with its configured appearance. |

<a id="section-05"></a>

## 05  TRACKING

### Group buffs & target counts

| Setting | What it does |
| --- | --- |
| **Show target count** | Counts distinct enemies or recipients of your supported heals, shields and group buffs. |
| **Show count for one target** | Show 1 as well as larger counts. |
| **Show one group buff recipient** | Show 1 for supported group buffs even when the ordinary single-target counter is hidden. Yourself is not counted. |
| **Group members only (friendly recipients)** | Exclude friendly recipients outside your group where the API identifies them. Enemy counts are unchanged. |
| **Multi-target timer expiration** | Pick the first or last active recipient's expiration. Does not change the number of recipients or true stacks. **Choices:** Last to expire, First to expire. |
| **Multi-target blacklist skill** | Select a front/back skill or ultimate to include in the target-count blacklist below. **Choices:** Front 1, Front 2, Front 3, Front 4, Front 5, Front Ult, Back 1, Back 2, Back 3, Back 4, Back 5, Back Ult. |
| **Hide target count for selected skill** | Saved by ability (including Scribing scripts), not by slot. Timers, stacks and charges are unaffected. |
| **Target count font size** | Long values automatically shrink to fit their half of the icon. **Range:** 10–22. |
| **Target count color** | Choose the color and, where supported, opacity for Target count color. |

### Powerful Assault

| Setting | What it does |
| --- | --- |
| **Enable PA tracker** | Track Powerful Assault on supported skills when the necessary set pieces are equipped. |
| **PA on Vigor** | Vigor, Echoing Vigor and Resolving Vigor. Skills with PA on can't get their own timers in the tracking window. |
| **PA on Caltrops** | Caltrops, Razor Caltrops and Anti-Cavalry Caltrops. |
| **PA on Magicka Detonation** | Magicka, Inevitable and Proximity Detonation. |
| **PA on Trample** | The Trample scribing skill. |
| **Open PA visual editor** | Open a draggable preview for the skill timer, PA timer and PA recipient badge. |
| **PA show timer** | Show the remaining Powerful Assault buff duration as whole seconds on eligible skills. |
| **PA show recipient count** | Show how many recipients currently have your observed Powerful Assault buff. |
| **PA show group fraction** | Show 9/12 rather than 9. |
| **PA metallic badges** | Draw the existing metallic background behind compact PA timer and recipient labels. |
| **PA timer font size** | Changes the Powerful Assault remaining-time badge. 0 uses the automatic corner or center size; the PA editor can move it. **Range:** 0–40. |
| **PA count font size** | Changes the Powerful Assault recipient-count badge. 0 uses the automatic corner or center size. **Range:** 0–40. |
| **Reset PA tracker settings** | Restore PA visibility, badge appearance, positions and sizes to defaults. Other tracking rules are not removed. |

### Powerful Assault › COLORS

| Setting | What it does |
| --- | --- |
| **PA timer color** | Choose the color and, where supported, opacity for PA timer color. |
| **PA count color** | Choose the color and, where supported, opacity for PA count color. |

### Class mechanics › VAMPIRE

| Setting | What it does |
| --- | --- |
| **Strike from the Shadows timer** | Show the observed passive buff on Blood Frenzy and both morphs. The timer appears only while the buff is active. |

### Class mechanics › ARCANIST

| Setting | What it does |
| --- | --- |
| **Arcanist mastery timer location** | Show observed Abyssal Emergence (A) and Fate Realigned (F) buff durations on the selected skill family. No timer is guessed when the buff is not observed. **Choices:** Off, Fatecarver, Tentacular Dread, Both. |

### Class mechanics › NECROMANCER

| Setting | What it does |
| --- | --- |
| **Show Nothing Wasted on Siphon** | Separate passive stack and 12-second decay timer; supports both morphs and base skill. |
| **Nothing Wasted decay warning** | Gold loop before the passive decays, even on the inactive bar. |
| **Nothing Wasted warning seconds** | Start the Nothing Wasted decay warning this many seconds before its observed or inferred end. **Range:** 0.5–5. |

### Class mechanics › DRAGONKNIGHT

| Setting | What it does |
| --- | --- |
| **Landslide / Inexorable Descent on Whip** | L: shows the actual player buff stack independently of Seething Fury and Whip charges. Hidden when inactive. |

### Class mechanics › ALL CLASSES

| Setting | What it does |
| --- | --- |
| **Class ultimate-generation cooldowns** | Show estimated internal cooldowns above the action bar after supported class ultimate-generation passives trigger. Only matching combat events are registered. |

<a id="section-06"></a>

## 06  SETS

### Set tracking

| Setting | What it does |
| --- | --- |
| **Enable set cooldown tracker** | Enable the separate widget for supported equipped set effects and cooldowns. |
| **Lock set widget position** | Unlock to drag the group with the chat cursor. Edit Mode always allows dragging. |
| **Show outside combat** | Keep the set widget visible when you are not in combat. |
| **Show ready set icons** | Include supported equipped sets when they are ready and no timed effect is active. |
| **Show off-bar set icons** | Include sets that are equipped only on the currently inactive weapon bar. |
| **Show cooldown during active effects** | Show a set's cooldown alongside its active effect when both values are available. |
| **Icon layout** | Arrange the set icons in a horizontal row or vertical column. **Choices:** Vertical, Horizontal. |
| **Set icon size (pixels)** | Adjusts Set icon size (pixels). Changes apply to the corresponding display. **Range:** 24–128. |
| **Set widget scale** | Adjusts Set widget scale. Changes apply to the corresponding display. **Range:** 0.5–2. |
| **Set icon spacing** | Adjusts Set icon spacing. Changes apply to the corresponding display. **Range:** 0–40. |
| **Toggle sample icons** | Show or hide sample set tiles to inspect the widget without waiting for a proc. |
| **Reset set widget position** | Return the set widget to its default anchor. |

### Set tracking › SPECIAL MECHANICS

| Setting | What it does |
| --- | --- |
| **Z'en: focus single boss** | For Z'en, focus its damage-over-time tracking on a single identified boss when possible. |
| **Z'en: count method** | Cooldowns counts every player-owned damage-type effect on the selected target, including short or untimed effects. ExoY requires a duration over one second and an active Z'en mark. Neither method guarantees every counted effect is a true DoT. **Choices:** Cooldowns, ExoY. |
| **Roaring Opportunist: predicted duration** | Show the predicted Roaring Opportunist buff duration when supported information is available. |
| **Roaring Opportunist: affected recipients** | Show observed affected-recipient counts for Roaring Opportunist when available. |
| **Pearls / Esoteric: resource percentage** | Show the relevant resource percentage for supported Pearls / Esoteric indicators. |
| **Pearls / Esoteric: proc count** | Show the observed proc count for supported Pearls / Esoteric indicators. |

### Set appearance & colors

| Setting | What it does |
| --- | --- |
| **Game font for set cooldowns (performance)** | Off keeps the font below. An ESO font overrides it for the set widget. All fonts now use one label and native outlines, so this override no longer removes extra contour copies. Independent of buff/debuffs. **Choices:** Off, Univers 67, Univers 57. |
| **Set font family** | Choose a font for the set widget or inherit the HUD font. The optional performance font takes priority. **Choices:** HUD font, Rajdhani Bold, Rajdhani SemiBold, Univers 67, Univers 57. |
| **Use Rajdhani set style** | Use the bundled Rajdhani Bold for set indicators and make secondary text easier to read. Your other HUD fonts stay unchanged. |
| **Set font outline** | Choose a text outline for the set widget or inherit the HUD outline. **Choices:** HUD outline, thick-outline, outline, thin-outline, normal, shadow, soft-shadow-thin, soft-shadow-thick. |
| **Set countdown font size** | Changes the text size for Set countdown font size; actual effect durations are unchanged. **Range:** 10–60. |
| **Set decimal countdown threshold** | 0 = whole seconds; show tenths below this many seconds. **Range:** 0–10. |
| **Show set stacks & counts** | Display stacks or counts reported for supported set effects. |
| **Set stack font size** | Changes the text size for Set stack font size; actual effect durations are unchanged. **Range:** 8–40. |
| **Set secondary timer font size** | Changes the text size for Set secondary timer font size; actual effect durations are unchanged. **Range:** 8–32. |
| **Show set names** | Display a set's name beside or above/below its icon. |
| **Set name position** | Choose which side of the set icon displays the name. **Choices:** Right, Left, Above, Below. |
| **Set name background** | Draw a background behind the displayed set name. |
| **Set name font size** | Changes the text size for Set name font size; actual effect durations are unchanged. **Range:** 8–28. |
| **Set progress fill** | Show a progress fill for supported active set durations or cooldowns. |
| **Set glow effects** | Enable glow effects for the supported set widget states. |
| **Golden loop when a set can proc** | In combat, shows the skill-bar golden loop while a set's internal cooldown is over and it can proc again. Sets without a cooldown, or with one under 3 seconds, never loop. |
| **Golden fade-out on set proc** | Plays the skill-bar golden fade-out when a set procs, when a set without a cooldown starts, or when a resource or ultimate set reaches its threshold. |
| **Resource threshold glow** | Fills the resource label of Coral Riptide, Bahsei's Mania and Martial Knowledge towards the full bonus. At the threshold it gets a gold edge with a light running around it. |
| **Set icon frame** | Draw a frame around set icons. |
| **Desaturate cooldown / off-bar icons** | Reduce icon color while a set is on cooldown or only equipped on the inactive weapon bar. |

### Set appearance & colors › COLORS

| Setting | What it does |
| --- | --- |
| **Color set countdown by state** | Use the configured active, cooldown or ready state color for set countdown text. |
| **Color set frame by state** | Use the configured active, cooldown or ready state color for the set icon frame. |
| **Set active color** | Choose the color and, where supported, opacity for Set active color. |
| **Set cooldown color** | Choose the color and, where supported, opacity for Set cooldown color. |
| **Set ready color** | Choose the color and, where supported, opacity for Set ready color. |
| **Set resource value color** | Choose the color and, where supported, opacity for Set resource value color. |
| **Set off-bar color** | Choose the color and, where supported, opacity for Set off-bar color. |
| **Set fixed countdown color** | Choose the color and, where supported, opacity for Set fixed countdown color. |
| **Set stack color** | Choose the color and, where supported, opacity for Set stack color. |
| **Set secondary timer color** | Choose the color and, where supported, opacity for Set secondary timer color. |
| **Set name color** | Choose the color and, where supported, opacity for Set name color. |

### Set filters & sounds › SOUNDS

| Setting | What it does |
| --- | --- |
| **Set proc sound** | Play this sound when a tracked set triggers. None keeps the proc silent. **Choices:** None, ABILITY_SYNERGY_READY, ABILITY_ULTIMATE_READY, ABILITY_SLOTTED, ACHIEVEMENT_AWARDED, CHAMPION_POINT_GAINED, DUEL_START, DISPLAY_ANNOUNCEMENT. |
| **Test set proc sound** | Play a sample of the selected proc sound. |
| **Set ready sound** | Play this sound when the cooldown ends, rather than when the set triggers. **Choices:** None, ABILITY_SYNERGY_READY, ABILITY_ULTIMATE_READY, ABILITY_SLOTTED, ACHIEVEMENT_AWARDED, CHAMPION_POINT_GAINED, DUEL_START, DISPLAY_ANNOUNCEMENT. |
| **Test set ready sound** | Play a sample of the cooldown-ready sound. |

### Set filters & sounds › INDIVIDUAL SETS

| Setting | What it does |
| --- | --- |
| **Set filter mode** | Choose whether to show all equipped sets, hide selected sets or show only selected sets. **Choices:** All equipped, Hide selected, Only selected. |
| **Select set** | Choose the set edited by the filter, color, size and sound controls below. |
| **Add selected set to filter list** | Add or remove the selected set from the list used by the chosen filter mode. |
| **Selected set icon size** | 0 = use global icon size. Values below 24 use 24 pixels. **Range:** 0–128. |
| **Selected set active color** | Choose the color and, where supported, opacity for Selected set active color. |
| **Selected set cooldown color** | Choose the color and, where supported, opacity for Selected set cooldown color. |
| **Use global colors for selected set** | Remove this set’s individual color overrides and use the shared palette. |
| **Selected set proc sound** | Override the proc sound for the selected set only. **Choices:** Global, None, ABILITY_SYNERGY_READY, ABILITY_ULTIMATE_READY, ABILITY_SLOTTED, ACHIEVEMENT_AWARDED, CHAMPION_POINT_GAINED, DUEL_START, DISPLAY_ANNOUNCEMENT. |
| **Selected set ready sound** | Override the ready sound for the selected set only. **Choices:** Global, None, ABILITY_SYNERGY_READY, ABILITY_ULTIMATE_READY, ABILITY_SLOTTED, ACHIEVEMENT_AWARDED, CHAMPION_POINT_GAINED, DUEL_START, DISPLAY_ANNOUNCEMENT. |
| **Refresh selectable sets** | Rebuild the list used by the set selector. |
| **Clear set filter list** | Remove all sets from the filter list. Individual set overrides are not removed. |
| **Reset selected set overrides** | Remove size, offset, color and sound overrides for the selected set; global settings apply again. |

<a id="section-07"></a>

## 07  BUFFS & DEBUFFS

### Buff & debuff general

| Setting | What it does |
| --- | --- |
| **Buffs & debuffs (ESO setting)** | Same switch as ESO's Settings > Combat > Buffs & Debuffs. Disable hides every Zera effect grid, Off Balance included. Automatic and Always Show both keep them on. **Choices:** Disable, Automatic, Always show. |
| **Long effects** | Show effects that last longer than one minute. Same switch as ESO's Settings > Combat > Long Effects. |
| **Show effects outside combat** | Keep enabled custom buff and debuff grids visible outside combat. |
| **Hide matching native buff containers** | Only the corresponding enabled custom grid replaces its matching native container when available. If the native HUD still duplicates it, disable the native display in ESO Combat settings. |
| **Game font for all buff/debuff grids (performance)** | Off keeps each grid's own font. An ESO font overrides all four grids and Off Balance. All fonts now use one label and native outlines, so this override no longer removes extra contour copies. **Choices:** Off, Univers 67, Univers 57. |
| **Preview enabled effect grids** | Populate enabled buff and debuff grids with sample icons. |

### Effect areas

| Setting | What it does |
| --- | --- |
| **Edit effect area** | Select a group to edit. Each group retains its own independent settings. **Choices:** Self Buffs, Self Debuffs, Target Buffs, Target Debuffs. |
| **Enable Effect area** | Linked to the matching switch in ESO's Settings > Combat > Buffs & Debuffs. Target Buffs has no ESO switch and only follows Disable. |
| **Lock Effect area position** | Unlock to drag with the chat cursor. Edit Mode always permits moving this widget. |
| **Effect area permanent effects** | Include effects without a countdown. This can add many icons. Linked to ESO's Permanent Effects switch, so it applies to all four grids. |
| **Effect area icons per row** | 1 = vertical, 6 = six per row, 8 = eight per row. With Single Row enabled, icons never wrap. **Range:** 1–16. |
| **Effect area horizontal growth** | Anchor new icons on the left, right, or around the center of the selected grid. **Choices:** Right to left, Left to right, Center. |
| **Effect area single row** | Never create a second row. All visible effects grow horizontally beyond the column setting if necessary. |
| **Effect area sort order** | Put effects closest to expiry first or preserve ESO’s ordering. **Choices:** Shortest first, Game order. |
| **Effect area fill color** | Choose the color and, where supported, opacity for Effect area fill color. |
| **Effect area icon size (pixels)** | Adjusts Effect area icon size (pixels). Changes apply to the corresponding display. **Range:** 20–100. |
| **Effect area icon gap** | Adjusts Effect area icon gap. Changes apply to the corresponding display. **Range:** 0–20. |
| **Effect area font family** | Choose the face for the selected grid’s timers and stacks. **Choices:** HUD font, Rajdhani Bold, Rajdhani SemiBold, Univers 67, Univers 57. |
| **Effect area font outline** | Choose the stroke around text in the selected grid. **Choices:** HUD outline, thick-outline, outline, thin-outline, normal, shadow, soft-shadow-thin, soft-shadow-thick. |
| **Effect area timer font scale** | Uses action-bar font and outline, scaled to the icon size. **Range:** 12–48. |
| **Effect area stack font scale** | Changes the text size for Effect area stack font scale; actual effect durations are unchanged. **Range:** 10–30. |
| **Effect area show stacks** | Turns Effect area show stacks on or off. |
| **Effect area countdown fill** | Show remaining duration as a fill inside the effect icon. |
| **Effect area expiry flash** | Flash icons in the selected grid near the end of their effect. |
| **Effect area flash threshold (seconds)** | Start the expiry warning when this much time remains. **Range:** 1–10. |
| **Highlight selected debuffs** | Available for debuff areas. Highlights debuffs with the selected color. |
| **Only my selected target effects** | Available for target areas. Excludes effects cast by other players. |

### Hide & whitelist

| Setting | What it does |
| --- | --- |
| **Mouse tooltips & right-click menu** | Icons react to the mouse only while the cursor is shown and the grid is locked. Turn off if you never use the cursor over the HUD. |
| **Self buffs: only whitelisted** | Uses My whitelist. |
| **Self debuffs: only whitelisted** | Uses My whitelist. |
| **Target buffs: only whitelisted** | Uses Target whitelist. |
| **Target debuffs: only whitelisted** | Uses Target whitelist. |
| **List to edit** | Select the shared blocklist or one of the two whitelists before adding or removing entries. **Choices:** Hidden effects (blacklist), My whitelist, Target whitelist. |
| **Add by ID or name** | An ability ID (e.g. 61665) or an exact effect name (e.g. Major Brutality). A name matches every effect with that name. |
| **Add to list** | Add the entered effect to the currently selected list. |
| **Entries** | Choose an entry, then press Remove selected. |
| **Remove selected** | Remove the highlighted entry from the current list. |
| **Clear this list** | Remove all entries from the selected list, leaving the other lists alone. |

### Off Balance tracker

| Setting | What it does |
| --- | --- |
| **Enable Off Balance icon** | Show the independent Off Balance widget for the current hostile target. |
| **Lock Off Balance position** | Unlock to drag with chat cursor. Edit Mode always permits moving it. |
| **Exclude Off Balance from target grid** | Keep Off Balance in its separate widget instead of duplicating it in the target effects grid. |
| **Show when Off Balance is ready** | Show the ready state even while no Off Balance or immunity timer is active. |
| **Estimate missing Off Balance immunity** | After an observed natural expiry on the same target, show a marked 15s fallback until the real immunity is available. Never transfers across targets. |
| **Off Balance icon size (pixels)** | Adjusts Off Balance icon size (pixels). Changes apply to the corresponding display. **Range:** 20–100. |
| **Off Balance timer font scale** | Changes the text size for Off Balance timer font scale; actual effect durations are unchanged. **Range:** 12–48. |
| **Off Balance font family** | Select the face used by the separate Off Balance tracker. **Choices:** HUD font, Rajdhani Bold, Rajdhani SemiBold, Univers 67, Univers 57. |
| **Off Balance font outline** | Select the stroke used around the separate Off Balance countdown. **Choices:** HUD outline, thick-outline, outline, thin-outline, normal, shadow, soft-shadow-thin, soft-shadow-thick. |
| **Off Balance countdown fill** | Turns Off Balance countdown fill on or off. |
| **Off Balance expiry flash** | Flash the Off Balance icon as its active timer approaches expiration. |
| **Off Balance flash threshold (seconds)** | Start the optional Off Balance expiration flash at this remaining time. **Range:** 1–10. |

### Off Balance tracker › COLORS

| Setting | What it does |
| --- | --- |
| **Off Balance active color** | Choose the color and, where supported, opacity for Off Balance active color. |
| **Off Balance immunity color** | Choose the color and, where supported, opacity for Off Balance immunity color. |
| **Off Balance ready color** | Choose the color and, where supported, opacity for Off Balance ready color. |

<a id="section-08"></a>

## 08  TOOLS

### Per-skill animations & stack thresholds

| Setting | What it does |
| --- | --- |
| **Animation skill slot** | Choose a currently slotted skill. Saved overrides follow its ability and Scribing combination, not the slot. **Choices:** Front 1, Front 2, Front 3, Front 4, Front 5, Back 1, Back 2, Back 3, Back 4, Back 5. |
| **Skill cast flash** | Choose whether the selected skill uses the global cast-flash setting, forces it on, or turns it off. **Choices:** Global, On, Off. |
| **Skill expiration flash** | Choose whether the selected skill uses the global expiration flash, forces it on, or turns it off. **Choices:** Global, On, Off. |
| **Skill expiration gold loop** | Choose the selected skill's repeating gold expiration warning. Global follows the main animation settings. **Choices:** Global, On, Off. |
| **Skill stack gold loop** | Choose the selected skill's repeating gold stack warning. Global follows the main animation settings. **Choices:** Global, On, Off. |
| **Skill loop on inactive bar** | Choose whether the selected skill's gold loop can appear on the inactive weapon bar. **Choices:** Global, On, Off. |
| **Skill stack threshold (0 = Global)** | The badge becomes gold and the stack loop triggers at this count. Set 0 to follow the global threshold. **Range:** 0–30. |
| **Skill expiration warning (0 = Global)** | Seconds remaining before the gold border starts. Set 0 to follow the global duration warning. **Range:** 0–10. |
| **Save skill animations** | Apply the edited animation overrides to the selected skill. |
| **Restore skill animation defaults** | Clear the selected skill’s animation overrides so it follows the shared settings. |
| **Refresh animation skill** | Read the current slot again after changing your bar. |

### Skill tracking & effect IDs

| Setting | What it does |
| --- | --- |
| **Open skill tracking window** | Open the skill picker, effect finder and custom timer editor. |
| **Remove all my tracking rules** | Delete your custom tracking rules across skills, not just the currently selected slot. |

| Setting | What it does |
| --- | --- |
| **Reload UI** | Reload ESO’s interface to apply pending changes such as menu language. |

<a id="commands"></a>

## Chat commands

`/zeraui` is an alias for `/zera`. For tracking commands, `<bar>` accepts `front`, `back`, `active` (or `f`, `b`, `a`); `<slot>` is 1–5. Do not type the angle brackets. `auto` follows the observed effect with a fallback, `cast` uses the fixed cast duration, and `effect` uses the observed effect only. For `auto` and `cast`, use a duration greater than zero and at most 3600 seconds; e.g. `/zera track front 2 217353 0 effect` needs no fallback.

| Command | Result |
| --- | --- |
| `/zeraset` | Open the addon settings panel. |
| `/zera` | Print the command summary. |
| `/zera on` | Enable the HUD and its trackers. |
| `/zera off` | Disable the HUD and exit preview. |
| `/zera replace` | Toggle replacement of ESO’s original action bar; casting and keybindings still work. |
| `/zera preview` | Toggle sample HUD values. Starting preview enables Zera UI. |
| `/zera animations` | Toggle the master HUD animation setting. |
| `/zera scale <number>` | Set the overall HUD scale (0.5–1.6). Example: `/zera scale 0.9`. |
| `/zera y <number>` | Set the main HUD’s vertical offset relative to the bottom anchor; negative values move it up. |
| `/zera pa` | Open the Powerful Assault layout editor outside combat and HUD editing. |
| `/zera track` | Open Skill Tracking. |
| `/zera tracking` · `/zera finder` | Two other ways to open Skill Tracking, including the effect finder. |
| `/zera ids` | List skills on both bars, their IDs and the primary tracking rule where present. |
| `/zera track <bar> <slot> martial` | Apply the Martial preset: effect 217353, five-second fallback. |
| `/zera track <bar> <slot> status` | Apply the Status preset: effect 217358, ten-second fallback. |
| `/zera track <bar> <slot> <effectID> <seconds> [mode]` | Save the main rule for this skill. Example: `/zera track front 2 217353 5 auto`. |
| `/zera untrack <bar> <slot>` | Remove that skill’s custom timer rules and restore automatic tracking. |
| `/zera sets` | List supported equipped sets and tracker status. |
| `/zera sets on` · `/zera sets off` | Enable or disable the equipped-set widget; use `/zera sets off` to hide it. |
| `/zera sets preview` | Toggle sample set icons. Starting the demo also enables the set tracker. |
| `/zera sets refresh` | Rescan equipped sets and report the result. |
| `/zera sets gear` | Print gear and piece-count diagnostics for the weapon bars. |
| `/zera sets zen` | Report the scanned target, Z’en’s mark and which effects count under each counting method. |
| `/zera sets probe` | Begin the 30-second in-combat event probe for diagnosing Merciless Charge or Corpseburster IDs. |
| `/zera sets probe stop` | Stop the event probe early. |
| `/zera attributes` | Print the current resource-bar integration status. |
| `/zera passives` | Recheck character passives and report whether the relevant tracking features can apply. |
| `/zera channels` | Print cast and channel durations reported by ESO for slotted skills. |
| `/zera fonttest` | Check badge and timer text widths using the game’s font measurements. |
| `/zera fonttest bars` | Step to the next resource-bar font sample. Run again to advance. |
| `/zera fonttest bars stop` | Stop the resource-bar font test. |
| `/zera swapdebug` | Toggle short bar-swap diagnostics; swap weapons to inspect availability. |
| `/zera usabledebug` | Toggle skill availability diagnostics (cost, weapon, target and range). |
| `/zera nwdebug` | Toggle Nothing Wasted count and event-source diagnostics. |
| `/zera bannerdebug` | Print the current toggle group, stack and suppression state of each slotted skill. |
