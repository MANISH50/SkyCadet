# Chai Tapri Tycoon: roadmap (Phase 1)

Status: **draft, waiting for the owner's approval.** No code has been written yet. Phase 2 (the playable MVP) starts only after approval.

The game in one line: you start with one roadside chai cart and grow it into a chai chain across Indian cities. It's a warm, funny, desi idle game that keeps earning while you're away.

A note on numbers: every price, share and target below is a **rough starting point**. Prices and portal rules change, so check them on the official page before you pay or sign anything.

---

## 0. Three ground rules (decided before anything else)

1. **No real money in the game economy.** The in-game money can never be cashed out, traded or won as a prize, and there are no paid spins or paid entry to anything. India's Promotion and Regulation of Online Gaming Act, 2025 bans online money games; ordinary social games like this one are allowed. Earnings come only from ads and from cosmetic or convenience purchases.
2. **In-game money is not "₹".** The game uses its own coins, so no one confuses them with real rupees:
   - **Chillar 🪙** (small change): the everyday currency, earned by selling chai and snacks.
   - **Elaichi 💚** (cardamom pods): the rare currency, earned free from daily rewards and ads, and later also sold for cosmetics and time-savers.
3. **No real brands or characters.** "Maggi" is a trademark, so the game sells **Masala Noodles** instead. The same goes for biscuit, tea and cola brands, cricket leagues and team names, and film stars. All art is original vector art drawn in code (see section 5).

---

## 1. Core gameplay loop

| When | What the player does | What they feel |
|---|---|---|
| **Every 10 seconds** | Tap the kettle to brew a cutting chai, watch coins pop out, buy the next upgrade the moment it's affordable. | "Tap, earn, buy" right away. |
| **Every 10 minutes** | Unlock a new item (bun-maska, samosa…), hire a staff member so an item runs on its own, hit a milestone (an item at level 25 sells twice as fast), upgrade the stall's look, maybe watch one optional ad for a "Rush Hour" boost. | Steady growth: the stall looks busier and earns more. |
| **Every day** | Come back and collect the earnings made while away (double them with an ad), claim the daily reward, finish 3 small "special orders", and every day or two do a **Nayi Shuruaat** (prestige reset) for a permanent bonus. | "My stall worked while I slept." |

The first minute must teach everything with no text walls: a glowing finger points at the kettle, then at the first upgrade, then at the first staff member.

---

## 2. Progression (rough numbers)

### Basic rules
- An item's next level costs **×1.15** of the last one.
- An item's earnings grow with its level, and **double** at levels 25, 50, 100 and 200 (milestones).
- Until you hire staff for an item, you have to tap it to make it sell. Once hired, the staff member sells it on their own, forever, even while you're away.

### Items (menu)

| # | Item | Unlock cost (🪙) | Earns per sale at level 1 | Sale time |
|---|---|---|---|---|
| 1 | Cutting Chai ☕ | free | 1 | 1 s |
| 2 | Bun-Maska 🍞 | 60 | 4 | 3 s |
| 3 | Samosa 🥟 | 720 | 30 | 6 s |
| 4 | Masala Noodles 🍜 | 8,640 | 260 | 12 s |
| 5 | Vada Pav 🍔 | 104,000 | 2,200 | 24 s |
| 6 | Kulhad Special 🏺 | 1,240,000 | 18,000 | 48 s |
| later | Jalebi, Pakora, Lassi, Poha… | arrive with cities and festivals | | |

Each unlock costs about 12× the last one. That way a new item arrives roughly every 5–10 minutes in the first hour.

### Staff (adults with funny names, one per item)

| Staff member | Runs | Hire cost (🪙) |
|---|---|---|
| Ramu Kaka | Cutting Chai | 100 |
| Pinky Didi | Bun-Maska | 1,500 |
| Sharma Uncle | Samosa | 18,000 |
| Bunty Bhaiya | Masala Noodles | 216,000 |
| Lata Aunty | Vada Pav | 2,600,000 |
| Ustad Ji | Kulhad Special | 31,000,000 |

Hiring costs about 25× the item's unlock cost. No child characters: a "chotu" serving tea is a child-labour joke, so the game doesn't have one.

### Stall upgrades (the whole stall earns more)

