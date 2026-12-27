# ANTYO

**Honest Life Mirrors for an AI That Truly Knows You.**

ANTYO is a modular suite of focused apps that share one identity, one database, and one read-only life-context layer. Each app is a mirror for a different part of life. Together they give an AI companion enough honest context to help — without turning the product into surveillance.

**Trust principle:** Sabbath Mode and per-domain privacy controls. Always an assistant, never surveillance.

**Brand arc:** Master your Time first, then master your Money.

---

## Vision

Build an honest Life Operating System that helps humans live consciously, intentionally, and sustainably across 5 core pillars: Focus, Finance, Health, Relationship, and Story. AI companions guide that work from real life context.

## The Problem

Modern life is fragmented across disconnected apps: timers, expense trackers, health logs, and journals. The result is scattered data, weak self-awareness, no cross-domain feedback loop, and AI assistants that only see isolated fragments.

## The Solution

A modular suite of focused apps (**Federated Apps**), each sharp in one life domain, backed by one identity and one **Shared Brain** (`life_signals` + `daily_life_snapshots`). The suite pairs that brain with a humane RPG Life System, Per-Domain Privacy, and Sabbath Mode.

---

## Architecture: Federated Apps, Shared Brain

Build pillars as standalone apps. Keep one Clerk `user_id` and one Supabase PostgreSQL project so later apps plug in with zero data migration.

```
  ANTYO Focus     ANTYO Finance    ANTYO Health     ANTYO Relationship
  (live wedge)    (Phase 2)        (Phase 3)        (Phase 3)
        \              |                 |                  /
         \             |                 |                 /
          v            v                 v                v
                 Shared Brain (Clerk + Supabase)
                 users · domain tables · life_signals
                 daily_life_snapshots · domain_privacy_settings
                              |
                              v
                    ANTYO Story (narrative meta-layer)
                    weekly arc from real signals
                              |
                              v
              AI Companion Context API / MCP (read-only)
              Azul · Azel · Kaori
                              |
                              v
                 ANTYO RPG Life System
                 EXP · Levels · Quests · Streaks
                 Soft Stakes · Statuses · Recovery Quests
                 HP / MP · 5-Pillar Life Radar Chart
```

| Layer | Role |
| --- | --- |
| **Apps** | Focused UX per pillar. Local-first where it matters. |
| **Shared identity** | One Clerk account. RLS via `requesting_user_id()` (`JWT sub`). |
| **Shared schema** | One Supabase project. Soft deletes, `updated_at` triggers, strict RLS. |
| **Signal layer** | `life_signals` + `daily_life_snapshots` for cross-pillar context. |
| **Story** | Auto-generated weekly reflections from real data. |
| **AI companions** | Read-only Context API / MCP. No per-app custom LLM rebuild. |
| **RPG Life System** | EXP, Levels, Quests, Streaks, Cooldowns, Soft Stakes, humane Statuses, Recovery Quests, Rewards, HP/MP, and the 5-Pillar Life Radar Chart. |

---

## Ecosystem Map

Pillar sequence for product and engineering:

| Order | Product | Positioning | Status |
| --- | --- | --- | --- |
| 1 | **ANTYO Focus** | *The Identity Mirror.* Plan vs Reality, honest CV tracking, 10,000-hour mastery. | Live on Google Play (`com.antyo.focus`, `antyo-mobile` v1.34.3) |
| 2 | **ANTYO Story** | *Character, Audience, Director.* Weekly arc reflections from real data. | Meta-layer; Phase 1 weekly review |
| 3 | **ANTYO Finance** | *Your Resource Ledger.* Low-friction capture: CSV/bank-statement import, receipt scan, 2-tap quick-add. | Next pillar (Phase 2) |
| 4 | **ANTYO Health** | *Your Energy Bar.* Passive HP & MP via Health Connect / Apple HealthKit / wearables. | Phase 3 |
| 5 | **ANTYO Relationship** | *Cultivated, Not Rushed.* Privacy-first reflection and journal signals. | Phase 3 |

The public front door is **ANTYO**, led by Focus. The **5-Pillar Life Radar Chart** (`Focus`, `Finance`, `Health`, `Relationship`, `Story`) is the core character sheet. Unreleased pillars render as **Locked / Fogged Territory**, never as empty zero axes.

---

## ANTYO RPG Life System

ANTYO treats growth as a life-game with honest inputs and humane recovery.

