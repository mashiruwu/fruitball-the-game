# Juggling Fruits: competitor research

Researched 2026-12-22 for the 3.0 release. Sources are App Store pages, press and ad-network
guidance, cited inline. Items marked **[UNVERIFIED]** come from general industry knowledge
(the research tool hit its quota before those fetches); re-check them before relying on them.

## TL;DR for this game

1. **Ads decide the rating.** Every competitor's 1-star theme is interstitials too often or
   mid-action; rewarded ads only get complaints when they fail to pay out. 3.0 now waits for the
   first game overs, keeps a 90 s gap after any full-screen ad, and hides the banner in flight.
2. **Turn PERFECT into a streak.** The stickiest one-tap games turn "perfect" hits into a meter
   or multiplier. 3.0 adds a combo multiplier for PERFECT streaks.
3. **Give a reason to come back today.** A global leaderboard alone is a weak return hook.
   3.0 adds three daily missions that pay coins.
4. **Show the unlock path.** The game over card already shows the next player and coins to go.
5. Next candidates (not built): Remove Ads IAP that keeps opt-in rewarded ads, a rewarded
   "double coins" at game over, friend-relative goals, occasional golden-fruit pickups.

---

## 1. Competitor table

| # | Game | Developer | Rating / count | Core loop | Retention hooks | Ad / IAP model | Top complaints | Sources |
|---|---|---|---|---|---|---|---|---|
| 1 | **Soccer Kick** | Voodoo (© Neon Play) | 4.6 ★, ~256K (US) | One-tap timed kick for distance. Ball travels past world landmarks; coins scale with distance | Coins → upgrades (kick power, bounciness); 200+ levels; unlockable player heads and animations; some upgrades via rewarded ad | Ads after kicks; IAP: No Ads $2.99, "10 Shot Mega Bonus" $0.99 | Heavy, intrusive ads (some mid-flight, long and unskippable, close button opens App Store); glitches after lvl 200; repetitive; lag on old devices | https://apps.apple.com/us/app/soccer-kick/id1390992134 |
| 2 | **Crazy Kick!** | Voodoo (© Orbital Knight) | 4.7 ★, ~990K (US); #18 Top Free Sports at fetch time | Control the ball (not players) to dribble past defenders and score; level-based | Keys (3 keys → 3 chests); gift boxes after levels; mini-tournament resetting every few minutes; power-up | Interstitial almost every level; No Ads $1.99/$3.99/$7.99; VIP $5.99/mo; currency packs up to $69.99 | Ad after nearly every level; no offline play; "unfair" levels (holes); rewarded gift box didn't pay out | https://apps.apple.com/us/app/id1469889140 |
| 3 | **The Real Juggle: Soccer 2024** | Lion Studios | 4.7 ★, ~228K (US) | Physics juggling with your feet; aim for high juggle counts, stalls and tricks | Unlockable modes (hoops, bricks, freestyle, windy); star-player skins; coin economy | Forced interstitials, especially after losses; "Remove Forced Ads" $3.99; Remove Ads + 30K coins $4.99; coin packs $0.99–$24.99 | Forced ads after losing; physics feel unrealistic (ball slips off foot); too few modes and backgrounds | https://apps.apple.com/us/app/id1454567241 |
| 4 | **Kickerinho** | Orbital Knight | 5.0 ★, 4 ratings (ZA store; US count not fetched) | Tap to juggle a freestyle footballer; unlock tricks (head balance etc.) | 100+ shirts; tricks; levels; achievements; seasonal (Halloween/Xmas) content; Game Center leaderboard | Ads; IAP: Remove Ads, **Double Coins** (cheapest item), coin packs, costume pack | "Only the ads kill the vibe"; earlier reviews ask for more customisation | https://apps.apple.com/za/app/kickerinho/id895557340 ; search snippet re Game Center reviews |
| 5 | **Kickerinho World** (sequel) | Orbital Knight | PocketGamer 3/5 | Left/right tap = foot, both = header, long press = stall. Challenge mode (trick quotas) + endless League | **Perfect hits fill a "frenzy" meter → bonus points**; online league rankings | "Annoying adverts here and there" | Timing feels vague early; narrow misses frustrate; grindy; doubtful long-term appeal | https://www.pocketgamer.com/kickerinho-world/review |
| 6 | **Messenger "Keepy Up"** (hidden, Euro 2016) | Facebook | n/a (went viral in press) | Send ⚽ emoji in chat, tap ball to keep it up | **High score shown to everyone in the chat thread** (social rivalry); difficulty and visual change after 10 pts | None | Press reported typical scores of 12–18, i.e. it's hard | https://techcrunch.com/2016/06/15/how-to-play-facebook-messengers-new-super-addictive-and-hidden-soccer-game/ ; https://www.engadget.com/2016/06/16/facebook-messenger-hidden-football-game/ ; https://www.androidauthority.com/play-football-game-hidden-facebook-messenger-698870 |
| 7 | **Soccer Messenger** (clone) | indie | 4.0 ★, 2 ratings | Tap ball; "gets tougher with distractions" after 10 pts; multi-ball option | Game Center | not stated | n/a (too few reviews) | https://apps.apple.com/us/app/id1125674575 |
| 8 | **Keep Ups** | indie | Rating recently reset | Tap ball to keep it up | **Falling pickups (coins, diamonds, mystery items) with risk/reward**: some help, some make the ball erratic; trophy room; Game Center achievements | Ads; Remove Ads $0.99 | Old reviews only, and positive ("bonus items keep it interesting") | https://apps.apple.com/us/app/keep-ups/id338586442 |
| 9 | **Keep It Up! – Soccer Game** | indie (Kelechi Apakama) | 4.4 ★, 223 (US, per search snippet; page 404'd on fetch) | Soccer keepy-up | Not verified | Reviewer praises **few ad interruptions** | Not verified | https://apps.apple.com/us/app/keep-it-up/id1462551877 (search snippet only) **[PARTLY UNVERIFIED]** |
| 10 | **Kick Ups: The Keepy Uppy Game!** | indie | not found | Keepy-uppy | not found | No ads, no IAP (premium/free) | not found | https://apps.apple.com/us/app/kick-ups/id1063177953 (search snippet) **[PARTLY UNVERIFIED]** |
| 11 | **Keepy Uppy King** | indie | not found | Tap ball with finger, don't let it touch ground (iOS + Google Play per showcase) | not found | not found | not found | https://apps.apple.com/us/app/-/id1414393124 ; https://www.appgamekit.com/showcase/game/keepy-uppy-king **[PARTLY UNVERIFIED]** |
| 12 | **Stack / Helix Jump** (one-tap retention benchmarks) | Ketchapp / Voodoo | not fetched | One tap. Stack: place block, perfect placement keeps width. Helix: drop through gaps | Perfect-streak combos with escalating sound pitch and visual "fever"; instant restart; skins/ball unlocks; progress bar per level (Helix) | Interstitial between runs; rewarded continue; Remove Ads IAP | Ad volume | **[UNVERIFIED: research quota exhausted before fetch]** |

Also seen, not analysed: Ketchapp Football (swipe-to-target, https://itunes.apple.com/mk/app/ketchapp-football/id1123455917), Freestyle Kickerinho Juggle (https://apps.apple.com/us/app/-/id1659989721).

### Store page patterns observed
- **Subtitles state the verb and the fantasy in 3–5 words:** "Kick the ball around the world" (Soccer Kick), "You control the soccer ball!" (Crazy Kick), "Kick Ball & Football Juggling" (Real Juggle: a keyword subtitle), "Be a freestyle football hero!" (Kickerinho), "The Soccer Juggling Simulator" (Keep Ups).
- **Keyword clusters in titles/subtitles:** soccer, football, juggle/juggling, kick, keepy uppy, keep ups, freestyle. The highest-rated titles put "Soccer" or "Football" in the **title** itself.
- **Timely naming:** "The Real Juggle: Soccer 2024" adds a year to the title. Messenger's game was timed to Euro 2016/Copa América and got heavy press. 2026 World Cup / seasonal hooks (Kickerinho's Halloween and Xmas packs) are a recurring pattern.
- **Screenshot conventions** [UNVERIFIED: not fetched]: big caption per screenshot, first shot = gameplay with score, later shots = skins grid and leaderboard.

### Monetisation patterns observed
- Every ad-supported competitor sells **Remove Ads** ($0.99–$7.99; median ≈ $2.99). Lion sells "Remove *Forced* Ads" (keeps rewarded ads), and Lion and Voodoo bundle remove-ads with coins.
- **Double Coins** is Kickerinho's cheapest IAP, a common low-friction first purchase.
- Complaints cluster on **interstitial frequency and placement**, never on rewarded ads, except when a reward **fails to pay out** (Crazy Kick).

---

## 2. Best-practice evidence (general)

| Topic | Evidence | Source |
|---|---|---|
| Interstitial gap | Facebook Instant Games enforces a ≥30 s floor and **recommends 60–90 s for casual/hyper-casual**. Every 30 s "will frustrate players". Sample code caps at **10 interstitials/session** | https://developers.facebook.com/documentation/games/monetize/in-app-ads/interstitial-ads |
| First interstitial | ironSource/Unity: first ad at a **later level (3 → 8) improved retention and ARPU** vs level 1 | https://unity.com/blog/best-practices-for-maximizing-revenue-from-interstitial-ads-in-your-app (via search summary) |
| Placement | After the end-of-run screen is most common in hyper-casual. A/B test before vs after the results screen. If higher frequency lowers D1 without enough ARPU gain, back off | same Unity blog (via search summary) |
| Testing hygiene | Test first-ad delay, cap and placement **one at a time**; caps may need per-geo tuning | https://revenueflex.com/blog/interstitial-ad-best-practices-mobile-games/ |
| Rewarded continue | Revive at failure is the highest-intent moment. InMobi/Unity deck: **1 "watch video" revive per session/run**. Keep reward value below IAP value | https://unity.com/blog/the-fundamentals-of-rewarded-video-ad-placements ; https://pt.slideshare.net/inmobi/rewarded-video-ad-best-practices-for-placements-rewards |
| Rewarded frequency | Hyper-casual shows rewarded more often than casual/puzzle (no IAP to cannibalise) | https://www.chartboost.com/?p=5315 (search summary) |
| Hyper-casual meta | Unity lists 8 hyper-casual placements incl. skins, multipliers on end-of-level coins, chests/keys | https://unity.com/blog/8-ad-placements-to-boost-your-hyper-casual-ltv-meta-gameplay (title/summary only; fetch failed) |
| D1 benchmark | Hyper-casual publishers screen prototypes at ~**D1 ≥ 35–40%**, with high playtime per session | **[UNVERIFIED]** industry folklore; search failed |
| Tutorial | One wordless animated "tap" hand on the very first run; game starts on first tap; no menus before first play | **[UNVERIFIED]** search failed |
| Haptics | Apple HIG: use haptics consistently and in step with audio/visual feedback, don't overuse, respect the system setting. Light impact for routine hits, stronger for special events | https://developer.apple.com/design/human-interface-guidelines/playing-haptics **[UNVERIFIED: fetch failed, from general knowledge]** |

---

## 3. What makes the best ones sticky

1. **Instant restart and a tiny skill margin.** Every top title is one verb with a fail state reached in seconds. Messenger's version became a viral hit with scores in the teens, so being hard is fine if restarting is instant (TechCrunch, Engadget).
2. **"Perfect" rewards feed a visible meter.** Kickerinho World turns perfect hits into a **frenzy meter → bonus points** (PocketGamer). Juggling Fruits already has PERFECT ×2, but it's a one-off. A streak/fever meter turns it into a goal across consecutive kicks. [Stack/Helix perfect-combo pitch escalation: UNVERIFIED]
3. **Visible change at score thresholds.** Messenger's game changes after 10 points, and the Soccer Messenger clone adds "distractions" after 10. Juggling Fruits' fruit change every 10 points is the same proven beat. Make it louder (banner, sound, haptic, background shift).
4. **Collection meta on a currency loop.** Coins → skins/upgrades in Soccer Kick, Real Juggle and Kickerinho (100+ shirts). Players who can't beat their best still "progress".
5. **Scheduled or social reasons to return.** Crazy Kick's mini-tournament resets every few minutes. Messenger shows high scores per chat thread. Kickerinho has league rankings and seasonal costumes. A global Game Center board alone is a weak return hook. Friend-relative goals and timed content are stronger.
6. **Variety injections.** Keep Ups' falling risk/reward pickups and Real Juggle's modes (hoops, bricks, wind) are what reviewers praise as "keeps it interesting". Lack of variety is the top non-ad complaint (Soccer Kick "repetitive", Real Juggle "limited modes").
7. **Ads that respect the run.** The universal 1-star theme is interstitials too often, after every loss or level, or mid-action. Indie titles get praised specifically for **few ads** (Keep It Up!, Kickerinho reviewers).
8. **Fairness of physics/timing.** "Ball slips off foot" (Real Juggle), "timing feels vague" (Kickerinho World) and "unfair levels" (Crazy Kick) all hurt ratings. Readable hit windows matter more than realism.

---

## 4. Prioritized recommendations for Juggling Fruits

Effort: S ≈ under 1 day, M ≈ 1–3 days, L ≈ a week or more. None of these copies a specific game. Each is a general pattern seen across several titles.

### P0: protect ratings and D1
| # | Recommendation | Effort | Evidence |
|---|---|---|---|
| P0-1 | **Interstitial policy:** never in the first 2–3 runs of a fresh install / first ~3 min; then at most 1 per ≥ 90 s *and* ≥ 2–3 game-overs; never right after a rewarded continue or a new best; cap ~6–10/session. Show only at game-over, after the score has been displayed. Keep values remote-configurable so they can be tuned without a release | S–M | Facebook 60–90 s / 10 per session; Unity "later first ad improves retention"; competitor complaints (Real Juggle "forced ads after losing", Crazy Kick "every level", Soccer Kick mid-flight ads) |
| P0-2 | **Rewarded continue: exactly 1 per run, offered only when the run is worth saving** (e.g. score ≥ 10 or ≥ 50% of best), with a short countdown and a clear "No thanks". **Always pay out**: if the ad fails to load or show, either don't offer it or grant it anyway | S | InMobi/Unity "1 revive per session"; Crazy Kick complaint that the reward didn't pay out |
| P0-3 | **Remove Ads IAP (~$1.99–$2.99), keeping opt-in rewarded ads** ("remove forced ads" framing) + restore purchases. Optional bundle with coins | M | Every ad-supported competitor sells it ($0.99–$7.99); Lion's "Remove Forced Ads" keeps rewarded revenue |
| P0-4 | **Readable hit window:** visible PERFECT zone/flash, slightly generous hitbox on the first fruit, and a "so close" indicator when the fruit hits the grass just after a late tap. Tune each fruit's physics so it differs but stays readable | M | "Timing feels vague / narrow misses frustrate" (Kickerinho World), "unrealistic physics" (Real Juggle, Soccer Kick) |
| P0-5 | **Zero-friction first session:** first launch goes straight into play with an animated tap hint on the leg/fruit; no menus or popups before the first game-over; ATT/consent prompts after the first run, not at launch | S | Universal one-tap pattern [UNVERIFIED as a measured result]; Unity guidance to delay friction |

### P1: retention depth
| # | Recommendation | Effort | Evidence |
|---|---|---|---|
| P1-1 | **Perfect-streak meter / fever:** consecutive PERFECTs raise a multiplier (×2 → ×3 …) with rising pitch and haptic intensity; a normal kick resets it. Turns the existing PERFECT into a skill goal | M | Kickerinho World frenzy meter; [Stack-style escalating combo: UNVERIFIED] |
| P1-2 | **Make the 10-point fruit change a celebration:** short banner with the fruit name, sound sting, medium haptic, background tint; a "new fruit discovered" collection log | S | Messenger and clone change difficulty and visuals at 10 pts; collection meta drives return |
| P1-3 | **Haptics pass:** light impact per kick, a sharper one on PERFECT, success on new fruit / new best, error/heavy on drop; respect the system and an in-app toggle | S | Apple HIG playing haptics (fetch failed; general guidance) |
| P1-4 | **Daily return hooks:** daily reward (escalating 7-day calendar, streak-safe) and 3 simple daily missions ("reach fruit #3", "5 PERFECTs in a run", "kick 200 times") paying coins | M | Currency + collection loops in Soccer Kick, Kickerinho, Crazy Kick (keys/chests, tournament reset) |
| P1-5 | **Rewarded "double coins" at game-over** (separate from continue, opt-in, one per run) + a cheap **permanent Double Coins IAP** | S | Kickerinho's cheapest IAP is Double Coins; Unity hyper-casual "multiplier" placement |
| P1-6 | **Skin progress visibility:** an "X coins to next skin" bar on the game-over screen; consider making 2–3 of the 12 skins earnable via milestones (best score, fruit reached) rather than coins | S | Unlock-path pattern across Soccer Kick, Real Juggle, Kickerinho |
| P1-7 | **Store page:** title/subtitle carry "soccer / football / keepy uppy / juggling / kick" in each locale (pt-BR: "embaixadinha"; es: "dominadas/toques" [UNVERIFIED local terms; check]); first screenshot = gameplay with PERFECT and score caption; second = fruits; third = skins | S | Subtitle and keyword patterns of the highest-rated competitors |

### P2: growth and variety
| # | Recommendation | Effort | Evidence |
|---|---|---|---|
| P2-1 | **Friend-relative goals:** Game Center friends leaderboard / "beat [friend]'s score" target on the game-over screen; share card with score image | M | Messenger's thread leaderboard drove virality; Kickerinho league praised |
| P2-2 | **Occasional risk/reward pickups** (e.g. a golden fruit worth bonus coins that briefly changes physics) appearing at higher scores | M | Keep Ups reviewers: bonus items "keep it interesting"; variety is the top non-ad complaint |
| P2-3 | **Alternate modes or weekly challenge** (wind day, time attack, one fixed seed per week with its own board) | L | Real Juggle modes; Crazy Kick short-reset tournament; Soccer Kick "repetitive" complaints |
| P2-4 | **Seasonal / event skins** (World Cup 2026 aftermath, holidays) and timed store keywords | M | Kickerinho seasonal packs; Messenger game timed to Euro 2016; "Soccer 2024" naming |
| P2-5 | **Remote config + analytics funnels** (runs per session, game-over → continue opt-in, D1/D7) to A/B test the ad caps above | M | Unity/RevenueFlex: test one variable at a time, tune per geo |

---

## 5. Gaps / to verify next
- Stack/Helix Jump store data, D1 benchmark figures, tutorial and haptics sources: tool quota ran out.
- Google Play listings and ratings for the indie keepy-uppy games: not retrieved.
- Keep It Up! US page returned 404 on fetch; its rating comes from a search snippet only.
- Local-language keyword terms (pt-BR / es) need ASO tool confirmation.