| Stall | Looks like | Earnings | Cost (🪙) |
|---|---|---|---|
| Thela | a handcart and a stove | ×1 | start |
| Tapri | tin roof, benches, a radio | ×2 | 5,000 |
| Chai Corner | a counter, a signboard, string lights | ×3 more | 250,000 |
| Chai Café | tables, a fan, a menu board | ×5 more | 10,000,000 |

### Cities (a fresh board each, with bigger numbers)

| City order | Earnings multiplier | Opens when |
|---|---|---|
| 1. Indore | ×1 | start |
| 2. Jaipur | ×3 | 1 billion 🪙 earned in Indore |
| 3. Lucknow | ×9 | the same rule, 1,000× higher each time |
| 4. Kolkata | ×27 | |
| 5. Mumbai | ×81 | |
| 6. Bengaluru | ×243 | |
| 7. Delhi | ×729 | |

Each city adds its own local item, for example dal baati or kachori in Jaipur and jhalmuri in Kolkata. Cities are real places (not brands), so they're safe to use.

### Prestige: "Nayi Shuruaat" (fresh start)
- **What it does:** you sell your chain in the current city and start over with zero coins, items and staff. In return you earn **Saakh ⭐** (reputation).
- **Formula:** Saakh earned = square root of (lifetime coins in this run ÷ 1,000,000), rounded down.
- **Reward:** each ⭐ adds **+2% to all earnings, forever**, in every city.
- **First reset:** worth doing at about 10 ⭐ (100 million coins), which a player reaches in roughly 2–3 hours of play spread over day 1–2. After that, a reset every 1–2 days feels good.

### Earnings while away
- Staff keep selling while the game is closed, at **50% speed**, for up to **2 hours** at the start.
- Upgrades ("Night Shift") raise the cap to 4, then 8 hours.
- One optional ad doubles the amount collected.

---

## 3. What keeps players coming back

| Feature | How it works |
|---|---|
| **Daily reward** | A 7-day calendar: coins on days 1–6, Elaichi plus a small cosmetic on day 7. Missing a day doesn't reset it to day 1; it just waits. Gentle, not punishing. |
| **Streak** | A flame counter for days in a row. At 3, 7 and 30 days you get a badge and a stall decoration. |
| **Special orders** | 3 small tasks a day, e.g. "Sell 200 samosas", "Hire a new staff member". Rewards are coins and Elaichi. |
| **Achievements** | About 30 badges ("First Lakh", "Samosa Samrat"…). Cheap to build, and they give long-term goals. |
| **Festival events** (v2) | Each runs 7–10 days, with a themed item, decorations and a small event shop. |

### Festival events

| Event | When | Theme |
|---|---|---|
| **Monsoon Special** | July–August | Rain on the screen, pakoras and adrak chai earn ×2, a tarpaulin stall skin. |
| **Cricket Season** | during big tournaments | "Match Day Rush": crowds arrive during a 10-minute "match"; a TV on the stall; generic teams only, no league or team names. |
| **Diwali Dhamaka** | October–November | Diyas and lights, a sweets item (kaju katli), a gift box per day. |
| **Holi Rang** | March | Coloured cups, thandai item, colour splashes when you tap. |
| Also: Independence Day, Christmas, New Year | | Small decorations only. |

---

## 4. Monetization

### Rewarded ads (the main income at first)
The player always chooses to watch; nothing is forced.

| Ad spot | Reward | Limit |
|---|---|---|
| "Double your away earnings" | 2× what the stall made while closed | once per return |
| "Rush Hour" boost | all earnings ×2 for 30 minutes; ads stack up to 4 hours | as wanted, up to the 4-hour cap |
| "Free Elaichi" | 10 Elaichi | 5 a day |
| "Festival chest" (v2) | a random event cosmetic | 1 a day |

**Interstitial ads** (full-screen ads between screens): none of our own. Game portals sometimes ask for an ad at natural breaks, such as after a Nayi Shuruaat or when changing cities. If they require it, the ad goes only there, never during tapping.

### What to sell (from v2, not in the MVP)
Indian players are price-sensitive: ₹19–₹49 sells best, and UPI makes small payments easy.

| Item | What it is | Price |
|---|---|---|
| Elaichi packs | 50 / 150 / 350 Elaichi | ₹19 / ₹49 / ₹99 |
| Stall skins | Retro Irani Café, Hill Station Hut, Diwali Lights… | ₹29–₹79 each |
| Cup and kettle skins | brass kettle, kulhad cups, steel tumbler… | ₹19 each |
| **Starter Pack** (one time) | 200 Elaichi + one skin | ₹49 |
| **Chai Patron** (one time) | permanent ×2 earnings, away cap +4 hours, a gold signboard | ₹149 |
| Season pass (v3) | extra rewards through one festival season | ₹99 |

