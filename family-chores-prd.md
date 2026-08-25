# Family Chores Quest – PRD

**Version:** 0.1
**Owner:** elad levy  
**Last updated:** 2026-08-21

---

## 1. Product overview

Family Chores Quest is a cross-platform mobile app (Flutter) that helps families turn household chores into a cooperative game for kids, with a clean admin dashboard for parents and a fun quest-style experience for children.

- Platforms: iOS and Android (one Flutter codebase).  
- Backend: Supabase (Postgres + Auth + Storage + Edge Functions) with RLS to isolate each household.
- Target users: parents with kids ~6–14 years old, starting with your own family as the initial pilot.

### Problem

Parents struggle to get kids to consistently complete household chores without nagging, while kids see chores as purely negative work. Existing chore apps are often either too barebones (simple checklists) or bloated with subscriptions and ads.

### Solution

A family chore system where:

- Parents define chores, assign them to kids, and configure meaningful rewards (screen time, choosing the movie, special treats).
- Kids get a “quest board” of daily and weekly tasks, earn XP, coins, levels, and badges, and redeem rewards in a shop.
- The system runs reliably on phones kids already use, with offline-friendly behavior and simple, visually clear interfaces.

---

## 2. Goals and non-goals

### Goals (v1–v2)

1. Make it easy for parents to assign recurring chores and approve completions in under 5 minutes per day.
2. Make it fun and motivating for kids to see chores, mark them done, and track progress.
3. Provide a simple, transparent reward economy (coins + rewards shop) that parents can tune to their own household.
4. Ensure strong security and isolation between households using Supabase RLS.
5. Keep the app offline-friendly for kids (today’s chores visible and completable even with spotty network).

### Non-goals (initially)

- Public social network between families.  
- Complex allowance/banking integrations or real money transfers.  
- Deep multi-tenancy for schools or organizations (household is the unit for now).  
- Web desktop client (parent will mostly use mobile; a web dashboard is a later phase).

---

## 3. Personas

### Parent persona (Admin)

- Age 30–50, works full-time, limited time/energy for complex tools.  
- Wants less nagging and more consistent help from kids.  
- Needs visibility into who did what, when, and which rewards were earned.  
- Tech comfortable on mobile; appreciates simple dashboards, clear status, and bulk actions.

### Kid persona (Quest player)

- Age 6–14, uses iPhone or Android phone or tablet.  
- Motivated by short-term rewards (coins → shop items) and visible progression (levels, badges, streaks).  
- Needs a simple, game-like interface: big cards, minimal text, clear actions, instant feedback, fun animations.

---

## 4. Key user stories

### Parent stories

1. As a parent, I can create a household and add each child so I can manage all chores in one place.
2. As a parent, I can define chore templates (name, description, difficulty, XP/coins, frequency) so I can reuse common chores.
3. As a parent, I can assign chores to specific kids on recurring schedules (daily, weekly, specific days) so I don’t have to recreate chores constantly.
4. As a parent, I can see a daily/weekly dashboard showing which chores were completed and which are overdue per kid.
5. As a parent, I can review completed chores, approve/reject them, and adjust rewards so I keep kids honest and can give feedback.
6. As a parent, I can configure rewards with coin costs (e.g., extra screen time, picking the family movie) and limits so the system fits our own family rules.
7. As a parent, I receive a weekly summary of how each kid did and which rewards were redeemed.

### Kid stories

1. As a kid, I can see all my chores for today in a visually clear list or grid so I know what I need to do.
2. As a kid, I can tap a chore to see details and mark it as done (optionally with a photo) so I can show my parents I completed it.
3. As a kid, I can see my XP, level, coins, and streak so I feel progress and stay motivated.
4. As a kid, I can browse a rewards shop and redeem coins for rewards, triggering a request to my parents.
5. As a kid, I get immediate feedback (animation, sound, updated progress bars) when I complete a chore or level up.

---

## 5. Functional requirements

### 5.1 Household & users

- F1: Parent can sign up, create a household, and invite or create kids.
- F2: Each household is isolated; users cannot see or modify other households’ data.
- F3: Kids can log in (or access via a kid-specific PIN on a shared device) and are automatically scoped to their own chores and rewards.

### 5.2 Chores & scheduling

- F4: Parent can create, edit, delete chore templates with fields: title, description, difficulty (Easy/Medium/Hard), base XP, base coins, frequency (daily/weekly/custom), and optional due time.
- F5: Parent can assign chore templates to specific kids with recurrence rules:  
  - Daily (every day).  
  - Weekly (select weekdays).  
  - Custom start and end dates.
