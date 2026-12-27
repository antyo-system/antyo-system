# ANTYO

**Honest Life Mirrors for an AI That Truly Knows You.**

ANTYO is a modular suite of focused apps that share one identity, one database, and one read-only life-context layer. Each app is a mirror for a different part of life. Together they give an AI companion enough honest context to help — without turning the product into surveillance.

**Trust principle:** Sabbath Mode and per-domain privacy controls. Always an assistant, never surveillance.

---

## Architecture: Federated Apps, Shared Brain

Build pillars as standalone apps. Keep one Clerk `user_id` and one Supabase PostgreSQL project so later apps plug in with zero data migration.

```
  ANTYO Focus     ANTYO Health     ANTYO Finance     ANTYO Relationship
  (live wedge)    (next pillar)    (future)          (future)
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
```

| Layer | Role |
| --- | --- |
| **Apps** | Focused UX per pillar. Local-first where it matters. |
| **Shared identity** | One Clerk account. RLS via `requesting_user_id()` (`JWT sub`). |
| **Shared schema** | One Supabase project. Soft deletes, `updated_at` triggers, strict RLS. |
| **Signal layer** | `life_signals` + `daily_life_snapshots` for cross-pillar context. |
| **Story** | Auto-generated weekly reflections from real data. |
| **AI companions** | Read-only Context API / MCP. No per-app custom LLM rebuild. |

---

## Ecosystem Map

Pillar sequence for product and engineering:

| Order | Product | Positioning | Status |
| --- | --- | --- | --- |
| 1 | **ANTYO Focus** | *The Identity Mirror.* Plan vs Reality, honest CV tracking, 10,000-hour mastery. | Live on Google Play (`com.antyo.focus`, `antyo-mobile` v1.34.3) |
| 2 | **ANTYO Story** | *Character, Audience, Director.* Weekly arc reflections from real data. | Meta-layer; Phase 1 weekly review |
| 3 | **ANTYO Health** | *Your Energy Bar.* Passive sleep and stamina via Health Connect / wearables. | Next pillar (Phase 2) |
| 4 | **ANTYO Finance** | *Your Resource Ledger.* | Future pillar (Phase 3) |
| 5 | **ANTYO Relationship** | *Cultivated, Not Rushed.* | Future pillar (Phase 3) |

The 5-pillar Solo Leveling RPG remains progressive unlocks and lore. The public front door is **ANTYO**, led by Focus.

---

## Core Principles

1. **Local-First** — The device is the working copy. Cloud is backup, sync, and shared context.
2. **Low-Friction Signals** — Prefer automated capture (CV timer, Health Connect, weekly Story from Focus data) over manual-form gamification.
3. **Per-Domain Privacy** — Users choose which domains may be ingested, gamified, or read by AI.
4. **Sabbath Mode** — One switch pauses ingestion, gamification, and AI context reads at the database / RLS / API layer.

---

## Repo Triage

| Class | Repos | Role |
| --- | --- | --- |
| **Active Core** | [`antyo-mobile`](https://github.com/antyo-system/antyo-mobile), [`antyo-system`](https://github.com/antyo-system/antyo-system) | Flagship app; this repo is the master plan and shared-brain contract hub. |
| **Spec-Only** | [`antyo-story`](https://github.com/antyo-system/antyo-story), [`antyo-relationship`](https://github.com/antyo-system/antyo-relationship) | Narrative and relationship specs. Implementation waits for the shared contract. |
| **Legacy / Archive** | `antyo-focus`, `antyo-focus-web`, `antyo-finance`, `antyo-health`, this repo’s Next.js `app/` preview, and older prototypes | Freeze. Do not extend as the product source of truth. |

Full triage: [`docs/REPO_GOVERNANCE.md`](docs/REPO_GOVERNANCE.md).

---

## Canonical Specs

| Document | Purpose |
| --- | --- |
| [`docs/MASTER_PLAN.md`](docs/MASTER_PLAN.md) | Phased execution roadmap |
| [`docs/CORE_CONTRACT.md`](docs/CORE_CONTRACT.md) | Shared identity, schema, signals, privacy, MCP contract |
| [`docs/BRAND_ARCHITECTURE.md`](docs/BRAND_ARCHITECTURE.md) | Public name, tagline, pillar positioning |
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
- Add auto-generated **Weekly Story Review** from Focus data
