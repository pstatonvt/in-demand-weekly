![In Demand Weekly](assets/banner.png)

**In Demand Weekly** is for WoW Forever. Each week, Pix Xizzix in Booty Bay offers one "In Demand" quest. It asks for three items, each dropped by the last boss of a different dungeon. This addon tracks which set is up this week and where each item drops, and it can search the Looking For Group window for just those three dungeons.

![The Weekly Dungeon Filter card beside the Looking For Group window](assets/screenshot-card.png)

## Features

- **This week's set.** The addon learns which set is up when you take the quest, when you talk to Pix, or when a guildmate or party member who also runs the addon tells it. It remembers the set until the weekly reset.
- **Your quest comes first.** If you took the quest in an earlier week and didn't finish it before the reset, the card and panel show that quest (marked "older"), because it's the one you can still hand in, alongside this week's set. A leftover quest never counts as this week's set, even if you hand it in late.
- **More than one quest?** If you hold two In Demand quests, the card shows "Your quest 1/2" with a > button to switch between them (or type `/idw next`).
- **Done for the week.** Once you've turned the quest in, the card says so and suggests unticking Skip if you want to help others with those dungeons.
- **Characters under 60** see the week's set with a note that Pix's quest needs level 60.
- **The three items.** For each item you see its icon, the boss and dungeon that drop it, whether it's already in your bags, and whether you've turned the quest in this week.
- **Learns from loot.** Some drop locations are still guesses and are marked "(guess)". The first time anyone near you loots one of these items, the addon records the real dungeon.
- **One-click group search.** A **Weekly Dungeon Filter** card sits beside the Looking For Group window's Browse tab. It lists this week's three dungeons, marks the items you already have, and its **Search these dungeons** button shows only groups for those dungeons. The game's own Search button goes back to its normal filter.
- **Skip what you're done with.** If you already have a dungeon's item (or have turned the quest in), searching and listing leave that dungeon out. You can turn this off on the card.
- **List your group.** "List my group for these" lists you, or your group if you lead it, in Looking For Group for the dungeons you still need. If you're already listed, it changes your listing to those dungeons instead. The game's listing has no title field, so the dungeons themselves show what you're running.
- **Alerts for new groups.** A sound, an on-screen warning and a chat line appear when a new group shows up for your dungeons. While you're out in the world with the window closed, the addon also searches quietly once a minute, so you don't have to keep refreshing. If the game only allows searches on a click, the addon stops searching in the background and alerts come from your own searches.
- **Your settings stick.** The Skip and Alert ticks, and whether the card is shown, are saved and carry over between logins and to your other characters.
- **Don't want the card?** The x in its top-right corner hides it: the card glides shut into a small icon, and it stays hidden. A small icon stays in its place beside the window: click it and the card grows back out (or type `/idw filter`, or use Esc > Options > AddOns).
- **Every level 50+ dungeon.** The "All dungeons" tab lists each one with its level range and last boss, and highlights this week's dungeons.
- **Prediction.** When this week's set isn't known yet, the addon shows last week's set and the set that followed it the last time it came up.
- Shows a minimap button (works with button collectors) and a page under Esc > Options > AddOns.

## Usage

| Command | What it does |
|---|---|
| `/idw` (or `/indemand`) | Show or hide the panel |
| `/idw week` | Print this week's set and its dungeons in chat |
| `/idw dungeons` | List every dungeon of level 50 and up |
| `/idw find` | Search Looking For Group for this week's dungeons |
| `/idw list` | List yourself or your group for this week's dungeons |
| `/idw next` | Show your next In Demand quest, if you hold more than one |
| `/idw set 1-4` | Set this week's quest yourself (1 Blackrock, 2 Dire Maul, 3 and 4 the others) |
| `/idw share` | Tell your guild and group which set is up |
| `/idw forget` | Forget this week's set |
| `/idw filter` | Show or hide the Weekly Dungeon Filter card |
| `/idw minimap` | Show or hide the minimap button |

Minimap button: left-click shows this week's set, right-click shows all dungeons, and dragging moves the button.

## Good to know

- Guildmates and group members running the addon tell each other this week's set. Only one of them answers each question, so big guilds don't get spammed. Your own quest log and Pix's window always win over what others say.
- The background search pauses in dungeons, in combat, while the Looking For Group window is open, and when your group is full.
- On non-English game clients, dungeons are matched by the game's own map IDs.

## Installation

Unzip into `World of Warcraft\_forever_\Interface\AddOns\` so you have `AddOns\InDemandWeekly\InDemandWeekly.toc`, then restart the game.

## Support

Enjoying it? [Buy me a coffee](https://buymeacoffee.com/pstaton)
