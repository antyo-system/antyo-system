# ANTYO System — Agent Guide

This repository is the **canonical ANTYO master plan and shared-brain contract hub**.

Public name: **ANTYO**. Tagline: *Honest Life Mirrors for an AI That Truly Knows You.*

## Read First

1. [`README.md`](README.md) — suite map and current focus
2. [`docs/BRAND_ARCHITECTURE.md`](docs/BRAND_ARCHITECTURE.md) — name, tagline, pillar positioning
3. [`docs/MASTER_PLAN.md`](docs/MASTER_PLAN.md) — phased roadmap
4. [`docs/CORE_CONTRACT.md`](docs/CORE_CONTRACT.md) — identity, schema, signals, privacy, MCP
5. [`docs/REPO_GOVERNANCE.md`](docs/REPO_GOVERNANCE.md) — which repo is active

## Architecture

- **Federated apps, shared brain:** standalone pillar apps, one Clerk `user_id`, one Supabase project.
- **Sequence:** Focus (live) → Story weekly meta-layer → Finance → Health + Relationship.
- **Flagship code** lives in [`antyo-mobile`](https://github.com/antyo-system/antyo-mobile) (`com.antyo.focus`), not in this Next.js preview.
- **RLS identity:** `requesting_user_id()` from Clerk JWT `sub`. User ids are `TEXT`.
- **Signals:** `life_signals` + `daily_life_snapshots`.
- **Progression System:** Phase 1 ships Mastery Level, fogged 5-Pillar Life Radar Chart, Consistency/Streak, and Weekly Story Review. Later optional mechanics include Quests, Soft Stakes, `active_statuses`, Recovery Quests, and Phase 3 HP/MP.
- **Privacy:** per-domain flags and Sabbath Mode enforced at DB / RLS / API. Sabbath freezes streaks and later-phase quest pressure.
- **AI:** AI Companion Context API / MCP (read-only): `get_daily_snapshot`, `get_recent_signals`, `get_cross_pillar_context`. Public guidance personas are Azul & Azel.

## Working in This Repo

- Prefer editing `docs/` and the contract SQL over expanding the legacy UI.
- The Next.js app in `app/` is a frozen 5-in-1 preview. Keep `npm run lint` and `npm run build` passing. Do not rebuild it as the Super App.
- If you touch the preview, keep changes minimal and safe.
- This Next.js version may differ from older training data. Check `node_modules/next/dist/docs/` before changing app code.

## Do Not

- Reintroduce the retired public acronym.
- Add a second user-id or privacy model.
- Deduct earned EXP or Levels as a penalty.
- Treat spec-only or frozen legacy repos as the implementation source of truth.
