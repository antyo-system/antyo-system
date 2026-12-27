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

Public Focus lines that remain in use:

- *Where your focus goes, your identity grows.*
- *Stop planning. Start becoming.*

Play Store short description:

> Honest focus timer & Plan vs Reality calendar. Build your 10,000-hour identity.

### 2. ANTYO Story — Narrative Meta-Layer

**Character, Audience, Director.**

Story turns real signals into a weekly arc. The user is the character, the audience, and the director.

Weekly reflections are auto-generated from Focus (and later Health and other enabled domains). Manual daily journal forms are not the core loop.

### 3. ANTYO Health — Next Pillar

**Your Energy Bar.**

Passive sleep and stamina via Health Connect / wearables.

This unlocks the first cross-pillar AI moment: low sleep + heavy schedule → the companion knows when to push and when to tell the user to rest.

### 4. ANTYO Finance — Future Pillar

**Your Resource Ledger.**

Money as capacity and constraint, written to the same shared brain after Focus + Health + AI retention is proven.

### 5. ANTYO Relationship — Future Pillar

**Cultivated, Not Rushed.**

Bonds grow through intentional progression. Relationship context stays behind the strictest privacy defaults.

---

## Why Separate Apps

Time, energy, money, and relationships have different UX psychology. Separate apps keep each loop honest and light. The shared Clerk identity and Supabase project keep the suite one person, one history.

---

## RPG Lore

The 5-pillar Solo Leveling progression remains **progressive unlocks and lore**. It is not the public front door. The front door is ANTYO, led by Focus as the Identity Mirror.

---

## AI Companions

Companions read cross-pillar context through the shared read-only layer. They are not rebuilt as a custom chat inside each app.

| Companion | Role |
| --- | --- |
| **Azul** | Strategy and tech |
| **Azel** | Brand and empathy |
| **Kaori** | Personal companion |

Example: low sleep (Health) + broken sleep timeblock (Focus) + a recent rupture (Relationship) → the companion responds with accurate, empathetic context, and only for domains the user has allowed.

---

## Voice

- Direct, human, specific.
- Identity and honesty over hustle dashboards.
- Assistant energy. The user remains the director.
- No surveillance framing, no cold acronym, no “optimize the human” tone on public surfaces.
