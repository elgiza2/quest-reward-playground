## Manual withdrawal and horse fulfillment (owner request)
- [x] Verify TON horse purchases and the 0.22 TON withdrawal verification fee before recording them as paid; fixed the connected-wallet horse checkout button and repeat-payment guard.
- [x] Store withdrawal and horse requests, notify the Telegram community owner/admins, and show pending/delivered states; /101 supports manual completion and withdrawal rejection with balance refund.
- [x] 55 focused payment/permission tests pass; phone preview has no page errors and bot owner lookup succeeds. No real transfer was sent and authorized admin completion could not be exercised; publishing remains stopped.

# Roadmap

## Payment repair — publishing stopped by owner
- [x] Repair TON store checkout without publishing: wallet request no longer waits for history refresh, mainnet is required, pending orders recheck automatically without new charges. 49 focused tests pass; mobile/desktop wallet picker works with no runtime errors. Live order is pending with no matching TON event; a funded wallet approval is still needed to verify real delivery end-to-end.
- [x] Horse delivery and withdrawals now use the owner's later manual-admin workflow; automatic NFT/payout delivery is no longer the requested path.
- [x] The 0.22 TON fee and horse payments require matching server-verified TON events; withdrawal balances are reserved and refunded on admin rejection.
- [ ] Verify one real payment and manual fulfillment end-to-end — requires a funded player wallet and the authorized admin's real transfer/delivery.
- Publishing is cancelled at the owner's request; do not deploy these changes.

## Current payment audit and home horse motion
- [x] Recheck live TON provider and recorded orders without sending money: TON events and published wallet manifest return HTTP 200, 42 focused tests pass, no shop orders exist. Wallet picker and withdrawal-unavailable notice verified; actual purchase still requires a funded wallet and approval, and payouts require a funded fulfillment service.
- [x] Make the home horse motion clearly visible and smooth: perspective sway verified running on phone and desktop, reduced-motion disables animation, images load and no page errors occur. Changes remain unpublished.

## Collapsible side navigation and text rules
- [x] Replace the center dock with one contrasting capsule at the bottom side; all seven destinations, selection closing, outside press and Escape verified on phone and desktop without page errors.
- [x] Align caption rules, supporting line spacing and section separators across the app without changing content or prices; visually checked on phone and desktop.

## Requested bot task
- [x] Add @gata67osbot as an app-opening task alongside NEON HORSE; saved task verified in the mobile list and four task tests pass. Pending design changes remain unpublished.

## Home mark and Telegram app opening
- [x] Audit payment verification and withdrawal availability: TON events provider responds successfully, no stored shop orders exist, matching tests pass, payout service remains unavailable and its fee uncollectable.
- [x] Refine navigation and page motion for a restrained, fast experience with reduced-motion support.
- [x] Recompose the home hero with the horse behind the lettering and 70s at the side instead of a small badge; verify phone/desktop placement.
- [x] Make /101 in the bot open the existing protected admin screen without changing authorization; Telegram accepts the command in its menu.
- [x] Replace private-chat startapp links with direct Mini App buttons; button destinations and permission tests pass.
- [ ] Publish the current home and bot opening changes — cancelled by the owner; keep changes in preview until new approval.
- [ ] Verify real Telegram button launch and authorized admin session after publishing — needs the owner to open a fresh /start and /101.
- [ ] Verify a real TON purchase end-to-end — needs a player's funded wallet and transaction approval; no money was transferred.

## Community replacement
- [x] Remove the remaining legacy app tasks as requested; retain only NEON HORSE and preserve player balances.
- [x] Remove stale community links from fallback tasks and persisted lists; published task destination reads back as NeonHorseClub.
- [x] Request publishing with the owner's approval so new welcome messages use the current community button; tests verify both keyboards.
- [ ] Owner requests a fresh /start message after deployment — existing Telegram messages retain their original buttons and cannot be bulk-edited without their message IDs.
- [x] Replace the former community with NeonHorseClub in bot links and the join task; live task reads back in the mobile UI and seven focused tests pass.
- [ ] Verify a real NeonHorseClub join reward — bot administrator membership confirmed; waits on a real player completing the task.