Elaichi is spent on cosmetics and "time skips" (instantly receive 1 hour of earnings). Everything can also be earned free, only slower.

### What NOT to do (so players don't feel cheated)
- No paid random boxes (loot boxes) and no paid spins. Random rewards come only from free actions.
- No real-money anything: no cash prizes, no withdrawals, no "win real money" wording.
- No ad that interrupts tapping or appears without the player asking.
- No fake countdowns ("offer ends in 5:00!" that resets) and no guilt pop-ups.
- No "pay or wait 24 hours" walls. Progress must always be possible free.
- No selling power that breaks future leaderboards; competition stays fair.
- Don't make players lose progress for missing a day.

---

## 5. Tech stack and costs (total under ₹2,000)

| Thing | Choice | Cost |
|---|---|---|
| Game code | One HTML file with plain JavaScript; no framework, no build step. | ₹0 |
| Art | **Vector art drawn in code (SVG):** the stall, street, customers, staff and food are drawn as shapes with gradients and shadows in one warm palette, and animated with CSS (steam, flames, string lights, walking customers, flying coins, day → evening → night). Original, sharp on any screen, tiny in file size, and easy for Claude to change on request. No emoji in the game art (they look different on every phone). Approved style: `preview/style-preview.html`. | ₹0 |
| Sound | Short sounds made in code (Web Audio): a glass clink, coin chimes. | ₹0 |
| Font | Baloo 2 (free Google Font with Devanagari), with a system-font fallback. | ₹0 |
| Saving | The browser's local storage, with an "export save code" button as a backup. | ₹0 |
| Hosting | GitHub Pages (or Cloudflare Pages or itch.io). | ₹0 |
| Domain name | Optional: a `.in` name. Free alternative: the `username.github.io` address or an itch.io page. | about ₹500–900 for the first year (check the registrar; renewal is often higher) |
| Ads | The game portal's own ad SDK (CrazyGames or Poki). On your own site, Google AdSense for games later, once approved. | ₹0 to join |
| Payments | None in v1. From v2: the portal's own purchase system where offered, or Razorpay on your own site (KYC needed). | ₹0 setup; a small fee per sale (about 2% at Razorpay; check) |
| Analytics | The portal's dashboard, plus a free privacy-friendly counter (Cloudflare Web Analytics or GoatCounter). | ₹0 |
| Promotion | One small paid boost of a YouTube Short or a Reddit post, only once the game is liked. | ₹500–1,000 |
| Buffer | For surprises. | ₹300 |
| **Total** | | **about ₹800–2,000** |

**Not in this budget:** a Google Play developer account (US$25 one time, about ₹2,200). You're already planning one for SkyCadet; one developer account can publish many apps, so the Android version (v3) can share it at no extra cost.

---

## 6. MVP scope (the smallest version worth launching)

The aim: something a player enjoys for 3 days, that a portal will accept, built in about 2–3 weeks.

### In the MVP
- [ ] One city (Indore) with 6 items and 6 staff.
- [ ] Tap to sell; upgrades (×1.15 cost) with milestones at 25/50/100.
- [ ] Stall upgrades: Thela → Tapri → Chai Corner → Chai Café, each changing the stall's look.
- [ ] Earnings while away (50% speed, 2-hour cap), with a "Welcome back" screen.
- [ ] Auto-save every few seconds and on closing; export/import save code.
- [ ] Nayi Shuruaat (prestige) with Saakh ⭐.
- [ ] Daily reward calendar (7 days) and streak counter.
- [ ] 3 placeholder rewarded-ad spots: double away earnings, Rush Hour, free Elaichi. They show a "pretend ad" for now, ready to be connected to a real ad SDK.
- [ ] Short tutorial (pointing finger, 3 steps).
- [ ] Number formatting in Indian style (lakh and crore: 1,00,000 = 1 lakh), with a toggle for K/M/B.
- [ ] Sound on/off; a cheerful tone with funny Hinglish lines ("Ek cutting aur!").
- [ ] Works on a 360-px-wide phone, in portrait, with large tap targets; loads in under 2 seconds on 4G (file under about 500 KB).
- [ ] Graphics in the style of `preview/style-preview.html`: the stall grows visibly (Thela → Tapri → Chai Corner → Café), morning/evening/night sky, animated customers and staff, flying coins.

