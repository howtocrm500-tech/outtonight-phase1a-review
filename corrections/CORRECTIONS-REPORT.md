# OutTonight — Phase 1A Corrections Report
## Response to the Management Review (ChatGPT, Product Director) — 2026-12-26

**Scope respected:** corrections and preparation only. No application implementation has begun. No Ticketmaster request has been submitted. No paid services, no applications, no contracts. Phase 1B still requires the founder's explicit approval.

---

## 1. Correction checklist

### A. Database and security

| # | Required correction | Status | What was done / evidence |
|---|---|---|---|
| A1 | Implement actual RLS enablement for every exposed table | ✅ **Completed** | `schema/schema.sql` Revision 2: `alter table … enable row level security` for all 18 tables (Rev.1 had them only as comments) |
| A2 | Write explicit access policies | ✅ **Completed** | Named policies per table: public read of published events only, staff read/write via `is_editor_or_admin()`, own-row policies for profiles/preferences/saves, admin-only operations data, **default-deny for all room tables** (access only via security-definer functions) |
| A3 | Add database integrity constraints for group-room relationships | ✅ **Completed** | Composite FKs on `(id, session_id)`: a room's winner must be an option of the same room; votes require both the option and the participant to belong to the same room; invitations and option-creators likewise. One-organizer-per-room partial unique index |
| A4 | Ensure users cannot manipulate organizer privileges | ✅ **Completed** | (i) `profiles_protect_role` trigger blocks role changes by non-admins on any path; (ii) profile insert policy forces `role='user'`; (iii) room tables have no client-writable policies at all — `is_organizer` can only be set inside security-definer room functions; (iv) the one-organizer index is a database backstop |
| A5 | Fix availability_status default handling | ✅ **Completed** | Column is now `not null default 'unknown'` with the value CHECK retained (Rev.1 described a default in a comment but defined none) |
| A6 | Fix nullable uniqueness constraints in category_mappings | ✅ **Completed** | Table-level UNIQUE replaced with a NULL-safe expression unique index over `coalesce(segment/genre/subgenre,'')`; reviewer/timestamp pairing CHECK added |
| A7 | Validate price ranges and provenance | ✅ **Completed** | CHECKs: prices ≥ 0, `price_max ≥ price_min`, currency required when any price present, `is_free` ⇒ price null/0, `ends_at ≥ starts_at`, https-only `source_url`/`booking_url`, **no `image_url` without `image_provenance`**, coordinate range + pairing checks, similarity bounds, ingestion count sanity |
| A8 | Add appropriate timestamp triggers | ✅ **Completed** | `set_updated_at()` trigger function applied to venues, events, profiles, user_preferences, votes |
| A9 | Do not deploy the current SQL unchanged | ✅ **Completed** | Rev.1 replaced in full by Revision 2, labelled "NOT deployed — do not deploy Revision 1." Rev.2 syntax-validated with a PostgreSQL parser: **84 statements parsed with no errors** (validation only — it has not been run against a database) *(status update: Revision 2.1 later raised this to 88 statements — see §4)* |

### B. Ticketmaster compliance

| # | Required item | Status | Evidence |
|---|---|---|---|
| B1 | Prepare a written commercial-usage clarification request | ✅ **Completed — DRAFT, NOT SUBMITTED** | `compliance/ticketmaster-compliance.md`, Part 2: full draft letter with 7 questions (Q1–Q7). Submission requires founder approval *(status update: an eighth question, Q8 on privacy disclosures, was added later — see §5)* |
| B2 | Identify caching and removal requirements | ✅ **Completed** | Same document, Part 1: caching limited to "reasonable periods" (no fixed duration in the terms — asked as Q3); Event Content must be removable **within 24 hours** of a request; takedown runbook adopted in Part 3 |
| B3 | Document sports team and league image restrictions | ✅ **Completed** | Part 1: the official FAQ states developers have **no default right** to official team/league creative (NFL/NBA/MLB/NHL); affects our 10 Canadiens events; default-to-venue/generic-imagery rule adopted; confirmation asked as Q5 |
| B4 | Do not assume API access means commercial or affiliate rights | ✅ **Completed** | Part 1 documents the Terms' revenue restriction verbatim; Part 3 rules keep monetization and production publication subject to written permission |
| B5 | Do not submit the request without founder approval | ✅ **Honoured** | Nothing has been sent to Ticketmaster |

