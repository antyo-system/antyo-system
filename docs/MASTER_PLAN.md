# ANTYO Master Plan

**Public name:** ANTYO  
**Tagline:** Honest Life Mirrors for an AI That Truly Knows You.  
**Trust principle:** Sabbath Mode + per-domain privacy. Always an assistant, never surveillance.

This plan is the execution sequence for the federated suite. Brand positioning lives in [`BRAND_ARCHITECTURE.md`](BRAND_ARCHITECTURE.md). Technical invariants live in [`CORE_CONTRACT.md`](CORE_CONTRACT.md).

---

## Product Sequence

Ship and deepen pillars in this order:

1. **ANTYO Focus** — *The Identity Mirror* (live flagship)
2. **ANTYO Story** — *Character, Audience, Director* (narrative meta-layer, starts in Phase 1 as weekly review)
3. **ANTYO Health** — *Your Energy Bar* (next pillar; HP & MP)
4. **ANTYO Finance** — *Your Resource Ledger* (future)
5. **ANTYO Relationship** — *Cultivated, Not Rushed* (future)

Every app shares **one Clerk `user_id`** and **one Supabase PostgreSQL project**.

---

## ANTYO RPG Life System

The suite keeps a full RPG Life System as the progression layer:

- **EXP, Levels, Quests (Daily / Main / Side), Streaks, Cooldowns, Penalties, Rewards**
- **HP & MP** from Health: physical stamina / vitality as HP, mental focus / recovery energy as MP, feeding daily capacity in Focus
- **5-Pillar Life Radar Chart** (`Focus`, `Finance`, `Health`, `Relationship`, `Story`) as the character sheet

XP, quests, and penalties come from real, low-friction signals. Sabbath Mode freezes streaks, quests, and penalties so rest is never punished.

Phase 1 runs the RPG loop on Focus signals. Phase 2 adds HP/MP. Phase 3 fills the remaining radar axes.

---

## Phase 1 — Now: ANTYO Focus + Shared Brain + Weekly Story

**Energy:** 100% on ANTYO Focus.

### Outcomes

- Play Store parity at **v1.34.3** (`antyo-mobile`, package `com.antyo.focus`, Android-first Expo / React Native + Kotlin MediaPipe CameraX).
- Store listing tightened. Short description:
  > Honest focus timer & Plan vs Reality calendar. Build your 10,000-hour identity.
- Shared Brain schema contract published and applied additively on the existing Clerk + Supabase project.
- RPG Life System remains live on Focus: EXP, Levels, Daily / Main / Side quests, Streaks, Cooldowns, Penalties, and Rewards from honest focus signals.
- Auto-generated **Weekly Story Review** from Focus data (no daily journal form).

### Workstreams

| Stream | Deliverable |
| --- | --- |
| Flagship | Keep Focus honest: CV timer, Plan vs Reality dual-timeline, 10,000-hour mastery. |
| RPG | Drive EXP, Levels, Quests, Streaks, Cooldowns, Penalties, and Rewards from real Focus signals. |
| Identity | Preserve Clerk Third-Party Auth and `requesting_user_id()` RLS on `users`, `skills`, `pillars`, `plans`, `sessions`, `projects`, `milestones`, `tasks`, `user_settings`, `sync_events`. |
| Contract | Apply [`schema/001_shared_brain_contract.sql`](schema/001_shared_brain_contract.sql): `domain_privacy_settings`, `life_signals`, `daily_life_snapshots` including RPG snapshot fields. |
| Story | Generate a weekly arc from Focus sessions, plans, discipline score, and RPG progress. User reads and optionally annotates. |
| Privacy | Sabbath Mode and per-domain controls enforced in schema, RLS, and API — even while only Focus is live. Sabbath freezes streaks, quests, and penalties. |
| Brand | Public copy uses **ANTYO** and Focus as *The Identity Mirror*. |

### Exit criteria

- Play Store build matches v1.34.3 product behavior.
- Shared Brain tables exist with RLS, indexes, and `updated_at` triggers.
- Focus RPG progression still awards EXP and tracks quests/streaks from real sessions.
- A signed-in user can receive a weekly Story review generated from Focus signals.
- Sabbath Mode blocks new signal ingestion, freezes RPG streaks/quests/penalties, and blocks AI context reads.

