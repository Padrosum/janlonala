# Changelog

## 1.10.0
- **Fight the AI.** The duel now has an opponent that needs no internet and no second player: main menu → Duel → Fight the AI. You both carry a sword, on the Sand Ring, with the same health and the same rules as a duel between two people.
- Three levels: Apprentice, Master and Legend. The opponent is a small neural network that learned by fighting itself. It sees you with a 0.2 second delay and makes ten decisions a second.
- Wins against the AI do not count towards the duel deed.
- New automated test (`--yz`) added to CI.

It installs over 1.9.0 and keeps your saves. Duels between two players have not changed, so 1.5.0 and later can play each other.

## 1.9.0
- **Trained tactical NPC AI (`NpcZeka`).** Enemies and bosses now run lightweight neural policies trained on 100 full-campaign simulations (110,956 combat states). Enemies flank around crowded targets, keep smarter ranged spacing, and punish flask healing or exhausted stamina. Bosses choose attacks based on distance, phase, and player state instead of pure uniform random picks.
- Pure GDScript inference (~0.06 ms per call, 18 KB weights in `assets/ai/npc_model.json`) with zero external dependencies across Linux, Windows, Android and Web.
- New automated AI test (`--npc_zeka`) added to CI.

It installs over 1.8.0 and keeps your saves. The duel has not changed, so 1.5.0 and later can play each other.

## 1.8.0
- **Animated pixel art cutscenes.** The prologue and the Morning ending are now played out in eight scenes: the war in the heavens, your leaking roof, the red moon over the well, the stranger, and what waits after it all. Your own character appears in them.
- **Every boss makes an entrance.** The first time you meet each of the twelve bosses, a scene of about five seconds shows who they are. A key, a click or a tap skips it. Each plays once per save, and not in the Boss Gauntlet, the Endless Descent or duels, or for a boss you have already felled.
- A new scene for the first time Lucifer falls.

It installs over 1.7.1 and keeps your saves. The duel has not changed, so 1.5.0 and later can play each other.