### C. Wireframe corrections (`wireframes/wireframes.html`)

| # | Required correction | Status | Evidence |
|---|---|---|---|
| C1 | Correct December 26, 2026 to Saturday | ✅ **Completed** | Independently verified (2026-12-26 is a Saturday). "Friday, Dec 26" → "Saturday, Dec 26"; FR "Vendredi" → "Samedi" |
| C2 | Hide budget filters for results without verified prices | ✅ **Completed** | Search screen: budget pills removed for unpriced results, replaced with an explanatory note (EN+FR): the filter appears only when results have verified prices |
| C3 | Remove commission disclosures from unapproved direct booking links | ✅ **Completed** | Screens 4 & 7: commission language deleted in both languages; replaced with a plain external-link note stating OutTonight has **no** affiliate relationship with Ticketmaster at this time |
| C4 | Translate the five missing navigation labels | ✅ **Completed** | All bottom-nav labels on all nine screens now carry translation keys (31 labelled spans); the FR toggle re-labels every one (Découvrir / Recherche / Favoris / Groupes / Compte) |
| C5 | Explain overlapping provider-category counts | ✅ **Completed** | New note on the Category screen (EN+FR): categories overlap (Comedy is a genre inside Arts & Theatre; one event can appear in several views); distinct total is 114 |
| C6 | Ensure manual category corrections are represented through reviewed mappings | ✅ **Completed** | Discover screen: The Nutcracker now carries a "Category corrected via reviewed mapping — provider said Miscellaneous" tag; Admin screen: a "Mapping to review: Miscellaneous → Theatre" queue row added |

### D. Documentation corrections

| # | Required correction | Status | Evidence |
|---|---|---|---|
| D1 | Remove the unsupported Milestone-5 bundle inspection claim | ✅ **Completed** | `security/quality-and-security.md` §2: the past-tense claim is replaced with an explicit design-rule status + a correction note recording that no such inspection ever happened |
| D2 | Distinguish proposed, implemented and tested security controls | ✅ **Completed** | New §0 status table in the same document: every control is marked **Proposed**; Implemented = none; Tested = none — with the rule that a status may only change with evidence in the same commit |
| D3 | Correct outdated Phase 1A report file paths | ✅ **Completed** | `report/PHASE-1A-REPORT.md`: companion-file list and all in-text references now use the review-repository paths (`research/…`, `schema/schema.sql`, `wireframes/wireframes.html`, `security/…`, `tests/…`, `data/…`) |
| D4 | Clarify why sanitized examples contained null price fields | ✅ **Completed** | The original records have **no `priceRanges` key at all**; the earlier sample JSON had rendered the absent field as explicit `null`. Samples regenerated: the key is now **omitted exactly as returned**, with a field note. Clarification also added to the Phase 1A report §B and `data/ticketmaster-test-results.md` |
| D5 | Label all infrastructure prices in USD; distinguish recurring / optional / FX / taxes | ✅ **Completed** | `report/costs.md` and report §H rewritten: all figures labelled USD, pre-tax; recurring vs annual vs optional vs deferred itemized; FX note (USD billing, budget ≈ ×1.36–1.40 CAD) and taxes-extra (GST/QST/HST) stated |

---

## 2. Deliverables in this correction round

1. This checklist (above).
2. **Revised SQL schema** — `schema/schema.sql` Revision 2 (replaces Rev.1 in the repository).
3. **Revised security documentation** — `security/quality-and-security.md` (new §0 control-status table; claim removed).
4. **Updated wireframes** — `wireframes/wireframes.html` (C1–C6).
5. **Revised Phase 1B roadmap** — `roadmap/PHASE-1B-ROADMAP.md`.
6. **Ticketmaster commercial-use questions** — `compliance/ticketmaster-compliance.md` (terms findings + the questions — 7 at this round, 8 after the §5 patch + full draft letter, unsubmitted).
7. **Revised, phase-specific test plan** — `tests/PHASE-1B-TEST-PLAN.md` (J1, J3, core localization and security tests required for Phase 1B; the rest deferred to their milestones, per the review §4).

## 3. What has NOT happened (confirmations)

- No database has been deployed; Revision 2 is a validated text file only.
- No message has been sent to Ticketmaster or any provider.
- No affiliate application, account, contract, or paid service.
- No Phase 1B implementation. The next step is the founder's decision on (a) submitting the Ticketmaster clarification request and (b) approving Phase 1B.


---

