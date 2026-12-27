# ANTYO Core Contract

This is the technical contract every ANTYO app must follow. Brand sequence lives in [`BRAND_ARCHITECTURE.md`](BRAND_ARCHITECTURE.md). Schema SQL lives in [`schema/001_shared_brain_contract.sql`](schema/001_shared_brain_contract.sql).

**Invariant:** one Clerk `user_id`, one Supabase PostgreSQL project, additive schema, strict RLS.

---

## 1. Shared Identity

| Item | Rule |
| --- | --- |
| Auth | Clerk Third-Party Auth |
| User id | Clerk `sub`, stored as `TEXT` (example: `user_2abc…`) |
| JWT | Template `supabase`, `aud` / `role` = `authenticated` |
| RLS helper | `requesting_user_id()` reads `request.jwt.claims ->> 'sub'` |
| Forbidden | `auth.uid()` as the ownership check — Clerk ids are not UUIDs |

```sql
CREATE OR REPLACE FUNCTION requesting_user_id()
RETURNS TEXT AS $$
  SELECT NULLIF(
    current_setting('request.jwt.claims', true)::json->>'sub',
    ''
  )::TEXT;
$$ LANGUAGE SQL STABLE;
```

`users.id` is the Clerk user id. Every owned row uses `user_id TEXT NOT NULL REFERENCES users(id)`.

Apps must send the Clerk JWT as the Supabase Bearer token. The `authenticated` role needs table `GRANT`s; RLS alone is not enough.

---

## 2. Shared Schema Conventions

Existing Focus tables (source of truth in `antyo-mobile`):

`users`, `skills`, `pillars`, `plans`, `sessions`, `projects`, `milestones`, `tasks`, `user_settings`, `sync_events`

New tables follow the same conventions.

| Convention | Rule |
| --- | --- |
| Primary key | `TEXT` (UUID string generated on device) |
| Ownership | `user_id TEXT` → `users(id) ON DELETE CASCADE` |
| Timestamps | `created_at`, `updated_at TIMESTAMPTZ DEFAULT NOW()` |
| Soft delete | `deleted_at TIMESTAMPTZ` — reads filter `deleted_at IS NULL` |
| `updated_at` | `BEFORE UPDATE` trigger `update_updated_at_column()` |
| RLS | Enabled on every user table. Users touch only their rows. |
| Sync | Local-first. Last-write-wins on `updated_at`. |
| Naming | `snake_case` in Postgres, `camelCase` in clients |

### RLS pattern

```sql
USING (user_id = requesting_user_id())
WITH CHECK (user_id = requesting_user_id());
```

`users` uses `id = requesting_user_id()`.

### Soft-delete reads

Client and API queries for live data:

```sql
WHERE user_id = requesting_user_id()
  AND deleted_at IS NULL
```

---

## 3. Unified Signal Layer

Pillar apps keep their domain tables. Cross-app intelligence reads a thin signal layer.

### `life_signals`

Append-friendly events from any ANTYO app.

| Column | Purpose |
| --- | --- |
| `id` | Client UUID |
| `user_id` | Clerk id |
| `domain` | `focus` \| `health` \| `finance` \| `relationship` \| `story` |
| `signal_type` | Stable verb, e.g. `focus.session.completed`, `health.sleep.recorded` |
| `source_app` | `antyo-focus`, `antyo-finance`, `antyo-health`, … |
| `source_record_id` | Optional domain-table id |
| `occurred_at` | When the life event happened |
| `payload` | JSONB summary safe for companions (no raw camera frames, no secrets) |
| `created_at` / `updated_at` / `deleted_at` | Standard audit columns |

Writers: the owning app, after local commit.  
Readers: the same user; AI only through the companion contract.

### `daily_life_snapshots`

One row per user per local date. Pre-aggregated context for Story weekly review and AI.

