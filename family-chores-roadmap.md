# Family Chores Quest – Roadmap

**Version:** 0.1  
**Owner:** elad levy  
**Last updated:** 2026-08-21

This roadmap breaks the app into phases that map cleanly to GitHub Projects epics and issues. It assumes a Flutter + Supabase stack and one mono-repo.

---

## 0. Repo, architecture, and design foundations

**Goal:** Establish the mono-repo, base architecture, design system, and Supabase schema.

### 0.1 Repo & project setup

- Create GitHub repo `family-chores` with structure:
  - `/apps/mobile` – Flutter application.
  - `/backend/supabase` – schema, migrations, policies, functions.
  - `/docs` – `family-chores-prd.md`, `roadmap.md`, architecture diagrams.
- Configure GitHub Project (Kanban):
  - Columns: `Backlog`, `Ready`, `In Progress`, `In Review`, `Done`.
  - Labels: `parent-ui`, `kid-ui`, `backend`, `auth`, `gamification`, `infra`, `design`, `polish`.
- CI:
  - Flutter format + tests on PR.
  - Supabase migration linting.

### 0.2 Architecture & schema

- Define core entities and relationships:
  - Households, users, kids, chore_templates, chore_assignments, chore_instances, chore_completions, rewards, reward_redemptions, kid_balances.
- Implement initial Supabase schema + RLS:
  - RLS by `household_id` and role.
  - Seed data script for local dev.

### 0.3 Design system

- Pick fonts, color palette, component primitives (buttons, cards, chips).
- Define reusable Flutter theme:
  - Colors, typography, spacing, radius, shadows.
- Build 2 basic shells:
  - Parent shell (app bar, tab nav or drawer).
  - Kid shell (bottom nav or tabbed view with game-like home).

---

## 1. Phase 1 – Core tracker (MVP)

**Goal:** Fully usable chore tracker without advanced gamification.

### 1.1 Auth & household setup

- Supabase auth integration in Flutter (email+password or magic links) for parents.
- First-time flow:
  - Create household.
  - Add kids (name, avatar, age).
- Kid access model (v1):
  - Single device with "Switch kid" screen and per-kid PIN.

### 1.2 Parent core flows

- Chore templates CRUD:
  - Define title, description, difficulty, frequency, optional XP/coin hints.
- Chore assignment:
  - Assign templates to kids with schedules (daily/weekly/custom days).
- Today/Week view for parents:
  - See per-kid list of today’s chores and statuses.

### 1.3 Kid core flows

- Kid "Today" screen:
  - Cards for today’s chores with status.
- Chore completion:
  - Tap card → detail → mark as done.
- Simple feedback:
  - Checked state, small animation, per-day completed counter.

**Exit criteria (Phase 1):**

- You can run the app on an iPhone/Android phone.  
- You can create a household, add kids, assign recurring chores, and kids can mark them as done.  
- Data is persisted correctly in Supabase with RLS.

---

## 2. Phase 2 – Gamification & rewards

**Goal:** Add XP, coins, levels, and rewards shop.

### 2.1 Gamification engine

- Implement XP & coin calculation per chore based on difficulty.
- Create `kid_balances` with XP, level, coins.
- Edge Function to handle chore approval and update balances atomically.
- Display XP bar, level, and coins in kid UI.

### 2.2 Parent approval queue

- Replace instant completion with approval workflow:
  - Kid completion sets instance to `submitted`.
  - Parent dashboard shows review queue.
  - Approve/reject/adjust XP/coins.

### 2.3 Rewards shop

- Parent:
  - Create rewards with name, description, coin cost, optional limits.
- Kid:
  - Shop UI, show rewards and costs, request redemption.
- Parent:
  - Reward approval queue, mark as fulfilled.

**Exit criteria (Phase 2):**

- Kids earn XP and coins only on parent approval.  
- Levels advance with a visible XP curve.  
- Kids can redeem coins for rewards, and parents can approve/deny.

---

## 3. Phase 3 – Badges, streaks, and analytics

**Goal:** Deepen engagement and give parents insight.

### 3.1 Streaks & badges

- Define badge conditions:
  - Example: 7-day streak, 30 chores completed, early-morning chores.
- Implement streak tracking per kid.
- Show badges and streak indicators in kid profile.

### 3.2 Parent analytics

- Dashboard metrics:
  - chores completed per week per kid; missed/expired chores.
- Simple charts (bar/line) in parent UI.
- Weekly summary screen (and future push/email summary).

**Exit criteria (Phase 3):**

- Kids see and understand streaks and badges.  
- Parents get a basic analytics dashboard.