## Redesign — ANIME poster, full games, FLINT (branch `redesign/anime-full-games`, not merged)
- [x] Merchant TON address changed to the owner-provided address; payment tests updated and passing.
- [x] Currency renamed STON/HPO → FLINT (FLNT); app name stays STONE. Price query key now includes "FLNT" plus both contract addresses so cached prices cannot cross currencies.
- [x] ANIME/Mikasa poster redesign: vivid red `#e10600`, cream type, black ink, gold accent via shared tokens; game start/pause/game-over screens use the red poster field.
- [x] All 15 arcade games rebuilt as full games: 3 lives, levels, enemies/obstacles, pickups, combos, start/pause/game-over screens, best scores. Seeded replay verification unchanged.
- [x] Exposed Telegram bot token removed from README (rotate it in BotFather — it was public); `.env` untracked and gitignored.
- [ ] Complete a real wallet connection and TON transfer — blocked: requires the owner's wallet approval and funded TON balance.

- [x] Repair wallet connection configuration and verify the wallet selection flow.
- [x] Repair broken game cover images and verify all fifteen covers load.
- [x] Review TON transfer construction and run payment validation tests (40 tests passed).
- [ ] Complete a real wallet connection and TON transfer — blocked: requires the owner's wallet approval and funded TON balance.

- [x] Replace the shared design and page layouts with clean editorial red/cream/black typography inspired by the three uploaded references.
- [x] Show the new nine duck collectible posters with clear prices and honest pending-payment states.
- [x] Add and exercise fifteen distinct canvas arcade games, with seeded server replay and capped rewards.
- [x] Enforce one verified, single-use games ad before each rewarded start; keep paid/practice access clearly separated.
- [x] Show the global withdrawal date: 10 December 2026 at 04:19 UTC (three days after the owner clarification); never imply that fees guarantee a payout.
- [ ] Verify admin task add/edit/delete end-to-end — blocked: no authorized session can be supplied for this external Supabase project; validation and permission tests pass.
- [x] Check phone/desktop pages, media, relevant tests and save changes.

- [x] Replace the merchant TON address with the owner-provided address across all payment flows and test the exact destination.

## External blockers
- Existing Monetag zone retained; provider confirmation is not configured, so rewarded play stays inactive and only practice is available.
- Live Telegram rewards, funded TON payments and NFT/payout delivery need authorized real-service sessions; do not claim tested without them.

## Import from utya-miner (Dec 2026)
- [x] Copy code, install dependencies, create database tables in the connected database.
- [x] Re-upload media to this project; 36 unused legacy files removed.
- [ ] Connect the Telegram bot: token saved; verification and webhook move wait on publishing (public address) and owner approval of the switch.
- [ ] After publishing: replace the old address utya-miner.lovable.app in bot.ts and tonconnect.ts with the new one.
- [x] Existing player records: skipped by the owner; app starts empty (can import later from exports).
- [ ] MONETAG_POSTBACK_SECRET for rewarded ads — waits on the owner.

## Arcade expansion (owner request)
- [x] Refresh all existing arcade artwork for the new colourful interface.
- [x] Add three complete seeded, replay-verified games: plane flying, apple catching and Plinko.
- [x] Update arcade counts, metadata, rewards and tests; capture and verify all eighteen covers.

## Arcade final polish
- [x] Put Cloud Pilot, Apple Harvest and Plinko Rush at the front of the arcade catalog.
- [x] Verify all three games, pause/resume and mobile game-screen positioning.
- [x] Remove avoidable Three.js and older-Telegram compatibility warnings; refresh stale app metadata.

## Home headline
- [x] Replace the former 'Mine Your Flint' headline with the owner-chosen 'Mine Your X' in the home hero and its accessible heading; the cube keeps 'Ride. Play. Earn.'

## Interface colour and motion refresh (owner request)
- [x] Apply the owner-approved free-choice palette: deep petrol glass, electric lime and coral; refresh shared interface colours and bottom navigation.
- [x] Finish playful, polished motion and bot interactions while keeping the glass/horse identity and respecting reduced motion.
- [x] Verify the updated home and wallet on phone and desktop, including navigation and motion.