### Not in the MVP (later)
Cities 2–7, festival events, purchases, achievements, special orders, leaderboards, multiplayer, the Android app, Hindi-only text.

---

## 7. Launch plan: the first 1,000 players (no Instagram)

### Where to publish

| Place | How it works | Money | Notes |
|---|---|---|---|
| **Your own page** (GitHub Pages) | Free; you control it. | Nothing at first; AdSense later. | Use it for friends, testers and links. |
| **itch.io** | Free HTML upload; a good indie community. | Optional donations or "pay what you want". itch.io's default share is 10%, and you can change it. | Good first public home and feedback. |
| **CrazyGames** | Submit through the developer portal. New games start in **Basic Launch**: ads are off and no revenue is shared. If players like it, it moves to **Full Launch**, where ad revenue is shared through their SDK. | An ad revenue share. CrazyGames doesn't publish a standard split in its docs; one 2026 game jam's terms gave developers 60% of ad revenue. Payouts are reported as monthly, from €100. | Most realistic big portal for a beginner. |
| **Poki** | A human team reviews each submission; many are turned down. They prefer **web exclusive** (only on Poki on the open web). | Their site says: 50/50 on players Poki brings, 100% on players you bring yourself. | Big audience, but hard to get in. Exclusivity would rule out CrazyGames. |
| **GameDistribution / GameMonetize** | Open distribution networks that spread the game across many small sites. | Ad revenue share (check their current terms). | Extra reach; check that their terms don't clash with a Poki deal. |
| **Newgrounds** | Free upload; a community that likes quirky games. | Small. | Good for feedback. |

**Recommended order:** your own page + itch.io → collect feedback for 2 weeks → submit to **Poki** → if Poki says no or doesn't reply in about 3 weeks, go to **CrazyGames** (plus GameDistribution if you're not exclusive anywhere).

### Getting the first 1,000 players

| Week | Channel | What to do | Target |
|---|---|---|---|
| 1 | **WhatsApp** | Send the link to family, friends and college groups with a short message and a 15-second screen recording; put it on your WhatsApp Status 3 days running. Ask 10 friends to play daily and send feedback. | 50–100 players |
| 1–2 | **Reddit** | Post in r/incremental_games (use their weekly feedback thread first), r/WebGames, r/IndieGaming, r/IndianGaming. Read each subreddit's self-promotion rules first; tell the story ("I made a chai stall idle game"), not an ad. | 200–400 |
| 2–4 | **YouTube Shorts** | 3 Shorts a week: a devlog ("Day 1 of building a chai stall game"), funny moments ("Sharma Uncle sold 1 crore samosas"), before/after stall upgrades. Also post them on Moj, Josh and ShareChat (Indian short-video apps), and Facebook Reels. | 200–400 |
| 2–4 | **Communities** | Discord servers for indie and idle games, X (Twitter) with #indiedev and #screenshotsaturday, LinkedIn ("built a game on a ₹2,000 budget" stories do well there), Telegram gaming groups. | 100–200 |
| 3+ | **Portals** | Itch.io, then CrazyGames or Poki. A portal can bring thousands of players a day if the game does well. | the rest |
| any | **Offline fun** | A QR code poster at a real local chai stall ("Play the game, then have a real chai"). It makes a great Short too. | a few dozen, plus content |
| any | **In-game share** | A "Share with a friend" button that sends a WhatsApp message with your stall's numbers. Rewards are in-game Elaichi only. | word of mouth |

---

## 8. Scaling roadmap

| Version | When | New features |
|---|---|---|
| **v1: Launch** | Now → about 1,000 players | The MVP above. Ads through the portal. Fix what testers complain about. |
| **v1.1** | 2–4 weeks after launch | Cities 2–3 (Jaipur, Lucknow) with local items, achievements, special orders. |
| **v2: about 10,000 players** | 2–3 months | All 7 cities; festival events (Monsoon, Cricket Season, Diwali, Holi); cosmetics shop and Chai Patron purchase; cloud save with a simple login (a free tier of Supabase or Firebase) so progress survives a phone change; a weekly leaderboard ("Top chai sellers this week", in-game glory only); Hindi and English text toggle. |
| **v3: about 100,000 players** | 6–12 months | **Chai Street** multiplayer: visit friends' stalls, send a "free chai" gift each day, help each other's festival goals (all asynchronous, so it stays cheap to run); **Chai Mandali** clans with weekly team goals; season pass; more languages (Tamil, Bengali, Marathi, Telugu); an **Android app** made from the web game with a web wrapper (a Trusted Web Activity via Bubblewrap, or Capacitor), published with the same Google Play account as SkyCadet. |

