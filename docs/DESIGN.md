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

## Playtest bots
Three bot skill levels, 3 full careers each, buying upgrades as they go (medians).

| | New | Average | Skilled |
|---|---|---|---|
| First delivery | run 6 | run 3 | run 1 |
| Maple Street done | run 50 | run 27 | run 9 |
| Everything delivered | about run 347* | run 172 | run 51 |
| Time to finish | about 6 h* | 2.8 h | 0.7 h |
| Typical flight | 46 s | 45 s | 36 s |

*2 of 3 finished within 420 runs. Bots measure pacing and difficulty. They cannot tell you whether it is fun.