## 1.7.1
- [Play Janlonala in your browser](https://padrosum.uk/janlonala/) with WebGL 2. Saves stay in the current browser on this site.
- The browser menu offers fullscreen in place of Quit. Touch devices get on-screen controls.
- The Web ZIP is ready for static hosting. Unzip it and serve the files over HTTPS or localhost.

## 1.7.0
- **A new region, the Valley of Stones**, two floors just before Lucifer: this is where they stoned the boy who burned Baal's statue. Stones rain on every fight and stay where they fall. Strike one and it flies at your enemies. Three new creatures live there, and the boss is the Father, who threw the first stone. The descent is now 18 floors.
- **Endless Descent**, opened by felling Lucifer. It starts harder than Lucifer and keeps growing, and from floor 8 bosses come in pairs. The souls you bring are safe. If you die you keep half of what you gathered, and if you walk out you keep it all. Your deepest floor is recorded.
- **22 deeds**, such as felling Cain without being hurt. Each opens a new look at the mirror: six heads, ten cloths, four eye colours and two hair colours. None of them makes you stronger. Deeds you have already earned are counted from your saves.
- Three new bosses in the Echoes, reached from the gate at the Threshold. Semyaza, the Chained Watcher, and the Flood open once the first eight bosses have fallen. The third waits beneath Lucifer in New Game+. Each has its own arena and moves. Losing costs you nothing, and the first win gives a reward.
- Every boss has a new move in its second phase:
  - The Whisper offers false fruit.
  - Cain is followed by his brother's shadow.
  - The Monster of the Woods hides until only its eyes show.
  - The First Nephilim drinks your blood.
  - The Corpse Tower falls apart and crawls.
  - Azazel repeats your last attack back at you.
  - Baal calls an offering you can save.
  - Lucifer puts out the light.
  - The Father gives his bundle to the fire once more. He never looks inside.
- Each of these moves has an answer. Find it and the boss is stunned or hurt.
- The Boss Gauntlet now has nine bosses. A finished run from an older version still counts as a deed.
- Fixed a crash that could happen while moving the mouse over talismans at the anvil.
- Fixed the main menu running off the screen when a save exists.
- All eight wardens have a second move.
- Shadows and glow now starts on for phones too. If the frame rate stays low for a few seconds, the game turns it off and tells you. If you have set it yourself, your choice stays.

It installs over 1.6.0 and keeps your saves. An unfinished descent waiting at Lucifer's floors still continues there. The duel has not changed, so 1.5.0, 1.6.0 and 1.7.0 can play each other.

Known limits: the new fights were balanced with a bot, not yet by people playing them. The Windows build has not been tested on a real machine yet.

## 1.6.0
- New lighting. Walls stop light, and pillars, furniture, enemies and bosses cast real shadows. Flames flicker, and spells and explosions light up the room.
- Stone has relief: bricks and floor tiles catch the light on the side that faces it. Damp stone shines in the wetter regions.
- Blood and water reflect flames and whoever stands in them.
- Living air: sparks from torches, dust in the light, fireflies in the Garden, ash in Baal's Hearth, and shafts of light in the Garden and the Hunting Woods.
- Hot air shimmers above fire and explosions ripple the picture. Lowering Screen shake also softens the ripple.
- Tall grass bends as you walk through it. Blood and scorch marks stay on the floor for a while.
- Every region has its own colour tone, and the world shifts to the boss's colour in the second phase.
- New setting: Shadows and glow. It is on by default on computers and off on phones, where you can turn it on in Settings.

Rules, damage and enemies have not changed. It installs over 1.5.0 and keeps your saves. Duels still work between 1.5.0 and 1.6.0.

Known limits: the new lighting has not been tested on a phone or on a real Windows machine yet. If the game feels slow, turn off Shadows and glow.

## 1.5.0
- Captives: four people followed the voice down the well before you. Clear the room, break the lock, and they move to the Threshold, each with a small lasting gift.
- Chained chests: something good inside, and a curse on the lid. You see the curse before you choose. It lifts when you leave the floor.
- Traces: every floor holds a line left by someone who came before you, and a hint of where its sealed chamber lies. The Book keeps the ones you have read.
- Five new duel arenas: the Court of Dawn, the Still Water, the Broken Bridge, the Silent Library and the Ring of Sand. They are symmetrical, so nobody starts in the worse corner. Arrows and spells fly over water and the abyss; you cannot walk there.
- Fixed: in duels the eight boss arenas were missing their painted floors and large scenery, which left invisible obstacles.

For a duel both players need version 1.5.0. It installs over 1.4.0 and keeps your saves.

Known limits: the duel has not been tested yet by two people in different homes. The effect of the new gifts and curses on balance has not been measured. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 1.4.0
- Duel: fight a friend over the internet in one of the boss arenas. One creates a room and gets a five-character code, the other joins with it (main menu, Duel). Both have 100 health, one flask and a plain weapon of their choice, so nobody's save gives an edge. The first to win two rounds wins, and you can ask for a rematch. Saves are not touched.
- A red ring marks your opponent. Whether you dodged is decided on your own screen.
- Dungeons are furnished. Every region has its own props, and there are seven kinds of themed rooms with low walls.
- Things to break and use: oil jars, cracked pillars, chandeliers and barricades.
- Every floor hides a sealed chamber with a chest behind a cracked wall.

Both players need version 1.4.0. The duel uses a small relay server, which passes messages between the two games and does not store them. The Android build now asks for internet access, used only for the duel. It installs over 1.3.0 and keeps your saves.

Known limits: the duel has been tested with two copies of the game on one computer, not yet by two people in different homes. It has basic checks against cheating, not full protection. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 1.3.0
- Every creature now moves with its whole body. You, all 27 kinds of enemies and the eight bosses wind up, lunge, recoil and fall, where before mostly the colour changed.
- Attacks are easier to read. A wolf crouches before it leaps, a giant leans back under its hammer, the Root bursts out of the ground.
- Enemies no longer step in time with each other, and their feet follow the distance they walk.
- Hits push bodies back. A broken guard sways under circling stars. The fallen topple or collapse before they fade.
- Heavy bosses raise dust with every step, Azazel and Lucifer hover, and the Monster of the Woods really jumps.
- Slashes open along with the blade, and the camera leans slightly with each blow. The lean follows the Screen shake setting.

Damage, reach, timing and balance are unchanged. The Android build installs over 1.2.0 and keeps your saves.

Known limits: the new animations have not been played on a phone yet. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 1.2.0
- The game has its own story now, The Eighth Piece. You are an ordinary villager. The moon rises red, the well begins to speak, and a child follows the voice down. You go after the child, and in the morning Michael is waiting by the well with a gift: you will die many times, and each time you will come back.
- Seven bosses each gave Lucifer a piece of an earthly body: a voice, a hand, hunger, blood, flesh and bone, a name, a heart. Fell one and the piece is torn away. If he walks out in that body, the third war in the heavens begins.
- A new opening, new words from Michael after every boss, and new lines for the Corpse Tower, Azazel, Baal and Lucifer.
- Two endings. Keep the gift and go down again in New Game+, or give it back and see the morning. Your save stays either way.
- The five origins are now people of the village. Their weapons, talismans and stats are unchanged.

Fights, enemies and balance are unchanged. The myth of the New Creation is still in the Book. The Android build installs over 1.1.0 and keeps your saves; the new opening plays only for a new character.

Known limits: the new story has not been played on a phone yet. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 1.1.0
- Every region now has its own rule. Tall grass hides you in the Garden, and the first blow on an enemy that has not seen you strikes twice as hard. Wind pushes you, them and every arrow in the First Field. Fog closes in on the Hunting Woods. Bones fall during fights in the Towers of Blood. Pools of blood slow every foot by the River. Twin seals carry you across the room in the Corrupting Word. Grates breathe fire in Baal's Hearth. In Janlonala your stamina returns quickly only near a light. Falling bones, fire and blood work on your enemies too. Boss rooms are unchanged.
- A creature book, inside the Book: all 27 kinds with their picture, the trick to beating them, how many you have felled, and a short story once you fell five. It also keeps the rule of each region you have walked.
- The game opens with a short Padros Gaming screen. Any key, click or tap skips it.
- A button in the main menu to support the developer.

The Android build installs over 1.0.0 and keeps your saves. Old saves carry over on every platform; the creature book starts filling from this version on.

Known limits: the region rules and the creature book have not been played on a phone yet. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 1.0.0
- Eight new enemies, one for each region, and each asks for a different answer. The Root travels underground and strikes where you stand. The Stone Bearer blocks from the front. The Web Weaver slows you. The Blood Drinker heals the others. The Heap of Corpses splits in two. The Mirror sends out two false copies. The Drummer drives the others faster. Broken Wing vanishes and appears behind you. The first time you meet one, a short hint tells you its trick.
- Ambush rooms: one room on every floor shuts its doors behind you. Two waves come, then a chest appears and the doors open.
- More enemies on every floor: about 40% more in all, ambushes included. Souls and loot per enemy are lower, so a floor pays about what it did before. Bosses are unchanged.

The Android build installs over 0.9.0 and keeps your saves. Old saves carry over on every platform.

Known limits: the new enemies and ambush rooms have not been played on a phone yet. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 0.9.0
- Wider dungeons: rooms are about twice as large, corridors are five tiles wide, every floor has one more room, and more enemies wait in them. Souls and loot per enemy are lower, so a floor pays about what it did before. Boss arenas are unchanged.
- New Game+ has curses. At the gate, take up to three of six into the next descent: weaker flasks, bosses that start in their second phase, enemies that burst after death, cold hearths, slower stamina, faster enemies. Each one gives 20% more souls and 35% more loot, and with all three every boss drops one more item.
- Boss Gauntlet: once you have beaten all eight bosses, fight them one after another against the clock. There is no hearth between them, only one flask and one first principle per boss. It costs nothing to lose, and the gate remembers your best run.

The Android build installs over 0.8.0 and keeps your saves. Old saves carry over on every platform.

Known limits: the wider dungeons have not been played on a phone yet. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 0.8.0
- Five new weapons: the Hunter's Bow, Semyaza's Chain (drags enemies to you), Stone Fists (break guard fastest), the Seer's Staff (talisman power adds to its damage) and the Throwing Axe (flies out and comes back). They drop like any other weapon.
- A chest at the Threshold. It holds 48 items, takes things from your bag or straight off you, and keeps them when you die.
- Talismans show what they do: hover over one, or tap it on a phone, and a small scene plays its effect. The anvil also previews the result of a fusion.
- Switch weapons with the mouse wheel.
- Fixed: after using a controller or the J / K keys, aiming did not return to the mouse.

The Android build installs over 0.7.0 and keeps your saves. Old saves carry over on every platform.

Known limits: the new weapons and the chest have been played on a computer but not on a phone yet. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 0.7.0
- Every boss now fights in an arena of its own, with its own shape, floor, scenery and one rule: fruit that heals at the foot of the Tree, stones that stun a charging Cain, thorns around the Clearing, a tower that crumbles, a river of blood that slows you, burning seals to break, grates that breathe fire, and a throne room swallowed by shadow.
- Harder: bosses have much more health and enemies and bosses give 40% fewer souls. The deeper a boss, the harder it hits. You now carry at most four first principles; to take another you let one go. What you already own is unchanged.

The Android build installs over 0.6.0 and keeps your saves. Old saves carry over on every platform.

Known limits: the new arenas have been played on a computer but not on a phone yet. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 0.6.0
- Turkish is back: switch between English and Turkish in Settings. On the first start the game follows your system language. In Turkish the Book shows the original text of the myth.
- Hearths now strengthen your body: spend souls on permanent health and stamina, 10 levels each. There is one at the Threshold too.
- Touch controls rebuilt: icon buttons in an arc around your right thumb, with stamina shown around the weapon button. Drag from the weapon button to aim yourself, swipe any empty spot to roll that way. Gold corners mark the enemy you will hit.
- New Touch controls screen in Settings: drag the buttons where you want them, change size and opacity, or mirror them for the left hand.
- Bosses: The Whisper, Cain and the Monster of the Woods hit less hard with their charges. The First Nephilim, the Corpse Tower, Azazel and Lucifer have more health, the Monster of the Woods and Baal have less. Bosses no longer call new helpers while old ones live. Azazel has a new seal attack and Lucifer a last stand below a quarter of his health. One big hit can no longer skip a boss phase.
- Each first principle can be taken at most twice in a descent.
- The dagger deals 10 damage instead of 9.

The Android build installs over 0.5.0 and keeps your saves. Old saves carry over on every platform.

Known limits: the new touch controls passed automated tests on a computer but have not been played on a real phone yet, so please report what you find. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 0.5.0
- Android, experimental: the whole game on your phone, in landscape. Android 7 or newer.
- Touch controls: a stick that appears under your left thumb, and buttons for light and heavy attacks, roll, flask, talisman and weapon switch. Hold the weapon button to keep the combo going. You aim at the nearest enemy and can lean the stick to favour another.
- Every screen has a phone layout with larger text and buttons. Wide screens are filled edge to edge.
- The back button works, and the game pauses and saves when you leave the app. Vibration and button size are in Settings.
- On phones, enemy warnings last longer and bosses act a little slower. The desktop balance is unchanged.

To install, open the APK on your phone and allow installing from this source.

Known limits: the Android build passed automated touch tests on a computer but has seen little play on real phones, so please report what you find. The Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 0.4.1
- Fixed: with a controller, attacks always went the same way when no enemy was near. You now strike in the direction you walk.
- The swing trail thickens toward the end of the swing, so you can read which way the blade went.
- The Linux build is now a single AppImage: make it executable and run it.

Known limits: the Windows build has not been tested on a real machine yet, and it may show a warning because it is unsigned.

## 0.4.0
- The whole game is now in English, including the full New Creation myth. The Turkish original stays in `lore/yeni-yaratilis.md`.
- New logo, icon and banner.
- 13 new enemies, 19 in total. Every region has its own creatures: wolves that lunge twice, mushrooms that explode, shadows that appear beside you, apprentices whose spells turn to follow you...
- 16 floors: bosses now appear on every second floor. On the floors between, a warden holds the stairs.
- The myth opens up as you descend: the first time you reach a floor you read a piece of it, and its chapter is added to the Book.
- Floor record and floor selection: the gate takes you to any floor you have reached.
- Old saves carry over; each old floor becomes the first floor of the same region.

Known limits: the Windows build and controllers have not been tested yet. Windows may show a warning because the build is unsigned.

## 0.3.0
First published release.

- Eight floors, eight bosses. New arrivals: the Whisper, Cain, the Monster of the Woods, the Corpse Tower, Azazel. Each has its own attacks, place and loot.
- New Game+: after Lucifer you keep your items and growth, and bosses come in a random order on every descent.
- Return from the dungeon with your souls and continue from where you left off after a boss. The minimap shows the exit and the way down.
- Character creation, the Forbidden Tree, 12 weapons, 22 talismans, a bag and an anvil.
- Saves from the 3-floor version carry over: items, souls and growth are kept.

Known limits: the Windows build and controllers have not been tested yet. Windows may show a warning because the build is unsigned.
