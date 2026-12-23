# Design notes

## What keeps people playing, and where it lives in the game
| Idea | In the game |
|---|---|
| Finishing things holds players longest | Three goals always running, 15 deliveries with stars, 30 stamps in 5 pages |
| Every try should count | Every run pays. Customs gates stay damaged between tries |
| "One more go" | Results screen shows metres left, has upgrades on it, and AGAIN is one tap |
| Skill should matter | Stomp timing, choosing targets, steering clear of spikes |
| Surprise | Random layouts, balloons, stamps, Priority Mode |
| No dead ends | After 6 misses in a row on one delivery, launches get up to 36% stronger, a little more each try |

In a small study (99 players) that compared five mechanics, "completion" kept people for about 20 to 25 days against about 10 for the others:
https://www.gameanalytics.com/blog/how-to-encourage-more-snacking-and-less-feasting

Left out on purpose: loot boxes, energy timers, streaks you lose for missing a day, fake countdowns.

## Ad timing (`ADS` in data.gd)
- No full-screen ads in the first 8 runs or the first 3 minutes of a session.
- At least 2.5 minutes between them, and none within 2 minutes of a rewarded video.
- They only play after the results screen, never before the reward offers.
- Rewarded: double coins, one relaunch per run on a near miss, 3 free gifts a day.
Based on: https://investgame.net/wp-content/uploads/2026/03/2026-03-26-st-adhybrid-monetization_wp.pdf

## Every world plays differently (0.2)
| World | Bouncers | Watch out for | Its own trick |
|---|---|---|---|
| Maple Street | Trampolines, dogs, pools, hydrants, mail trucks | Hedgehogs, a mower | Learn the ropes |
| Downtown | Taxis, hot dog carts, awnings | Road work | Steam vents that only launch you while blowing, helicopters that carry you |
| Cactus Highway | Armadillos, tumbleweeds, barrels | Cacti, snakes | Ramps turn speed into height, twisters, barrels clear spikes |
| Frostbite Pass | Snowmen, seals, ski lift | Ice spikes, rolling snowballs | Ice keeps your speed, penguins bowl over for a strike bonus |
| Moon Base | Goo, aliens, rovers | Crystals, falling meteors | Goo throws you higher the harder you land, UFO beams, portals |

Each stretch between gates also has its own mix, set by `segs` in `data.gd`. Spiky things glow red.

## Playtest bots
Three bot skill levels, 3 full careers each, buying upgrades as they go (medians).

| | New | Average | Skilled |
|---|---|---|---|
| Everything delivered | run 252 | run 120 | run 64 |
| Time to finish | 3.6 h | 1.6 h | 0.9 h |
| Typical flight | 32 s | 30 s | 31 s |

Bots measure pacing and difficulty. They cannot tell you whether it is fun.
