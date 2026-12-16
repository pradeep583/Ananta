# Evidence log (S1)
Access date for every entry: 2026-12-16. Status: CONFIRMED / PARTLY / NOT FOUND / UNVERIFIED.
Method note: pubmed.ncbi.nlm.nih.gov pages returned a "cookies required" wall to the fetch tool, and acsm.org returned HTTP 403. For PubMed records I read the same records through NCBI E-utilities (https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=pubmed&id=...&rettype=abstract), which is the PubMed database itself. The fetch tool summarises pages, so wording below is paraphrase of its report, not copied text.

## ev-acsm2026 - ACSM 2026 resistance training position stand
URL: https://acsm.org/resistance-training-guidelines-update-2026/ (direct fetch: 403).
Seen only through a web-search excerpt of that page, not opened in full. Paper: "Resistance Training Prescription for Muscle Function, Hypertrophy, and Physical Performance in Healthy Adults: An Overview of Reviews", Med Sci Sports Exerc (title as relayed by the search tool).
- About 10 sets per muscle group per week for hypertrophy: PARTLY (ACSM's page words it as approximate, "~10"; conditions attached are unverified; full paper not read).
- Failure training, machines vs free weights, complex periodization not consistently decisive: PARTLY (same excerpt, page not opened).
- Strength: heavier loads (~80% 1RM), 2-3 sets per exercise: PARTLY (same excerpt).
- All major muscle groups at least 2 times a week: NOT FOUND in the 2026 excerpt. Do not attribute it to ev-acsm2026. A 2-3 days/week resistance recommendation is CONFIRMED for ev-garber2011 (abstract).
Action: re-verify on the live page or the MSSE paper by hand before release.

## ev-schoenfeld2017 - Schoenfeld, Ogborn, Krieger, J Sports Sci 2017 (PMID 27433992)
URL: https://pubmed.ncbi.nlm.nih.gov/27433992/ (read via E-utilities).
Dose-response between weekly sets and muscle growth: CONFIRMED. Meta-regression of 15 studies; more weekly sets per muscle gave more growth; the higher-volume group gained roughly 3.9% more. Caveat: the three-band comparison only showed a trend, and data above ~10 weekly sets were too thin to say if more helps (search excerpt of the full text).

## ev-schoenfeld2019 - Schoenfeld, Grgic, Krieger, J Sports Sci 2019 (PMID 30558493)
URL: https://pubmed.ncbi.nlm.nih.gov/30558493/ (read via E-utilities).
Frequency has no meaningful effect when volume is equated: CONFIRMED (25 studies). Frequency helped only where volume was not equated. So frequency can follow preference.

## ev-acsm2009 - ACSM, Progression models in resistance training for healthy adults, MSSE 2009 (PMID 19204579)
URL: https://pubmed.ncbi.nlm.nih.gov/19204579/ (read via E-utilities).
- 6-12 RM zone: PARTLY. Abstract says hypertrophy uses loads of 1-12 RM with emphasis on 6-12 RM; novices start at 8-12 RM, 2-3 sessions/week.
- 1-2 min rest for hypertrophy; 2-3 min for heavy loads: NOT FOUND in the abstract (abstract has no rest figures). Full text not opened: UNVERIFIED. Do not show rest figures from this source.

## ev-garber2011 - Garber et al., ACSM Quantity and Quality of Exercise, MSSE 2011 (PMID 21694556)
URL: https://pubmed.ncbi.nlm.nih.gov/21694556/ (abstract via E-utilities); DOI 10.1249/MSS.0b013e318213fefb.
- Resistance exercise for each major muscle group on 2-3 days/week: CONFIRMED (abstract).
- 48 h between sessions for the same muscle group: UNVERIFIED. The abstract does not say it; the only support was secondary summaries (a Kravitz review PDF I could not read, and a search snippet). The owner's brief claim is not supported by anything I could open. Copy may say "a day or two between sessions for the same muscle" only as general practice, with no source claim.

## ev-issn2017 - Jager et al., ISSN position stand: protein and exercise, JISSN 2017 (PMID 28642676)
URL: https://pubmed.ncbi.nlm.nih.gov/28642676/ (read via E-utilities).
- About 0.25 g/kg or 20-40 g of high-quality protein per dose, every 3-4 h: CONFIRMED.
- 1.4-2.0 g/kg/day enough for most exercisers: CONFIRMED (abstract).
- Pre or post both work: PARTLY here (abstract says timing matters less than daily total); confirmed in ev-timing2017.
- Effect lasts at least 24 h: see ev-timing2017.

## ev-timing2017 - Kerksick et al., ISSN nutrient timing position stand, JISSN 2017
URL: https://pmc.ncbi.nlm.nih.gov/articles/PMC5596471/ (opened; only first ~100k of ~244k characters read).
- Pre or post exercise protein: CONFIRMED (no preference; studies show similar results either way).
- 20-40 g per dose, 0.25-0.40 g/kg/dose, every 3-4 h: CONFIRMED. Note 0.25 g/kg is the low end of the range.
- Muscles stay sensitive to protein for at least 24 h after training: CONFIRMED (wording is sensitivity to protein, not "an anabolic effect lasts 24 h"). Timing matters little once daily protein is met.

## Better sources sought
- Beginner ~10 / intermediate 12-15 / advanced up to 20 weekly sets: NOT FOUND. Searched; no page I could open states those tiers. Schoenfeld et al. 2019 (https://pmc.ncbi.nlm.nih.gov/articles/PMC6303131) tested 6-9, 18-27 and 30-45 weekly sets in trained men and gives no tiers. The tiers must be shown as app defaults, not as sourced.
- Rest intervals: PMC6303131 used 90 s between sets (a study protocol, not a guideline). No guideline source confirmed.
- Soft recovery guidance: PMC6303131 notes extra volume might delay recovery and high-volume lifters neared overreaching (PARTLY; discussion remark only).
- Weekly sets above 10 helping more: unresolved (see ev-schoenfeld2017).

## Fuel meal items (lib/domain/ideas.dart, 27 items)
The meals are mixed dishes with no defined portion size, so no single protein value per dish can be cited. USDA FoodData Central values below are per 100 g of a plain ingredient, read via https://api.nal.usda.gov/fdc/v1/foods/search (DEMO_KEY), 2026-12-16. IFCT 2017 was not opened: UNVERIFIED everywhere. Rule: the UI shows no number for any meal. These ingredient figures are research context only.
- Egg, hard-boiled, FDC 173424: 12.6 g/100 g. Egg, fried 173423: 13.6; omelet 172185: 10.6.
- Chickpeas, cooked (chole, roasted chana base, sprout chaat unrelated), FDC 173799: 8.86 g/100 g.
- Lentils, cooked (dal proxy only), FDC 175254: 9.02 g/100 g.
- Yogurt, plain whole milk (curd proxy), FDC 171284: 3.47 g/100 g.
- Chicken breast roasted, FDC 171477: 31.0 g/100 g.
- Tofu raw firm, FDC 172475: 17.3 g/100 g.

Per item: every one of the 27 dishes (idli sambar chutney; moong chilla; poha; curd banana chana; besan cheela; ragi porridge; egg omelette toast; boiled eggs fruit; rajma rice; sambar rice; chole roti; soya pulao raita; egg curry rice; chicken curry roti; fish curry rice; roasted chana apple; sprout chaat; buttermilk peanuts; paneer cubes; egg bhurji toast; chicken tikka; dal roti bhindi; curd rice; paneer bhurji roti; khichdi curd; tofu stir fry; grilled fish veg rice) is UNVERIFIED as a dish. Only the single ingredients listed above have a checked value, and only per 100 g. Paneer, soya, ragi, besan, moong, rajma, fish, buttermilk, peanuts: not looked up, UNVERIFIED.
Also note the app's 1-2 "protein portion" counts per dish are the designer's estimates; no source was checked for them.

## Plain-words lines for the app ('Why this?' sheet)
General guidance for healthy adults, not medical advice.
- "About 10 hard sets a week per muscle is a good start." ACSM position stand, 2026. PARTLY: approximate figure, seen via search excerpt of ACSM's page.
- "More weekly sets tend to build more muscle, up to a point." Schoenfeld, Ogborn, Krieger, 2017. CONFIRMED.
- "Train a muscle as often as suits you, if weekly sets match." Schoenfeld, Grgic, Krieger, 2019. CONFIRMED.
- "Lighter to medium loads, around 6 to 12 reps, build size." ACSM, 2009. PARTLY (6-12 RM emphasis only, not rest times).
- "Work each big muscle on two or three days a week." Garber et al., ACSM, 2011. CONFIRMED (the 48 h part is not).
- "A palm of protein per meal, spread through the day, works well." ISSN protein position stand, 2017. PARTLY: source says 20-40 g per dose; the palm is the app's own hand measure.
- "Protein before or after training both work fine." ISSN nutrient timing, 2017. CONFIRMED.
- "Your muscles use protein well for a day after training." ISSN nutrient timing, 2017. CONFIRMED (sensitivity for at least 24 h).