| Column | Purpose |
| --- | --- |
| `snapshot_date` | User-local date |
| `timezone` | IANA zone used to bucket the day |
| `focus_summary` / `health_summary` / `finance_summary` / `relationship_summary` / `story_summary` | JSONB per domain; `NULL` if no data or domain withheld |
| `cross_pillar_notes` | Optional derived hints (e.g. sleep vs planned load) |
| `hp_score` | Optional/nullable. Phase 3 HP from Health passive signals. |
| `mp_score` | Optional/nullable. Phase 3 MP from Health passive signals. |
| `pillar_scores` | Optional/nullable JSONB character sheet for the 5-Pillar Life Radar Chart |
| `xp_delta` | Optional/nullable. Later-phase EXP gained on that local date. Earned EXP is never deducted. |
| `active_statuses` | Optional/nullable JSONB list of later-phase buffs, humane debuffs, and recovery quests |
| `rpg_state` | Optional/nullable JSONB summary for later-phase progression |

Unique: `(user_id, snapshot_date)`.

Phase 1 snapshots may contain Focus + Story, Mastery Level, streak, and fogged `pillar_scores`. Phase 2 fills `finance_summary`. Phase 3 fills Health (`health_summary`, `hp_score`, `mp_score`) and Relationship. Later-phase fields stay null until those signals exist.

`pillar_scores` shape:

```json
{
  "focus": { "score": 72, "state": "live" },
  "finance": { "score": null, "state": "fogged" },
  "health": { "score": null, "state": "fogged" },
  "relationship": { "score": null, "state": "fogged" },
  "story": { "score": 40, "state": "live" }
}
```

All five pillars stay in the data model. Scores are 0–100 when `state` is `live`. Unreleased pillars use `state: "fogged"` and `score: null`. UI renders those axes as **Locked / Fogged Territory**, never as empty zero axes. A privacy-withheld live domain is omitted or `null` without pretending the pillar is unreleased.

`active_statuses` example:

```json
[
  { "id": "low_stamina", "kind": "debuff" },
  { "id": "recovery_mode", "kind": "debuff" },
  { "id": "deep_flow", "kind": "buff" },
  { "id": "restore_rhythm", "kind": "recovery_quest", "prompt": "Complete one 15-minute focus block to restore rhythm" }
]
```

---

## 4. Per-Domain Privacy & Sabbath Mode

Stored in `domain_privacy_settings` (1:1 with `users`).

### Per-domain flags

For each domain (`focus`, `health`, `finance`, `relationship`, `story`):

| Flag | Meaning when `false` |
| --- | --- |
| `*_ingest_enabled` | App must not write new `life_signals` for that domain |
| `*_ai_read_enabled` | Companion / MCP must omit that domain |
| `*_gamification_enabled` | No EXP, levels, quests, streaks, statuses, recovery quests, rewards, or progression feedback for that domain |

Relationship and Story AI-read default to **off** until the user opts in. Focus ingest defaults to **on** so the flagship loop works. Finance ingest defaults to **on** once the user starts Finance. Health ingest defaults to **on** once the user connects Health, still independently revocable.

### Sabbath Mode

`sabbath_mode_enabled = true` pauses, at DB / RLS / API:

1. **Ingestion** of new `life_signals` and snapshot generation  
2. **Gamification** across domains, including EXP, quests, streaks, cooldowns, statuses, recovery quests, and rewards  
3. **AI context reads** (`get_daily_snapshot`, `get_recent_signals`, `get_cross_pillar_context`)

Sabbath Mode freezes streaks, quests, and status pressure so rest is never punished. The user can still open their own historical rows. Sabbath is rest, not lockout.

Apps must check settings before local gamification. The database still rejects signal inserts and companion reads while Sabbath is on.

### Enforcement points

| Layer | Duty |
| --- | --- |
| Client | Honor flags before capture, XP, and companion UI |
| RLS / triggers | Reject signal writes when Sabbath or domain ingest is off |
| Companion API / MCP | Read-only; filter by Sabbath and `*_ai_read_enabled` |
| Snapshots | Omit withheld domains; skip generation during Sabbath |

---

## 5. Progression System

The shared brain stores enough progression state for every app and companion to render the same character. Phase 1 stays small. Later mechanics are optional and signal-gated.

### Phase 1 — Core now

