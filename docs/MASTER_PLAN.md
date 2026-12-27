# ANTYO Master Plan

**Public name:** ANTYO  
**Tagline:** Honest Life Mirrors for an AI That Truly Knows You.  
**Trust principle:** Sabbath Mode + per-domain privacy. Always an assistant, never surveillance.  
**Brand arc:** Master your Time first, then master your Money.

This plan is the execution sequence for the federated suite. Brand positioning lives in [`BRAND_ARCHITECTURE.md`](BRAND_ARCHITECTURE.md). Technical invariants live in [`CORE_CONTRACT.md`](CORE_CONTRACT.md).

---

## Product Sequence

Ship and deepen pillars in this order:

1. **ANTYO Focus** — *The Identity Mirror* (live flagship)
2. **ANTYO Story** — *Character, Audience, Director* (narrative meta-layer, starts in Phase 1 as weekly review)
3. **ANTYO Finance** — *Your Resource Ledger* (Phase 2)
4. **ANTYO Health** — *Your Energy Bar* (Phase 3; HP & MP)
5. **ANTYO Relationship** — *Cultivated, Not Rushed* (Phase 3)

Every app shares **one Clerk `user_id`** and **one Supabase PostgreSQL project**.

---

## ANTYO RPG Life System

The suite keeps a full RPG Life System as the progression layer:

- **EXP, Levels, Quests (Daily / Main / Side), Streaks, Cooldowns, Rewards**
- **Soft Stakes:** timed Weekly Quests / Challenges unlock bonus rewards only when completed on time
- **Humane Statuses** (`low_stamina`, `recovery_mode`, `deep_flow`) and **Recovery Quests**
- **HP & MP** for self-regulation: rest refills HP/MP; deep work spends MP
- **5-Pillar Life Radar Chart** (`Focus`, `Finance`, `Health`, `Relationship`, `Story`)

Earned EXP and Levels are never deducted. Missed days do not harshly punish the user. Unreleased radar pillars render as Locked / Fogged Territory.

XP and quests come from real, low-friction signals. Sabbath Mode freezes streaks, quests, and status pressure so rest is never punished.

Phase 1 runs the RPG loop on Focus signals and fogs unreleased radar axes. Phase 2 unlocks Finance. Phase 3 unlocks Health HP/MP and Relationship.

---

## Phase 1 — Now: ANTYO Focus + Shared Brain + Weekly Story

**Energy:** 100% on ANTYO Focus.

### Outcomes

- Play Store parity at **v1.34.3** (`antyo-mobile`, package `com.antyo.focus`, Android-first Expo / React Native + Kotlin MediaPipe CameraX).
- Store listing tightened. Short description:
  > Honest focus timer & Plan vs Reality calendar. Build your 10,000-hour identity.
- Shared Brain schema contract published and applied additively on the existing Clerk + Supabase project, including the `life_signals` migration.
- RPG Life System remains live on Focus: EXP, Levels, Daily / Main / Side quests, Streaks, Cooldowns, Soft Stakes, Statuses, Recovery Quests, and Rewards from honest focus signals.
- Auto-generated **Weekly Story Review** from Focus data (no daily journal form).
- Radar chart shows Focus (and Story when available); Finance, Health, and Relationship render as Locked / Fogged Territory.

### Workstreams

| Stream | Deliverable |
| --- | --- |
| Flagship | Keep Focus honest: CV timer, Plan vs Reality dual-timeline, 10,000-hour mastery. |
| RPG | Drive EXP, Levels, Quests, Streaks, Soft Stakes, Statuses, Recovery Quests, and Rewards from real Focus signals. Never deduct earned EXP or Levels. |
| Identity | Preserve Clerk Third-Party Auth and `requesting_user_id()` RLS on `users`, `skills`, `pillars`, `plans`, `sessions`, `projects`, `milestones`, `tasks`, `user_settings`, `sync_events`. |
| Contract | Apply [`schema/001_shared_brain_contract.sql`](schema/001_shared_brain_contract.sql): `domain_privacy_settings`, `life_signals`, `daily_life_snapshots` including RPG snapshot fields and `active_statuses`. |
| Story | Generate a weekly arc from Focus sessions, plans, discipline score, and RPG progress. User reads and optionally annotates. |
| Radar | Keep all five `pillar_scores` in the data model. Unreleased pillars render as fogged territory. |
| Privacy | Sabbath Mode and per-domain controls enforced in schema, RLS, and API — even while only Focus is live. |
| Brand | Public copy uses **ANTYO** and Focus as *The Identity Mirror*. Play Store copy stays scoped to shipped Focus features. |

### Exit criteria

- Play Store build matches v1.34.3 product behavior.
- Shared Brain tables exist with RLS, indexes, and `updated_at` triggers.
- Focus RPG progression still awards EXP and tracks quests/streaks from real sessions.
- A signed-in user can receive a weekly Story review generated from Focus signals.
- Sabbath Mode blocks new signal ingestion, freezes RPG streaks/quests/status pressure, and blocks AI context reads.

