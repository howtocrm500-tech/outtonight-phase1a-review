# Ticketmaster Discovery API — Test Results (Phase 1A, Task 1)

**Retrieved:** 2026-12-26 · **API:** Ticketmaster Discovery (official), via a managed connector using the same Discovery endpoints
**Geography:** Montreal, QC, Canada · **Window:** 2026-12-26 → 2027-01-25 (30 days) · **Throttle:** sequential, ≥2s between calls, 12 calls total (documented public quota: 2 req/sec, 5,000/day)

## Query results

| Query | Results |
|---|---|
| All events, Montreal, 30 days | **114 performances** |
| Music | 44 |
| Sports | 10 (all Canadiens hockey) |
| Arts & Theatre | 24 |
| Comedy (genre) | 17 |
| Family | **0** (90-day window: 1) |
| Keyword "festival" | **0** in this window |

## Field completeness (n = 114)

| Field | Coverage |
|---|---|
| Valid title | 100% (114/114) |
| Date | 100% |
| Specific start time (not TBA) | 98.2% (112/114) |
| Venue name / street address / city | 100% |
| Venue geo coordinates | 100% |
| Image (≥1, ≥640px, 16:9 available) | 100% |
| Direct ticket URL | 100% |
| Description / info text | 87.7% (100/114) |
| **Price information (`priceRanges`)** | **0% (0/114)** — also 0/3 in follow-up event-detail calls |


> **Clarification (2026-12-26, Management Review §2D):** "0% price information" means the `priceRanges` **key is absent entirely** from the original records — not present with a null value. The published samples now omit the key exactly as returned.

## Coverage findings

- **70 distinct show titles, 15 venues** behind the 114 performances. Bell Centre guided tours alone = **28 of 114** results; Centre Bell = 40 of 114.
- **Status:** 112 onsale, 2 rescheduled, 0 cancelled. Earliest event = day of the test (2026-12-26). 65 weekend / 49 weekday.
- **Taxonomy:** primary segment Music 44, **Miscellaneous 36**, Arts & Theatre 21, Sports 10, Undefined 3. *The Nutcracker* (Place des Arts) is classified Miscellaneous. Provider taxonomy cannot be mapped 1:1 without human review.
- **Duplicates:** 0 exact-ID duplicates; 0 true duplicates once start-time is included in the match key. Three name+date+venue pairs that *look* duplicated are separate 16:00 and 20:00 performances.
- **Venue identity split:** Wilfrid-Pelletier appears under two distinct provider venue records ("Salle Wilfrid-Pelletier/Place Des Arts" and "Wilfrid-Pelletier").
- **Language:** all 114 records carry locale `en-us`, including French-language shows. The feed supplies no French content.
- **URLs:** responses returned ticket URLs wrapped in a third-party affiliate redirect (`ticketmaster.evyy.net`) belonging to the test connector's configuration — **not** to OutTonight. Published samples in this repository have that wrapper removed (see `sample-api-responses.json`). OutTonight holds no Ticketmaster affiliate relationship.

## Reproducibility

The full raw responses are retained in the private project workspace. They are **not** published in this public repository: they contain a third-party affiliate publisher identifier in every URL, and bulk redistribution of provider API payloads is not clearly permitted by the provider's terms. The aggregate analysis that produced every number above is included verbatim in `analysis-output.txt` and `analysis-output-2.txt`, and representative sanitized records are in `sample-api-responses.json`.

## Terms notes (summary, not legal advice)

Discovery content may be cached for display under the provider's developer terms; the affiliate program is a separate agreement via Impact and is **not** granted by API access; no commission is paid on primary tickets in the first 24 hours after public on-sale.