| Mechanic | Contract rule |
| --- | --- |
| **Mastery Level** | Focus 10,000-hour ladder from real sessions. Never reduced as punishment. |
| **Radar** | `pillar_scores` for Focus, Finance, Health, Relationship, Story; unreleased axes fogged |
| **Consistency / Streak** | Lightweight streak from honest qualifying days. A missed day does not strip earned Levels. |
| **Weekly Story Review** | Auto-generated from Focus signals |

### Later phases — Signal-gated / optional

| Mechanic | Contract rule |
| --- | --- |
| **Quests** | Daily, Main, and Side quests; completion is signal-backed |
| **Soft Stakes** | Timed Weekly Quests / Challenges grant bonus rewards only when completed on time |
| **Statuses** | Buffs and humane debuffs in nullable `active_statuses` |
| **Recovery Quests** | Lightweight returns stored in nullable `active_statuses` |
| **HP / MP** | Nullable `hp_score` / `mp_score`, gated to Phase 3 Health passive signals |
| **EXP** | Nullable `xp_delta`; awarded from real `life_signals`. Never deducted. |

### Guardrails

- Gamification reads `domain_privacy_settings.*_gamification_enabled`.
- Sabbath Mode freezes streak changes and later-phase quest/status pressure.
- Hard penalties are forbidden: no EXP deduction, no Level loss, no harsh missed-day punishment.
- Companions may read progression snapshot fields through `get_daily_snapshot` when Sabbath is off.
- Apps must not invent a second progression ledger outside this contract.
- Phase 1 writers may leave `active_statuses`, `hp_score`, `mp_score`, and `xp_delta` null.

---

## 6. AI Companion / MCP Contract (Read-Only)

The AI Companion Context API / MCP (read-only) never writes life data through this contract. Callers use the user’s Clerk JWT. Public guidance personas, where described, are Azul & Azel.

### Tools

#### `get_daily_snapshot`

```
get_daily_snapshot({ date: "YYYY-MM-DD" })
```

Returns the `daily_life_snapshots` row for that date, with withheld domains nulled. Includes `hp_score`, `mp_score`, `pillar_scores`, `xp_delta`, `active_statuses`, and `rpg_state` when present.  
If Sabbath is on: `{ "paused": true, "reason": "sabbath_mode" }`.

#### `get_recent_signals`

```
get_recent_signals({
  domains?: Domain[],
  since?: ISO-8601,
  limit?: number  // default 50, max 200
})
```

Returns recent `life_signals` for allowed domains only.

#### `get_cross_pillar_context`

```
get_cross_pillar_context({
  lookback_days?: number  // default 7, max 28
})
```

Returns a compact bundle:

- privacy + Sabbath state (no secrets)
- daily snapshots in range
- recent signals for AI-readable domains
- derived cross-pillar hints when the inputs exist

Example hint: Focus planned load high + Finance spend spike → Time + Money tension. Later, low HP/MP can join that hint.

### Hard rules

- Read-only. No insert/update/delete tools.
- JWT required. Scope is always `requesting_user_id()`.
- Honor Sabbath and per-domain AI-read flags even if the model asks.
- Payload hygiene: no camera frames, no raw Health Connect tokens, no finance account numbers.
- If a domain is off, omit it. Do not infer it from other domains.

SQL helpers for these reads are in the shared-brain migration.

---

## 7. App Writer Rules

1. Authenticate with the shared Clerk app.
2. Use the shared Supabase project.
3. Keep domain tables local-first; emit `life_signals` after a successful local write.
4. Use the contract’s `domain` and `signal_type` strings.
5. Check `domain_privacy_settings` before ingest and gamification.
6. Write Phase 1 progression from real signals. Leave later-phase snapshot fields null until those signals exist.
7. Never create a second user id space.
8. Never add a parallel privacy table.

---

## 8. Compatibility

Apply [`schema/001_shared_brain_contract.sql`](schema/001_shared_brain_contract.sql) **after** the Focus initial schema in `antyo-mobile` (`supabase/migrations/001_initial_schema.sql`). The shared-brain migration is additive: it reuses `requesting_user_id()` and `update_updated_at_column()`.