---

## Phase 2 — ANTYO Finance + Time × Money AI Loop

Master Time first, then Money. Finance ships as a standalone app with zero hardware dependency.

### Outcomes

- **ANTYO Finance** evolves from [`antyo-finance`](https://github.com/antyo-system/antyo-finance) v0.4.0 onto the shared Clerk + Supabase + `life_signals` contract.
- Low-friction capture: CSV / bank-statement import, receipt scan, and 2-tap quick-add.
- Day-1 bank OAuth is out of scope.
- Finance axis of the 5-Pillar Life Radar Chart unlocks; Health and Relationship stay fogged.
- First cross-pillar AI loop: Time + Money insights (focus load vs spend, planned work vs cash pressure).

### Workstreams

| Stream | Deliverable |
| --- | --- |
| Finance app | Standalone ANTYO Finance client on the shared backend. |
| Capture | CSV/statement import, receipt scan, 2-tap quick-add. Manual ledger only as fallback. |
| Snapshot | Daily snapshot includes Focus load and Finance summary. |
| AI loop | Read-only Context API / MCP: `get_daily_snapshot`, `get_recent_signals`, `get_cross_pillar_context`. |
| Privacy | Finance domain can be disabled independently. Sabbath still pauses ingestion, RPG ticks, and AI reads. |

### Exit criteria

- Finance signals land in the shared brain under the same `user_id`.
- Users can import or quick-add money events without bank OAuth.
- Companion responses can cite Focus + Finance context without a custom in-app LLM.
- Users can withhold Finance from AI reads while still using the Finance app.

---

## Phase 3 — ANTYO Health & ANTYO Relationship

Expand after Focus + Finance + AI retention is proven.

### Outcomes

- **ANTYO Health** (*Your Energy Bar*) writes passive sleep and stamina signals through Health Connect / Apple HealthKit / wearables.
- Daily **HP** and **MP** land on `daily_life_snapshots` without manual-input burnout.
- HP and MP feed daily capacity in Focus and Finance: low energy lowers the honest ask for the day.
- **ANTYO Relationship** (*Cultivated, Not Rushed*) writes privacy-first reflection / journal signals.
- Full **5-Pillar Life Radar Chart** with live scores; no remaining fogged axes once both apps ship.
- Full cross-pillar companion context across enabled domains.

### Workstreams

| Stream | Deliverable |
| --- | --- |
| Health | Standalone Health app. Passive-first capture. HP/MP power statuses such as `low_stamina` and `recovery_mode`. |
| Relationship | Standalone relationship app. Low-friction reflection signals over CRM-style busywork. |
| Radar | `pillar_scores` JSONB covers all five pillars as live axes. |
| Story | Weekly narrative can weave Focus, Finance, Health, Relationship, and RPG progress when permitted. |
| MCP | Same read-only tools; broader domain coverage; privacy filters unchanged. |

### Exit criteria

- Health and Relationship share Clerk + Supabase + `life_signals`.
- No user-data migration from Focus or Finance.
- HP and MP are visible as daily capacity inputs.
- Cross-pillar context respects per-domain AI-read flags.

---

## Phase 4 — Ecosystem & Super-Subscription

After the suite is real:

- Shared ANTYO account across installed apps.
- Super-subscription that unlocks the suite without collapsing apps into one Super App.
- Companion layer (Azul, Azel, Kaori) as the cross-app intelligence surface.
- RPG Life System unlocks, titles, and radar progression across the full suite.

---

## Non-Goals Until the Matching Phase

- One bloated 5-in-1 Super App as the product.
- A custom LLM chat rebuilt inside each pillar app.
- Manual daily journal forms as the Story core loop.
- Day-1 bank OAuth for Finance.
- Hard penalties that deduct earned EXP or Levels.
- RPG progress that depends on tedious manual forms.
- Play Store copy that overpromises wearable, IoT, or unshipped pillars.
- Public copy that leads with the retired acronym or a cold Life OS dashboard.

---

## Decision Record

| Decision | Choice |
| --- | --- |
| Product shape | Federated apps, shared brain |
| Flagship | ANTYO Focus, live on Google Play |
| Next pillar | Finance in Phase 2, then Health + Relationship in Phase 3 |
| Progression | ANTYO RPG Life System with Soft Stakes, humane Statuses, and Recovery Quests |
| Radar | All five pillars in data; unreleased axes fogged |
| Story | Meta-layer; weekly auto-review from real data |
| AI | One read-only Context API / MCP |
| Privacy | Per-domain controls + Sabbath Mode at DB/RLS/API |
| This repo | Master plan and contract hub; legacy Next.js preview stays buildable |
