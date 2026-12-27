# ANTYO Repo Governance

`github.com/antyo-system` holds many experiments. This file is the triage so work lands in the right place.

**This repo (`antyo-system`)** is the canonical master plan and shared-brain contract hub.

---

## Active Core

| Repo | Visibility | Role |
| --- | --- | --- |
| [`antyo-mobile`](https://github.com/antyo-system/antyo-mobile) | Private | **Flagship.** ANTYO Focus. Package `com.antyo.focus`. Play Store v1.34.3. Clerk + Supabase RLS. Local-first sync. |
| [`antyo-system`](https://github.com/antyo-system/antyo-system) | Public | **Contract hub.** Master plan, brand architecture, core contract, shared-brain SQL, repo governance. |

Product changes for Focus happen in `antyo-mobile`. Contract changes happen here first, then apps adopt them.

---

## Phase 2 Base

| Repo | Role | Rule |
| --- | --- | --- |
| [`antyo-finance`](https://github.com/antyo-system/antyo-finance) | Starting point for standalone ANTYO Finance | Evolve from v0.4.0 onto the shared Clerk + Supabase + `life_signals` contract. Low-friction capture first. No day-1 bank OAuth. No second backend. |

---

## Spec-Only

| Repo | Role | Rule |
| --- | --- | --- |
| [`antyo-story`](https://github.com/antyo-system/antyo-story) | Story narrative spec: Character, Audience, Director | Keep as spec. Phase 1 weekly review may start inside Focus; a standalone Story app waits for the shared contract. |
| [`antyo-relationship`](https://github.com/antyo-system/antyo-relationship) | Relationship spec: Cultivated, Not Rushed | Keep as spec until Phase 3. Privacy-first reflection signals. |

Do not start a second backend in these repos.

---

## Phase 3 Homes

| Future app | Intended home | Current GitHub state |
| --- | --- | --- |
| ANTYO Health | New or revived `antyo-health` on the shared contract | [`antyo-health`](https://github.com/antyo-system/antyo-health) is an empty 2025 stub |
| ANTYO Relationship | `antyo-relationship` after the spec is implemented on the shared contract | Spec-only today |

Phase 2 starts Finance. Phase 3 starts Health and Relationship.

---

## Legacy / Archive (Freeze)

Do not extend these as the product source of truth. Archive or freeze when convenient.

| Repo / surface | Why frozen |
| --- | --- |
| This repo’s Next.js `app/` | Legacy 5-in-1 web mockup. Keep lint/build green for the Vercel preview. |
| [`antyo-focus`](https://github.com/antyo-system/antyo-focus) | Older web Focus (Vercel). Superseded by `antyo-mobile`. |
| [`antyo-focus-web`](https://github.com/antyo-system/antyo-focus-web) | Earlier web Pomodoro prototype. |
| [`Bank-Code`](https://github.com/antyo-system/Bank-Code) | Historical Focus archive. |
| [`focus-flow-timer`](https://github.com/antyo-system/focus-flow-timer) | Side timer experiment. |
| [`antyo-health`](https://github.com/antyo-system/antyo-health) | Empty stub until Phase 3 revival on the shared contract. |
| [`Antyo-Garage`](https://github.com/antyo-system/Antyo-Garage) | Unrelated / side project. |
| [`antyo-pullup`](https://github.com/antyo-system/antyo-pullup) | Side experiment. |

Learning repos, client work, and unrelated products under the same GitHub user are out of ANTYO scope.

---

## Change Rules

1. **Contract first.** Schema, RLS, signal types, privacy flags, progression fields, and MCP tools change in this repo before apps depend on them.
2. **One brain.** New apps use the existing Clerk instance and Supabase project.
3. **No silent forks.** Do not copy Focus tables into a new database.
4. **Additive migrations.** Prefer new tables/columns. Soft-delete instead of hard-delete.
5. **Privacy is not optional.** Sabbath and per-domain flags ship with the first shared-brain migration.
6. **Legacy preview.** Keep `npm run lint` and `npm run build` passing in this repo. Do not grow the Next.js mockup into the Super App.

---

## Document Map

| File | Owner question |
| --- | --- |
| [`MASTER_PLAN.md`](MASTER_PLAN.md) | What ships in which phase? |
| [`BRAND_ARCHITECTURE.md`](BRAND_ARCHITECTURE.md) | What do we call it, and in what order? |
| [`CORE_CONTRACT.md`](CORE_CONTRACT.md) | What must every app implement? |
| [`schema/001_shared_brain_contract.sql`](schema/001_shared_brain_contract.sql) | What SQL creates the shared brain? |
| This file | Which repo is allowed to move? |