---

## Phase 2 — ANTYO Health + First Cross-Pillar AI Loop

Add **passive Health signals** so the companion can tell effort from depletion.

### Outcomes

- ANTYO Health writes sleep and stamina signals through Health Connect / wearables.
- Daily **HP** (physical stamina / vitality) and **MP** (mental focus / recovery energy) land on `daily_life_snapshots`.
- HP and MP feed daily capacity in Focus: low energy lowers the honest ask for the day.
- `life_signals` carries Focus + Health events into `daily_life_snapshots`.
- First cross-pillar AI aha: low sleep + heavy Focus schedule → the companion knows when to push and when to tell the user to rest.
- Health axis of the 5-Pillar Life Radar Chart becomes live.

### Workstreams

| Stream | Deliverable |
| --- | --- |
| Health app | Standalone ANTYO Health client on the shared Clerk + Supabase backend. |
| Passive capture | Sleep, stamina, and related energy signals. Manual logs only as fallback. |
| HP / MP | Snapshot `hp_score` and `mp_score` from Health signals. |
| Snapshot | Daily snapshot includes Focus load, Health energy, HP, MP, and RPG state. |
| AI loop | Read-only Context API / MCP: `get_daily_snapshot`, `get_recent_signals`, `get_cross_pillar_context`. |
| Privacy | Health domain can be disabled independently. Sabbath still pauses ingestion, RPG ticks, and AI reads. |

### Exit criteria

- Health signals land in the shared brain under the same `user_id`.
- HP and MP are visible as daily capacity inputs to Focus.
- Companion responses can cite Focus + Health context without a custom in-app LLM.
- Users can withhold Health from AI reads while still using the Health app.

---

## Phase 3 — ANTYO Finance & ANTYO Relationship

Expand only after Focus + Health + AI retention is proven.

### Outcomes

- **ANTYO Finance** (*Your Resource Ledger*) on the shared backend.
- **ANTYO Relationship** (*Cultivated, Not Rushed*) on the shared backend.
- Story weekly arcs can include resource and relationship context when those domains are enabled.
- Full **5-Pillar Life Radar Chart** with live `Focus`, `Finance`, `Health`, `Relationship`, and `Story` scores.
- Full cross-pillar companion context across enabled domains.

### Workstreams

| Stream | Deliverable |
| --- | --- |
| Finance | Standalone ledger app. Writes finance signals; does not fork identity or schema conventions. |
| Relationship | Standalone relationship app. Low-friction events over CRM-style busywork. |
| Radar | `pillar_scores` JSONB on daily snapshots covers all five pillars. |
| Story | Weekly narrative can weave Focus, Health, Finance, Relationship, and RPG progress when permitted. |
| MCP | Same read-only tools; broader domain coverage; privacy filters unchanged. |

### Exit criteria

- Finance and Relationship share Clerk + Supabase + `life_signals`.
- No user-data migration from Focus or Health.
- Cross-pillar context respects per-domain AI-read flags.
- The radar chart can render all five pillars from snapshot `pillar_scores`.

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
- RPG progress that depends on tedious manual forms.
- Public copy that leads with the retired acronym or a cold Life OS dashboard.

---

## Decision Record

| Decision | Choice |
| --- | --- |
| Product shape | Federated apps, shared brain |
| Flagship | ANTYO Focus, live on Google Play |
| Progression | ANTYO RPG Life System: EXP, Levels, Quests, Streaks, Cooldowns, Penalties, Rewards, HP/MP, 5-Pillar Life Radar Chart |
| Next sensing pillar | Health, before Finance and Relationship |
| Story | Meta-layer; weekly auto-review from real data |
| AI | One read-only Context API / MCP |
| Privacy | Per-domain controls + Sabbath Mode at DB/RLS/API; Sabbath freezes streaks, quests, and penalties |
| This repo | Master plan and contract hub; legacy Next.js preview stays buildable |