---

## 9. Key numbers to track

| Number | What it means | Target |
|---|---|---|
| **Tutorial completion** | % of new players who finish the 3 tutorial steps. | over 85% |
| **Day-1 retention (D1)** | % of new players who come back the next day. | 30–40% |
| **D7** | ...after 7 days. | 10–15% |
| **D30** | ...after 30 days. | 4–6% |
| **Session length** | How long one visit lasts. | 6–10 minutes |
| **Sessions per day** | Idle games are short, frequent visits. | 3 or more |
| **Ad opt-in rate** | % of daily players who watch at least one rewarded ad. | 30–50% |
| **Ads per daily player** | Average rewarded ads watched per daily player. | 2–4 |
| **Ad revenue per daily player** | Ad earnings ÷ daily players. It depends a lot on country: players in India earn much less per ad than players in the US or Europe, which is why global portals matter. | Measure first; aim to grow it each month. |
| **Payer conversion** (v2+) | % of players who buy anything. | 0.5–2% |
| **Load time** | Time until the game is playable on 4G. | under 2 seconds |

Be realistic: 1,000 players will earn very little (likely a few hundred rupees at most). Real income starts at tens of thousands of regular players, so v1 is about learning what players love.

---

## 10. Main risks and how to avoid them

| Risk | How to avoid it |
|---|---|
| **The law** (online money games ban) | No cash-out, no prizes, no paid randomness, no betting words. Keep it a social game; if the government starts a registration scheme for social games, follow it. |
| **Trademarks** | No real brands (Maggi → Masala Noodles), no league or team names, no film stars, no copied characters. All art is original emoji and shapes. |
| **Low ad income from India-only players** | Publish on global portals, and write the game in simple English (Hinglish flavour) so anyone can play. |
| **Losing save data** (the browser clears storage) | Auto-save often, plus the export/import save code; cloud save in v2. |
| **Being turned down by portals** | Polish the first 5 minutes, follow their technical rules (fast loading, no outside links, their SDK only), and have a backup portal. |
| **Players feel cheated** | Follow the "what NOT to do" list in section 4. |
| **Too big a plan for one beginner** | Build only the MVP checklist. Every new idea goes into the v1.1/v2 list, not the current build. |
| **Copycats** | Ship fast, update often, build a community (Discord or WhatsApp channel). |
| **Privacy and consent** | v1 stores nothing personal: progress stays in the browser. Portals handle ad consent. Before adding AdSense or logins on your own site, add a privacy policy and a consent banner. |
| **Tax** | Ad and sales income is taxable. Keep a simple record of every payout; talk to a CA once income becomes regular. |

---

## Decisions for the owner

1. Approve the plan as is, or tell me what to change.
2. The in-game names: Chillar 🪙, Elaichi 💚, Saakh ⭐, Nayi Shuruaat. Keep them?
3. The starting city: Indore, or your own city?
4. Language: English with Hinglish flavour (recommended for global portals), or more Hindi?

After approval, Phase 2 builds the MVP as one HTML file in this folder, with step-by-step instructions to put it online for free.

---

## Sources (checked 2026-12-11)
- Online gaming law: [The Promotion and Regulation of Online Gaming Act, 2025 (India Code)](https://www.indiacode.nic.in/bitstream/123456789/22148/1/a2025-32.pdf), [PRS bill summary](https://prsindia.org/billtrack/the-promotion-and-regulation-of-online-gaming-bill-2025)
- CrazyGames: [requirements](https://docs.crazygames.com/requirements/intro/), [ad requirements](https://docs.crazygames.com/requirements/ads/), [FAQ](https://docs.crazygames.com/faq/), [a third-party 2026 guide (unofficial figures)](https://app.cinevva.com/guides/publish-game-crazygames)
- Poki: [Poki for Developers](https://sdk.poki.com/), [deals](https://sdk.poki.com/deals.html), [FAQ](https://sdk.poki.com/faq.html)