## Glass redesign + horses (Dec 2026)
- [x] Black/white glass look on all pages with the 3D glass cube hero on home (in-game canvases keep their own colours).
- [x] Replace duck characters with elegant horse art and names (15 game cover screenshots still show the old gameplay captures).
- [x] Replace FLNT with X Empire (X), including the official contract, live prices, labels and tests.
- [x] Change the wallet verification fee from 0.5 TON to 0.22 TON and update its transaction tests.
- [x] Welcome gift: every new player gets $20 worth of the coin once, with a one-time welcome screen.
- [x] Remove the 'Withdrawals scheduled' notice from the wallet page (owner request).
- [x] Re-ask the gift and coin questions with different coins (owner rejected the listed ones twice).
- [ ] Make the $20 X Empire welcome gift really withdrawable (owner's choice) — blocked: no payout service exists yet; needs a funded payout wallet and fulfillment service. Until then the app must not promise a cash withdrawal.

## Plane game replacement + live-service audit (owner request)- [x] Replace Cloud Pilot with Sky Boom: a no-wagering multiplier flight where players bank points before the seeded crash, with a clear explosion and quick next rounds.
- [x] Refresh its catalog artwork and verify cash-out, pause, explosion and the next round on mobile.
- [x] Align bot links with the real bot, add /games and /invite, set bot profile/commands/menu, and connect message delivery to the published app.
- [x] Audit TON payments: shop orders are verified on-chain; the 0.22 TON verification charge is disabled while payouts are unavailable.
- [ ] Real withdrawals — blocked: needs a funded payout wallet and payout service.
- [x] Repair Telegram /start no-response: verified the real bot and webhook, confirmed the owner's update registered, and sent a signed /start test through the published route; Telegram accepted the welcome with no pending errors.
- [ ] Live real TON purchase — needs the owner's wallet.
- [x] Full tests (130) pass; preview gameplay showed no console or network errors.

## Bottom bar + full 3D look (owner request)
- [x] Make the bottom navigation a small capsule floating in the middle of the screen, clear of every edge.
- [x] Mount one shared WebGL glass scene behind every page so the whole bot reads as 3D, with reduced-motion and hidden-tab guards.
- [x] Give cards, primary buttons and the dock physical depth (base edge, press-down action).
- [ ] Publish the centered capsule and the 3D stage — awaits the owner's go-ahead; the preview holds them for now.
- [x] Float the bottom capsule in the middle of the screen (owner's repeated request) and verify it on phone.
- [x] Make the home-page horse move: idle motion plus pointer parallax, with reduced-motion support.

## Top bar finish (owner request)
- [x] Keep the top logo as STONE. and make the top bar very transparent so the scene shows through; verified on home and games on phone.

## Bottom bar transparency + 3D video everywhere (owner request)
- [x] Make the bottom navigation capsule transparent to the same degree as the top bar (16% surface fill plus the same frosted blur) while keeping its gold icons and labels clearly readable; verified on phone.
- [ ] Give every screen its own looping 3D video-style visual so the whole bot reads as 3D motion, starting with the shop the owner is viewing; keep reduced-motion posters and the existing reward logic untouched.
- [ ] Bring the always-visible bottom bar back with all destinations shown instead of the single icon toggle; the owner's placement answer (bottom center vs. side) is still open, so the bar is built in the bottom center until they choose.
- [x] Give the restored bar smooth signature motion and a distinctive color of the agent's choosing that suits the bot palette; verify the slide, the icon feedback and legibility on phone.
- [x] Change the shop's items (artwork and presentation) on the agent's own taste, keeping prices, purchase flow and reward logic untouched; verify on phone.

## Shop item artwork refresh
- [x] Replace all three shop item clips and posters with new dark-glass renders (crate, tickets, horse energy) served as CDN asset pointers; prices, product ids, checkout and reward logic untouched.
- [x] Verify the shop on phone: three cards show the new clips at 16:9, tags CRATE / 01, TICKETS / 02, ENERGY / 03, odds and prices readable, buy buttons clickable, no page errors; 13 shop tests pass.

## Daily wheel and Hasawi Horse
- [x] Daily Lucky Wheel (/wheel): one server-rolled spin per UTC day, prize set changes daily, 7-day streak doubles; featured on home and games.
- [x] Hasawi Horse (/hasawi): desert horse runner with local best score.
- [x] Add wheel and horse buttons to the bot's start and games keyboards; delivery waits on publishing and switching the bot to this project.
- [ ] Verify a real Telegram daily spin and credited balance — requires opening the published new app from the bot.
- [x] Payment wallet changed to the owner's new TON address.
- [x] Replace the six imported legacy tasks with NEON HORSE and @gata67osbot; verify in the tasks screen.

- [x] Make the wheel spin 5–8 full rotations with a random stop, including a non-reward preview outside Telegram.

## Current owner payment audit and smooth motion
- [x] Fix withdrawal currency/state mapping and rejection refunds; database rollback-only checks passed without retaining fixtures.
- [x] Harden TON fee/horse confirmation recovery; live TON events and wallet manifest return 200, and the new receiving address is used for all payments.
- [x] Smooth shared page transitions and game motion with reduced-motion and hidden-tab safeguards; fixed 60 Hz runner timing and freeze decorative 3D while playing.
- [x] Verify mobile/desktop wallet picker, runner jump/restart, arcade pause/resume and wheel rotation; 170 tests pass, no page errors or overflow, reduced motion runs zero animations.
- [x] Remove the ads requirement from withdrawals on both the page and server; verified fee, delivered horse and balance requirements remain. Zero-ad X/GRAM reservation/refund checks passed.
- [x] Add nine existing collectible horses to the wallet background with light group motion; all nine images load on phone/desktop, balances and withdrawal controls remain readable.
- [ ] Verify a real fee transfer and manual withdrawal end-to-end — requires a funded player wallet, authorized admin transfer and publishing/switching the bot to this project; no real funds were sent or payments claimed confirmed.

## All payment buttons (current request)
- [x] Keep the TON approval window accessible above horse checkout and withdrawal fee windows; all nine horse and all three shop checkout tests pass, including the 0.22 TON fee and cancellation recovery.
- [x] Verify wallet selection from all nine horses, three shop products and wallet on phone/desktop; no page errors. Read payment handlers, manifest, repeat-confirmation flow and database fulfillment rules; settled records and permissions untouched.
- [ ] Verify real wallet approval, on-chain confirmation and Telegram launch — requires a funded player's approval and publication/switching to this project; simulated checkout tests and signed-out wallet selection do not prove a real transfer.

## Wallet connection and manual admin requests
- [ ] Diagnose the actual wallet connection failure — public manifest/icon respond 200; waits on the player's error screenshot and publication of this project for a real Telegram launch.
- [x] Notify the admin when a horse purchase request is created, then separately after verified payment; retry failed notifications during authenticated refresh without repeating recorded successful deliveries. Pending horse purchases appear in admin with completion disabled until paid.
- [x] Preserve manual withdrawal/horse fulfillment and verified payment requirements; 38 focused tests pass. Real notification/payment fulfillment still requires the owner's Telegram launch and wallet approval.
- [x] Identify the current Telegram community owner: verified @HASSAWY through Telegram, with no stored additional Telegram admins.
- [x] Send the owner the configured receiving TON wallet address.
- [ ] Publish the completed changes and switch the bot webhook/menu and public wallet links to this project's published origin — the owner requested publication, then rejected the publish approval; no deployment or bot switch occurred. Wait for renewed approval.

## Running horses on Home
- [x] Replace Home's moving geometric objects with three articulated running glass horses; preserve other screens and reduced-motion/gameplay safeguards.
- [x] Check moving, visible horses on phone and desktop; saved changes, build OK.
- [ ] Publish running horses and payment/admin changes — renewed publish request was rejected in the approval card again; no publication or Telegram switch happened.
