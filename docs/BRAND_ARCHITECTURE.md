# ANTYO Brand Architecture

Brand and technical specs stay aligned: one public name, one suite, one shared brain.

---

## Public Name

**ANTYO**

Use **ANTYO** on the front door, store listings, and public copy.

The expansion “Analyst Navigation Tracking Your Optimization” is retired from public-facing language. Internal history may mention it; product surfaces do not.

---

## Core Tagline

> Honest Life Mirrors for an AI That Truly Knows You.

Each app is a mirror. The shared brain lets an AI companion see the person clearly enough to help.

**Brand arc:** Master your Time first, then master your Money.

---

## Trust Principle

**Sabbath Mode** and **per-domain privacy controls** sit on the front of the brand.

> Always an assistant, never surveillance.

Users can pause the system. Users can withhold a domain from ingestion, gamification, or AI reads. Enforcement belongs in the database, RLS, and API — see [`CORE_CONTRACT.md`](CORE_CONTRACT.md).

---

## Suite Positioning

Modular suite. One shared brain. Pillars unlock in this order:

### 1. ANTYO Focus — Flagship Wedge (Live)

**The Identity Mirror.**

- Plan vs Reality dual-timeline
- Honest CV tracking (on-device MediaPipe + CameraX)
- 10,000-hour mastery
- Phase 1 progression: Mastery Level, fogged radar, Consistency/Streak

Public Focus lines that remain in use:

- *Where your focus goes, your identity grows.*
- *Stop planning. Start becoming.*

Play Store short description:

> Honest focus timer & Plan vs Reality calendar. Build your 10,000-hour identity.

### 2. ANTYO Story — Narrative Meta-Layer

**Character, Audience, Director.**

Story turns real signals into a weekly arc. The user is the character, the audience, and the director.

Weekly reflections are auto-generated from Focus (and later Finance, Health, and other enabled domains). Manual daily journal forms are not the core loop.

### 3. ANTYO Finance — Next Pillar (Phase 2)

**Your Resource Ledger.**

Money as capacity and constraint, after Time is honest.

- Evolve from `antyo-finance` v0.4.0
- Zero hardware dependency
- Low-friction capture: CSV / bank-statement import, receipt scan, 2-tap quick-add
- Day-1 bank OAuth is out of scope

This unlocks Time + Money cross-pillar AI insights.

### 4. ANTYO Health — Phase 3

**Your Energy Bar.**

Passive-first sleep and stamina via Health Connect / Apple HealthKit / wearables.

- **HP** — physical stamina and vitality; rest refills HP
- **MP** — mental focus and recovery energy; deep work spends MP, rest refills it

HP and MP power self-regulation and daily capacity in Focus and Finance.

### 5. ANTYO Relationship — Phase 3

**Cultivated, Not Rushed.**

Privacy-first reflection and journal signals. Bonds grow through intentional progression. Relationship context stays behind the strictest privacy defaults.

---

## Why Separate Apps

Time, energy, money, and relationships have different UX psychology. Separate apps keep each loop honest and light. The shared Clerk identity and Supabase project keep the suite one person, one history.

---

## Progression System

Progression is part of ANTYO. It is staged so the public product stays honest about what ships now.

### Phase 1 — Core now

| Mechanic | Meaning |
| --- | --- |
| **Mastery Level** | 10,000-hour ladder. Earned Levels stay. |
| **5-Pillar Life Radar Chart** | Character sheet for Focus, Finance, Health, Relationship, Story |
| **Consistency / Streak** | Lightweight honest consistency across days |
| **Weekly Story Review** | Auto-generated weekly arc from real data |

### Later phases — Signal-gated / optional

| Mechanic | Meaning |
| --- | --- |
| **Quests** | Daily, Main, and Side quests |
| **Soft Stakes** | Timed Weekly Quests / Challenges; bonus rewards only if completed on time |
| **Statuses** | Humane buffs and debuffs: `low_stamina`, `recovery_mode`, `deep_flow` |
| **Recovery Quests** | Lightweight returns after tough days |
| **HP / MP** | Gated to Phase 3 Health passive signals |

Unreleased radar pillars render as **Locked / Fogged Territory**, never as empty zero axes.

The public front door remains ANTYO, led by Focus as the Identity Mirror.

**Anti-burnout:** progression comes from real, low-friction signals. Later-phase statuses and recovery quests keep tough days safe. Sabbath Mode freezes streaks and later-phase quest pressure so rest is never punished.

---

## Play Store Copy Boundary

Play Store listings stay strictly scoped to shipped features.

Phase 1 store copy describes Focus: honest timer, Plan vs Reality, 10,000-hour identity. It does not promise wearable, IoT, Health, Finance, or Relationship features before those apps ship.

The Long-Term Vision in `README.md` remains the 5-year North Star. Store copy and the North Star stay separate.

---

## AI Companions

Companions read cross-pillar context through the shared read-only layer. They are not rebuilt as a custom chat inside each app.

Public guidance personas:

| Companion | Role |
| --- | --- |
| **Azul** | Strategy and tech |
| **Azel** | Brand and empathy |

The technical layer is the **AI Companion Context API / MCP (read-only)**.

Example: heavy Focus load + unexpected spend (Finance) → the companion can name the Time + Money pattern, and only for domains the user has allowed. Later, low HP/MP can join that context.

---

## Voice

- Direct, human, specific.
- Identity and honesty over hustle dashboards.
- Assistant energy. The user remains the director.
- Progression language stays inside ANTYO and matches what has shipped.
- Recovery language over punishment language.
- No surveillance framing, no cold acronym, no “optimize the human” tone on public surfaces.