| Mechanic | Role |
| --- | --- |
| **EXP** | Earned from real completed signals. Earned EXP and Levels are never deducted. |
| **Levels** | Character progression across the suite. Focus already ships a 10,000-hour mastery ladder. |
| **Quests** | Daily, Main, and Side quests generated from real plans and signals. |
| **Streaks** | Consistency across days of honest execution. Missed days do not strip earned progress. |
| **Cooldowns** | Recovery windows so the system does not demand endless output. |
| **Soft Stakes** | Timed Weekly Quests / Challenges unlock bonus rewards only when completed on time. Plan vs Reality stays an honest mirror. Opportunity cost is the tension. |
| **Statuses** | Humane buffs and debuffs such as `low_stamina`, `recovery_mode`, and `deep_flow`. |
| **Recovery Quests** | Lightweight returns, e.g. “Complete one 15-minute focus block to restore rhythm.” |
| **Rewards** | EXP, titles, unlocks, and companion recognition for real progress. |
| **HP** | Physical stamina. Rest refills HP. |
| **MP** | Focus / mental energy. Deep work spends MP; rest refills it. |
| **5-Pillar Life Radar Chart** | Character sheet for `Focus`, `Finance`, `Health`, `Relationship`, and `Story`. Unreleased axes stay fogged. |

**Anti-burnout guardrail:** EXP and quests come from real, low-friction signals. Tough days become statuses and recovery quests, so opening the app while struggling stays safe. **Sabbath Mode** freezes streaks, quests, and status pressure so rest is never punished.

---

## Core Principles

1. **Local-First** — The device is the working copy. Cloud is backup, sync, and shared context.
2. **Low-Friction Signals** — Prefer automated capture (CV timer, statement import, receipt scan, Health Connect, weekly Story from Focus data) over manual-form gamification.
3. **Per-Domain Privacy** — Users choose which domains may be ingested, gamified, or read by AI.
4. **Sabbath Mode** — One switch pauses ingestion, gamification, and AI context reads at the database / RLS / API layer.

---

## Repo Triage

| Class | Repos | Role |
| --- | --- | --- |
| **Active Core** | [`antyo-mobile`](https://github.com/antyo-system/antyo-mobile), [`antyo-system`](https://github.com/antyo-system/antyo-system) | Flagship app; this repo is the master plan and shared-brain contract hub. |
| **Phase 2 base** | [`antyo-finance`](https://github.com/antyo-system/antyo-finance) | Evolve into standalone ANTYO Finance on the shared contract. |
| **Spec-Only** | [`antyo-story`](https://github.com/antyo-system/antyo-story), [`antyo-relationship`](https://github.com/antyo-system/antyo-relationship) | Narrative and relationship specs. Implementation waits for the shared contract. |
| **Legacy / Archive** | `antyo-focus`, `antyo-focus-web`, `antyo-health`, this repo’s Next.js `app/` preview, and older prototypes | Freeze. Do not extend as the product source of truth. |

Full triage: [`docs/REPO_GOVERNANCE.md`](docs/REPO_GOVERNANCE.md).

---

## Canonical Specs

| Document | Purpose |
| --- | --- |
| [`docs/MASTER_PLAN.md`](docs/MASTER_PLAN.md) | Phased execution roadmap |
| [`docs/CORE_CONTRACT.md`](docs/CORE_CONTRACT.md) | Shared identity, schema, signals, privacy, RPG fields, MCP contract |
| [`docs/BRAND_ARCHITECTURE.md`](docs/BRAND_ARCHITECTURE.md) | Public name, tagline, pillar positioning, RPG Life System |
| [`docs/REPO_GOVERNANCE.md`](docs/REPO_GOVERNANCE.md) | Repo roles and change rules |
| [`docs/schema/001_shared_brain_contract.sql`](docs/schema/001_shared_brain_contract.sql) | Additive Supabase migration for the shared brain |

---

## This Repository

`antyo-system` is the **canonical master plan and shared-brain contract hub**.

The Next.js app in `app/` is a legacy 5-in-1 web preview. Keep it building for the existing Vercel preview. Ship product work in the federated apps, starting with `antyo-mobile`.

```bash
npm install
npm run dev      # local preview of the legacy web mockup
npm run lint
npm run build
```

---

## Current Focus (Phase 1)

100% energy on **ANTYO Focus**:

- Ship Play Store parity at **v1.34.3**
- Tighten the store listing
- Establish the Shared Brain schema contract
- Keep the RPG Life System honest: EXP, Levels, Quests, Streaks, Soft Stakes, and Recovery Quests from real Focus signals
- Render unreleased radar pillars as Locked / Fogged Territory
- Add auto-generated **Weekly Story Review** from Focus data

---

## Long-Term Vision

ANTYO is not just an application.

Long-term, ANTYO is envisioned as:
- A deeply personalized AI companion
- A life-aware system connected to environment and devices
- A bridge between human intention and automated action
- A foundation for future wearable and embodied systems

The ultimate goal is simple:
To help humans live consciously, intentionally, and sustainably
in an increasingly complex world.
