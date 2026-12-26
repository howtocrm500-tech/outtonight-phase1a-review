# Ticketmaster Compliance — Terms Findings & Commercial-Use Clarification Request
## Phase 1A Correction B — Prepared 2026-12-26 · **NOT SUBMITTED — requires founder approval**

---

## Part 1 — What the published terms actually say (verified 2026-12-26)

Sources: Ticketmaster API Terms of Use (developer.ticketmaster.com, last updated 2023-06-27), Ticketmaster Developer FAQ (official GitHub mirror), Ticketmaster Branding Guide (official).

| Topic | What the terms say | Consequence for OutTonight |
|---|---|---|
| **Commercial use / revenue** | The API Terms prohibit licensees to *"sell, lease, or sublicense the Ticketmaster API or access thereto or derive revenues from the use or provision of the Ticketmaster API, whether for direct commercial or monetary gain or otherwise"*, except as the terms otherwise provide. | **A public API key does NOT grant commercial rights.** OutTonight's business model (ads, sponsored placements, affiliate revenue around event listings) sits exactly in this grey zone. Written clarification (Part 2) is required before any monetized production use. Development/testing on free infrastructure is the only use we treat as clearly permitted, and even that is subject to the terms |
| **Caching / storage** | *"Cache or store any Event Content other than for reasonable periods in order to provide the service you are providing"* is prohibited — i.e., caching is allowed only for **reasonable periods** needed to provide the service. No fixed number of hours/days is stated. | Our design (sync every 6h, expire events after they end, retain expired records for rooms/saved history) must be confirmed as a "reasonable period." **Open question Q3 in Part 2.** Raw-payload retention (`events.raw_payload`) is the most exposed part of our design and is explicitly asked about |
| **Removal on request** | Event Content must be removed **within 24 hours** of a request by Ticketmaster or the content owner (per the Terms' content-removal clause, as summarized from the current Terms of Use). | We need an operational takedown path that can purge an event (including cached copies and images) within 24h. Our `status='removed'` + purge job design supports this; a named contact/process must exist before launch |
| **No replacement experience** | The API may not be used for *"any application that replicates or attempts to replace the unique essential user experience of Ticketmaster.com or the Ticketmaster apps."* | OutTonight's differentiator (group decision-making) is our defence: we are a planning layer that hands off to Ticketmaster for purchase, not a ticketing replacement. This framing is stated in the clarification request |
| **Rate limits / automation** | Ticketmaster may rate-limit or block applications making large numbers of calls *"not primarily in response to direct user actions"*; the licence can be terminated at any time; terms can change without notice. Default public quota: 2 req/sec, 5,000/day (FAQ). | Our scheduled ingestion is exactly "not user-driven" traffic — disclosed openly in the clarification request (Q4). Volume is tiny (~12 requests/sync), but permission, not volume, is the issue |
| **Branding / attribution** | The Branding Guide requires a **Ticketmaster logo on every page that interacts with the API or displays Ticketmaster API data**, at the provided size, not distorted/cropped/modified, and never as the most prominent logo on the page. Trademarks may not imply endorsement, may not be used in our own product name, meta tags or ad keywords, and use can be revoked at any time. | Event detail/category pages displaying Ticketmaster-sourced data must carry the Ticketmaster logo per the guide. This is a design requirement for Phase 1B, now recorded in the roadmap |
| **Sports team & league creative** | Developer FAQ, verbatim: *"You do not have the right to leverage official team and league creative from the various sports leagues (NFL, NBA, MLB, NHL) by default, but we may in some cases route specific requests to the league through your account manager."* | **Directly affects us:** 10 of our 114 test events are Montreal Canadiens (NHL) games. Event images returned by the API for sports events may include team/league creative we have **no default right** to display commercially. Until clarified: for sports events, prefer venue/generic imagery, do not use team logos/creative in marketing, and ask (Q5) |
| **Images generally** | The FAQ describes content solutions providing high-res images for Ticketmaster.com events; the Terms license Event Content for the service, subject to all restrictions above. Artist imagery is not separately cleared for advertising use. | Rule adopted: API images may be displayed **on the event's own listing page** (subject to clarification), never in ads, social posts, or sponsored placements. Any other use needs its own rights |
| **Affiliate program** | Separate program via Impact; rates set at onboarding; Ticketmaster asks applicants to contact them **before** signing up on Impact; no commission on primary tickets in the first 24h after public on-sale; cookies 30 days (Ticketmaster) / 60 days (TicketsNow) per the official FAQ. | API access ≠ affiliate rights (restated from Phase 1A). No affiliate application has been or will be submitted without founder approval |

**Bottom line:** monetization and production publication using Ticketmaster data remain **subject to written permission/clarification**. Nothing in Phase 1B should be publicly launched with Ticketmaster data until Part 2 is answered or the founder accepts the risk in writing.

---

## Part 2 — DRAFT clarification request to Ticketmaster (DO NOT SEND without founder approval)

**Submission route (updated 2026-12-26):** Ticketmaster's official **Partner with Us** page — https://developer.ticketmaster.com/partners/ — is the recommended route for a commercial partnership / data-use enquiry of this kind. That page presents the **Distribution Partner Program** ("Monetize your platform by enabling your audience to discover and purchase tickets…") and the Nexus Partner Program; the Distribution Partner Program is the applicable track for OutTonight. (Verified live 2026-12-26.)
**To:** Ticketmaster — via the Partner with Us route above. (An earlier draft named a support email from the developer FAQ as the route; that has been replaced — the Partner with Us programme route supersedes it for commercial enquiries.)
**From:** [Founder name, OutTonight — to be completed by the founder]
**Subject:** Commercial-use clarification — Discovery API, Montreal event discovery + group planning service

> Hello,
>
> We are building **OutTonight**, a Montreal (Canada) web service that helps groups of friends discover local events and decide together what to attend. OutTonight does not sell tickets and does not seek to replicate the Ticketmaster purchase experience: every booking hands off to Ticketmaster (or the relevant seller) through an outbound link.
>
> We are developing against the Discovery API under the public developer terms and want to confirm, **before any public or monetized launch**, that our intended use is permitted — or which program we should join instead.
>
> **Our intended use**
> 1. Server-side ingestion of Discovery API event data for the Montreal area on a schedule (approximately every 6 hours; ~12 requests per sync, far below the 5,000/day quota), stored in our own database. Our pages read only our database, never the API directly.
> 2. Public display of event title, date/time, venue, category, and a link to the event's Ticketmaster page, with Ticketmaster branding per your Branding Guide.
> 3. A group-planning layer on top: users save events into private group rooms and vote. No ticketing, no checkout, no price display (the Discovery feed for our market returns no price data, and we display none).
> 4. Revenue, if any, would come from (a) affiliate commissions **only if** we are accepted into the affiliate program via Impact, (b) clearly-labelled sponsored placements sold by us, and (c) possible future premium features for users. We would earn nothing from the API data itself.
>
> **Questions**
> - **Q1.** Is the use described above permitted under the public API Terms of Use, or does it require a distribution/partner agreement? If a partner agreement is required, what is the application route?
> - **Q2.** Does displaying event listings on a site that also carries advertising or sponsored placements conflict with the Terms' restriction on deriving revenue from use of the API, where no revenue is charged for the listings themselves?
> - **Q3.** What retention period do you consider "reasonable" for cached Event Content? Specifically: may we retain an event record after the event date has passed for users' saved lists and group history, and may we retain the raw API payload internally for debugging/audit?
> - **Q4.** Is scheduled server-side ingestion (not driven by individual user actions) acceptable at our volume, or must calls be user-initiated?
> - **Q5.** For sports events, your FAQ states developers have no default right to official team/league creative (e.g., NHL). Does that restriction cover the event images returned by the Discovery API itself when displayed on the event's listing page? If so, we will substitute venue/generic imagery for sports events — please confirm that approach.
> - **Q6.** We will operate a takedown process able to remove Event Content within 24 hours of a request. Is there a designated contact or process we should register for such requests?
> - **Q7.** Are there any additional requirements for a bilingual (English/French) Canadian service that we should be aware of?
> - **Q8. Privacy disclosures and visitor information.** Our planned service may collect account information, user-selected preferences, guest display names, group participation and voting information, and basic operational analytics. We may also use third-party services for hosting, authentication, analytics, and future affiliate or sponsored-placement relationships. What privacy-policy, cookie, tracking, and visitor-disclosure requirements apply to this use of the Discovery API and Distribution Partner Program? Would an accessible bilingual English/French privacy notice, linked from the global footer and explaining the categories of information collected, purposes of use, storage, disclosure to service providers and partners, and applicable tracking technologies, satisfy your requirements? Please identify any additional disclosures, consent mechanisms, or contractual requirements we should implement.
>
> We are happy to provide screenshots, our data-handling description, or a staging link. We will not launch publicly with Ticketmaster data until we have your reply or guidance.
>
> Thank you,
> [Founder name] — OutTonight, Montreal

**Status: DRAFT. Not submitted. Submission requires the founder's explicit approval (per the Management Review §2B and §5).**

---

## Part 3 — Compliance rules adopted for Phase 1B (regardless of the reply)

1. No production/public deployment displaying Ticketmaster data before written clarification or the founder's written risk acceptance.
2. Ticketmaster logo on every page displaying Ticketmaster-sourced data (Branding Guide).
3. No team/league creative in any marketing, ad, or sponsored context; sports listing images are an open question (Q5) — default to venue/generic imagery if unanswered at build time.
4. Takedown runbook: any removal request → event `status='removed'`, image and cached payload purged, within 24 hours.
5. API key belongs to the founder's developer account, lives only in server-side environment configuration, and is never published, shared in chat, or committed to any repository.
6. Affiliate links only after Impact approval; until then, plain outbound links with no commission language anywhere (see Wireframe Correction C3).
7. **Privacy:** a bilingual (EN/FR) privacy notice is a **pre-public-launch requirement** (see §2 of the corrections record): it must accurately describe what is collected, purposes, retention, disclosures, third-party services, and cookies/tracking, and any required consent mechanisms must be live before the relevant tracking or processing begins. Ticketmaster's answer to Q8 must be reviewed before production use of its data. The existence of a draft notice does **not** establish legal compliance; legal review remains a founder decision.