---

## 4. Phase 4 – UX polish, photo proof, offline

**Goal:** Make it feel AAA quality and robust.

### 4.1 Kid UX polish

- Refine theme, typography, and spacing for kid flows.
- Add micro-animations:
  - Chore completion, level-up, reward redemption.
- Avatar customization per kid (prebuilt avatars for v1).

### 4.2 Photo proof & safety

- Per-chore toggle: require photo proof.
- Integrate camera/gallery, upload to Supabase Storage.
- Parent review shows photo previews.

### 4.3 Offline support

- Local caching of:
  - Today’s and week’s chore instances per kid.  
  - Kid balances and avatar.
- Queue completion and redemption actions while offline.  
- Background sync with conflict handling.

**Exit criteria (Phase 4):**

- The app feels smooth and "game-like" for kids.  
- Parents can require and review photo proof.  
- Core kid flows work even when briefly offline.

---

## 5. Phase 5 – Internal pilot & iteration

**Goal:** Run the app with your own family and iterate quickly.

### 5.1 Pilot setup

- Install app on your kid’s devices.  
- Configure real chores and rewards.  
- Run for 2–4 weeks.

### 5.2 Feedback & metrics

- Observe:
  - What confuses kids?  
  - Which chores get ignored?  
  - Which rewards are most motivating?
- Track simple metrics:
  - Weekly completion %, redemption rates, app opens.

### 5.3 Iteration

- Simplify flows where kids get stuck.  
- Tune XP/coin values and reward costs.  
- Adjust visuals and interactions based on real usage.

**Exit criteria (Phase 5):**

- The app works reliably in real daily use with your family.  
- You have a list of prioritized improvements for a v1 public or expanded private release.

---

## 6. Phase 6 – Optional public release

**Goal:** Package the app for App Store / Play Store (if desired).

### 6.1 Hardening

- Full QA pass on a range of devices.  
- Accessibility pass (font sizes, color contrast, screen reader labels).  
- Performance profiling and optimization.

### 6.2 Store readiness

- App name, icon, screenshots, and short video.  
- Privacy policy and data collection statement.  
- Age rating & family/children compliance (COPPA considerations if distributing).

### 6.3 Release & monitoring

- TestFlight / internal testing track.  
- Gradual rollout to a small group of beta families.  
- Basic monitoring (crashes, logs, error tracking).

---

## 7. GitHub Projects – example columns, labels, and issues

### 7.1 Columns

- Backlog  
- Ready  
- In Progress  
- In Review  
- Done

### 7.2 Labels

- `area:parent-ui`  
- `area:kid-ui`  
- `area:backend`  
- `area:auth`  
- `area:gamification`  
- `area:infra`  
- `area:design`  
- `area:polish`  
- `priority:high` / `priority:medium` / `priority:low`  
- `type:feature` / `type:bug` / `type:chore` / `type:spike`

### 7.3 Sample issues

You can copy/paste these into GitHub Issues and adjust.

1. **Set up Flutter app skeleton**  
   - Labels: `area:kid-ui`, `area:parent-ui`, `area:infra`, `type:feature`, `priority:high`  
   - Description: Initialize Flutter project in `/apps/mobile`, configure base theming, and add routing skeleton for parent vs. kid shells.

2. **Add Supabase schema and RLS policies**  
   - Labels: `area:backend`, `area:auth`, `type:feature`, `priority:high`  
   - Description: Implement initial tables, constraints, and RLS as per PRD; add migration script.

3. **Implement parent household setup flow**  
   - Labels: `area:parent-ui`, `area:auth`, `type:feature`, `priority:high`

4. **Implement kid Today screen and completion flow**  
   - Labels: `area:kid-ui`, `type:feature`, `priority:high`

5. **Gamification engine for XP, coins, and levels**  
   - Labels: `area:backend`, `area:gamification`, `type:feature`

6. **Rewards shop (kid) and reward management (parent)**  
   - Labels: `area:kid-ui`, `area:parent-ui`, `area:gamification`, `type:feature`

7. **Add streaks, badges, and kid profile screen**  
   - Labels: `area:kid-ui`, `area:gamification`, `type:feature`

8. **UX polish: animations and avatar customization**  
   - Labels: `area:kid-ui`, `area:design`, `area:polish`

9. **Offline caching and sync for kid chores**  
   - Labels: `area:kid-ui`, `area:backend`, `type:feature`, `priority:medium`

10. **Internal pilot: bug bash and feedback iteration**  
    - Labels: `area:parent-ui`, `area:kid-ui`, `type:chore`, `priority:medium`
