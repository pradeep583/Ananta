# S1 spec: evidence research (agent "Evidence"), no app code
Write `docs/research/evidence.md` and `docs/research/volume.md`. Open each URL and confirm the claim on the page before using it. Mark [unverified] if a page will not load or does not say it. Invent nothing; paraphrase in your own words (short quotes under 15 words only, at most one per source). Record URL, access date (2026-12-16), and one of CONFIRMED / PARTLY / NOT FOUND / UNVERIFIED per claim. Give each source an id used by the planner: ev-acsm2026, ev-schoenfeld2017, ev-schoenfeld2019, ev-acsm2009, ev-garber2011, ev-issn2017, ev-timing2017.

Claims to confirm:
1. ACSM 2026 position stand (https://acsm.org/resistance-training-guidelines-update-2026/): about 10 weekly sets per muscle for hypertrophy; all major muscle groups at least 2 times a week; training to failure, machines versus free weights and complex periodization not consistently decisive; strength needs heavier loads (about 80% 1RM), 2 to 3 sets per exercise.
2. Schoenfeld 2017 volume meta-regression (https://pubmed.ncbi.nlm.nih.gov/27433992/): graded dose-response.
3. Schoenfeld 2019 frequency meta-analysis (https://pubmed.ncbi.nlm.nih.gov/30558493/): frequency has no meaningful effect when volume is equated.
4. ACSM 2009 progression models (https://pubmed.ncbi.nlm.nih.gov/19204579/): 6 to 12 RM zone; 1 to 2 min rest for hypertrophy; 2 to 3 min for heavy loads.
5. 48 h between sessions for the same muscle group (ACSM 2011 quantity and quality guidance): find the primary source (Garber et al. 2011, Med Sci Sports Exerc) and confirm; report if the page only gives it secondarily.
6. ISSN protein position stand (https://pubmed.ncbi.nlm.nih.gov/28642676/) and nutrient timing (https://pmc.ncbi.nlm.nih.gov/articles/PMC5596471/): 20 to 40 g or about 0.25 g/kg per serving; pre or post both work; the effect lasts at least 24 h.
Add anything better you find (URL + date), especially: a source for beginner weekly set ranges (about 10), intermediate 12 to 15, advanced up to 20 (volume.md), rest-interval and sets-per-exercise guidance, and soft recovery guidance.

Then, for the Fuel meal choices already in the app (grep lib/ for the meal list; likely lib/content or domain/fuel), list each meal item and, where ICMR-NIN IFCT 2017 or USDA FoodData Central lists a protein value for a typical portion, cite it per item with URL and access date; items with no verified value are marked UNVERIFIED and the UI must not show a number for them. Do not add food claims you did not open.

Also write, at the end of evidence.md, a section "Plain-words lines for the app": one plain sentence (at most 14 words) per confirmed source for the 'Why this?' sheet, e.g. "About 10 hard sets a week per muscle is a good start." plus the source name and year; only for CONFIRMED or PARTLY claims (say what part). And "General guidance for healthy adults, not medical advice."
Use WebFetch/WebSearch as available (if WebFetch is not available, use the web-fetch agent type or WebSearch). Final reply 200 words max: counts of CONFIRMED / PARTLY / NOT FOUND / UNVERIFIED and any claim in the owner's brief that the sources do NOT support.