## 4. Final Phase 1A patch — schema Revision 2.1 (2026-12-26)

Applied under the founder's authorization of the Final Phase 1A Patch task. Phase 1B remains **not approved** and has not started.

| # | Item | Status | Evidence |
|---|---|---|---|
| F1 | Reviewer foreign keys: `category_mappings.reviewed_by`, `event_verifications.verified_by`, `event_duplicates.resolved_by` → `profiles(id)` | ✅ Completed | Added via ALTER TABLE after `profiles` is created (the three tables are declared before it). **ON DELETE RESTRICT** chosen deliberately: a profile cannot be deleted while audit/review records reference it — history is never silently destroyed; account closure must anonymize/reassign explicitly |
| F2 | Participant identity exactly-one (XOR) | ✅ Completed | CHECK changed from "at least one" to `num_nonnulls(user_id, guest_token) = 1` — registered XOR guest, never both, never neither. Room-scoped guest uniqueness retained |
| F3 | Duplicate pairs in either order | ✅ Completed | Normalized unique index on `(least(event_id, duplicate_of), greatest(event_id, duplicate_of))`; self-pair ban retained; distinct performances at different start times unaffected (they are different event rows) |
| F4 | Free-event price integrity | ✅ Completed | `is_free = true` now forbids a positive value in **either** `price_min` or `price_max` (null and 0 allowed); all other price rules unchanged |
| F5 | Atomic room creation requirement | ✅ Recorded (not implemented — by design) | Binding requirement written into the schema comments at `group_sessions`, the security document §3, and the Phase 1B test plan (new test **S9**). The `create_room` function itself is Phase 1B code. The one-organizer index continues to enforce at-most-one |
| F6 | Ticketmaster submission route | ✅ Completed | `compliance/ticketmaster-compliance.md`: route replaced with Ticketmaster's official **Partner with Us** page (https://developer.ticketmaster.com/partners/, verified live 2026-12-26), identified as the recommended route for a commercial partnership/data-use enquiry under the Distribution Partner Program. **The letter remains a draft — nothing has been submitted** |
| F7 | Test plan additions | ✅ Completed | New tests S9 (atomicity), S10 (audit-history delete protection), S11 (participant XOR), S12 (duplicate-pair order) |
| F8 | Validation | ✅ Completed | Revision 2.1 re-validated with a PostgreSQL parser: **88 statements, no errors** (Rev.2 was 84; +3 reviewer FKs, +1 pair index). Validation only — still not deployed anywhere |

**Unchanged confirmations:** no application created, no database deployed, no Supabase/Vercel project, no ingestion run, no paid service, nothing sent to Ticketmaster.


---

## 5. Privacy disclosure patch (2026-12-26)

Narrowly scoped documentation patch authorized by the founder. No schema changes; Phase 1B still not approved; the Ticketmaster letter remains an unsubmitted draft.

| # | Item | Status | Evidence |
|---|---|---|---|
| P1 | Q8 (privacy disclosures and visitor information) added to the Ticketmaster clarification letter, after Q7 | ✅ Completed | `compliance/ticketmaster-compliance.md` — Q1–Q8 all present and numbered; letter still marked **DRAFT — NOT SUBMITTED**. Q8 asks what privacy-policy, cookie, tracking and visitor-disclosure requirements apply, and whether an accessible bilingual EN/FR privacy notice linked from the global footer would satisfy them. The letter does not claim OutTonight has a finalized privacy policy or established legal compliance |
| P2 | Privacy requirement recorded in project documentation | ✅ Completed | Recorded in `security/quality-and-security.md` (new §6b + control-status row, marked **Proposed**), this report, and `roadmap/PHASE-1B-ROADMAP.md` (pre-launch gate): a bilingual privacy notice is a **pre-public-launch requirement**; it must accurately describe collection, purposes, retention, disclosures, third-party services and cookies/tracking; required consent mechanisms must be implemented **before** the relevant tracking/processing begins; Ticketmaster's Q8 response must be reviewed before production use of its data; legal review remains a founder decision, and no document claims legal compliance on the basis of a draft |
| P3 | Consistency check | ✅ Completed | Q1–Q8 numbering verified; NOT SUBMITTED marking verified; the privacy requirement verified present in all three documents; analytics/advertising/affiliate statements re-checked for contradictions (analytics is described as a Phase 1B choice not yet made, affiliate relationships as not yet existing, and no tracker is described as live) |