- F6: System automatically generates chore instances per assignment for each date in the schedule via a background process.
- F7: Parent can view a calendar- or list-based view of upcoming and past chores by kid and status.

### 5.3 Completion & approval

- F8: Kid can mark a chore instance as done from the Today view.
- F9: Optionally, certain chores require photo proof; kid must submit at least one photo when completing.
- F10: Completed chores go into a parent review queue with metadata: kid, chore name, time submitted, optional photo.
- F11: Parent can approve, reject, or adjust XP/coins for each completion.
- F12: On approval, XP and coins are credited to the kid’s balance; on rejection, status updated and an optional comment can be shown to the kid.

### 5.4 Rewards & redemptions

- F13: Parent can create rewards with fields: name, description, coin cost, optional weekly/monthly redemption limit, optional cooldown (days).
- F14: Kid can browse available rewards and request redemption if they have enough coins.
- F15: Reward requests go into a parent reward approval queue; parent can approve/deny and mark as fulfilled.
- F16: On approval, coins are debited and reward status updated for tracking.

### 5.5 Gamification layer

- F17: The system calculates XP and coins for each approved completion based on chore difficulty and optional multipliers.
- F18: Kids have levels; XP to next level follows a simple progression curve (e.g., linear or modestly increasing per level).
- F19: The app tracks daily and weekly streaks (e.g., minimum chores or XP per day/week) and shows streak status.
- F20: The system awards badges (e.g., “Early Bird”, “Helper of the Week”, “7-Day Streak”) when conditions are met.
- F21: Parent can view a per-kid summary of levels, streaks, and badges.

### 5.6 Analytics & summaries

- F22: Parent dashboard shows:  
  - Total chores completed this week per kid.  
  - Pending approvals.  
  - Missed chores (expired without completion).
- F23: Parent can see simple charts over time (e.g., chores per week, XP earned per week) to spot patterns.
- F24: Weekly summary notification/email (future) summarizing household performance.

### 5.7 Offline behavior

- F25: Kid app caches today’s and this week’s chore instances and current balances locally.
- F26: If offline, kids can still mark chores as done; completions are queued and synced when online.
- F27: UI clearly indicates queued vs. synced completions to avoid double submissions.

---

## 6. Non-functional requirements

### 6.1 Performance & reliability

- N1: App must load the Today view in under 2 seconds on a mid-range Android device under normal network conditions.
- N2: Core flows (view chores, mark done) must work even on 3G-level connectivity or temporarily offline.
- N3: Background generation of chore instances must complete within 1 minute of the scheduled job running.

### 6.2 Security & privacy

- N4: RLS in Supabase must ensure users can only access data for their household and role (parent vs. kid restrictions).
- N5: Photo proof images are stored securely with signed URLs and private buckets.
- N6: No analytics or advertising SDKs in initial personal version.

### 6.3 UX & accessibility

- N7: All interactive elements must be large enough and clearly labeled for younger users; target touch size 44x44dp minimum.
- N8: Typography must be readable (body text ~16sp, high contrast between text and background, color-blind friendly palette).
- N9: Consider color-blind, ADHD-friendly design for kids: low visual clutter, clear focus on “next task”, simple rewards.[1]

---

## 7. Release phases

### Phase 1 – Core tracker (MVP)

- Auth for parents and kids.  
- Household creation, kids setup.  
- Chore templates, assignments, and today’s list.  
- Kids can mark chores done and get instant approval (no queue yet).  
- Simple per-kid daily progress view.

### Phase 2 – Gamification + rewards

- XP + level system and coin economy.  
- Parent approval queue + adjustments.  
- Rewards shop, redemptions, and parent approval.  
- Simple badges and streaks.

### Phase 3 – Dashboards + polish

- Parent dashboard with charts and weekly summary view.  
- Polished kid UI with animations, avatar system, optional focus mode.  
- Offline caching and sync.  
- Photo proof for selected chores.

---

## 8. Open questions

1. Kid login model: per-kid Supabase auth vs. single device+PIN switched profiles?  
2. Notifications: push vs. in-app only for reminders and summaries?  
3. How much configuration for XP/coin multipliers should parents have vs. a fixed built-in economy?  
4. Long-term: expose this to other families (SaaS) or keep as internal family tool?

---

## 9. Success metrics (for your household pilot)

- Kids complete ≥70% of assigned chores per week.  
- Kids voluntarily open the app (not only when asked) at least several times per week.  
- Parents feel nagging pressure decreased after 4 weeks.  
- The system remains understandable and fun for kids without feeling like “school work”.


[1] See research and commercial apps that emphasize kid-centered gamification and ADHD-friendly features in chore/fintech and health behavior apps.
