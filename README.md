# What 7 million FDA safety reports say about the 10 most-used OTC medicines

**In plain words first.** This project looks at the ten over-the-counter drug
ingredients Americans use most (from acetaminophen to dextromethorphan) and
asks: when something goes wrong with these drugs, what gets reported to the
FDA? I used the FDA's own public database of side-effect reports (FAERS),
five full years of it, about 7.2 million cases after removing duplicates,
and kept only reports where the drug was the main suspect, not a bystander.

**What I found, in one line per drug:**

- **Acetaminophen (paracetamol):** overdose and liver injury dominate. It is
  safe at label doses, but it hides in hundreds of combination products, and
  that is how people accidentally take too much.
- **Ibuprofen and naproxen:** kidney injury and allergic-type reactions
  (swelling, hives) are the reported signals, the same warnings pharmacists
  repeat daily.
- **Aspirin:** bleeding, especially stomach bleeding. Exactly what the label says.
- **Diphenhydramine:** hallucinations, seizures, and abuse. This old sleep-aid
  and allergy drug has the darkest profile of the ten.
- **Omeprazole:** long-term effects, low magnesium, low calcium, kidney
  disease. A strong argument against staying on it for years without review.
- **Cetirizine vs loratadine:** both cause some drowsiness, but cetirizine's
  signal is much stronger. Useful when a patient says "the non-drowsy one".
- **Famotidine:** the cleanest profile of the ten. Nothing stood out.
- **Dextromethorphan:** overdose and abuse signals, matching its reputation
  as a drug teenagers misuse.

**What this cannot tell you:** these are voluntary reports, not a census of
users. A "signal" means an event is reported with a drug more often than
with other drugs, not that the drug caused it, and never how often it happens
to people who take it. The numbers compare reporting patterns; they are a
radar, not a verdict.

---

# Scientific report

## Background

Over-the-counter medicines carry a public perception of being harmless
because they are sold without a prescription. Yet they are active drugs with
real toxicity profiles, and the community pharmacist is often the only
healthcare professional between the product and the patient. Spontaneous
reporting systems such as the FDA Adverse Event Reporting System (FAERS)
accumulate millions of post-marketing safety reports, but they are rarely
organized around the questions a pharmacist actually answers at the counter.

## Objective

To characterize the adverse-event reporting profiles of the ten most-used
OTC drug ingredients in the United States, using five years of FAERS data,
and to translate the strongest disproportionality signals into points
relevant to community pharmacist counselling.

## Rationale

As an international clinical researcher and community pharmacist, I wanted
this project to have a reason, not just a dataset. OTC medicines are sold
like supermarket products, but the pharmacist is the safety layer. I took the
ten most-used OTC ingredients from a recent national survey (JAMA Network Open, 2026:
https://jamanetwork.com/journals/jamanetworkopen/fullarticle/2845129), and kept them regardless of prescription versus OTC volume,
because each has enough FDA adverse-event reports to be statistically
representative. The aim is to show which reported safety signals matter most
for each drug, so pharmacist counselling is based on evidence.

## Data

- Source: FDA FAERS Quarterly Data Extracts (ASCII format), quarters
  2021q4 through 2026q3 (20 quarters), downloaded from
  https://fis.fda.gov/extensions/FPD-QDE-FAERS/FPD-QDE-FAERS.html
- Tables used: DEMO (case demographics), DRUG (drugs per case, with role
  code and standardized active ingredient), REAC (adverse events as MedDRA
  Preferred Terms), and the quarterly DELETE lists.
- Deduplication followed FDA guidance: cases in DELETE files were removed,
  and for duplicate case IDs only the latest case version was kept.
  Result: 7,160,592 unique cases.
- Only reports where the ingredient was the **primary suspect** (role_cod
  = PS) were analyzed for that ingredient.

## Methods

**Ingredient mapping.** FAERS provides a standardized active-ingredient
field (prod_ai), so brand names resolve automatically. Combination products
(listed with "\" separators) count toward each ingredient they contain.
Salt forms fold into the base ingredient (e.g. naproxen sodium to naproxen).
The isomers esomeprazole, levocetirizine, and desloratadine were kept
separate from their parent ingredients (author's decision).

**Statistics.** For each drug-event pair, a 2x2 contingency table against
all other deduplicated cases gives the reporting odds ratio
ROR = (a/b)/(c/d) with a 95% confidence interval by the log method. Pairs
with fewer than 3 reports were excluded. A signal is a pair whose lower
95% CI bound exceeds 1. Event terms were classified as clinical versus
administrative/product terms (e.g. "drug ineffective", "off label use");
only clinical terms are reported as signals.

**Verification.** The full computation was implemented independently in R
(4.6.2) and Python from the same intermediate tables: 10,913 drug-event
pairs, exact numerical agreement. One classification bug was caught by this
cross-check and fixed. SQL (SQLite) performs the data build; R scripts and
SQL are in this repository.

**Sensitivity analysis.** Because acetaminophen is co-formulated with
opioids, the acetaminophen analysis was repeated excluding all cases with
an opioid as a primary-suspect ingredient (171,541 cases removed).

## Results

Primary-suspect cases per ingredient (5 years): acetaminophen 102,811;
ibuprofen 30,770; cetirizine 11,321; dextromethorphan 11,051; omeprazole
10,313; aspirin 9,208; naproxen 8,330; diphenhydramine 6,170; loratadine
6,079; famotidine 3,505.

Strongest clinical signals (ROR, 95% CI excludes 1):

- **Acetaminophen** (opioid combinations excluded): acute hepatic failure
  69.5 [65.4-73.8]; toxicity 26.4; intentional overdose 21.5; overdose 17.5.
  The unexcluded analysis was dominated by dependence reports (38.8% of
  cases, ROR 572) driven by opioid co-formulations; the sensitivity analysis
  removes this artifact and exposes the hepatotoxicity profile.
- **Ibuprofen:** angioedema 20.6; intentional overdose 11.7; acute kidney
  injury 5.0; urticaria 3.8.
- **Aspirin:** gastrointestinal haemorrhage 15.1; haemorrhage 4.9;
  anaemia 2.6.
- **Naproxen:** hypersensitivity 4.8; acute kidney injury 3.8; upper
  abdominal pain 3.3.
- **Diphenhydramine:** visual hallucination 89.5; completed suicide 28.4;
  drug abuse 15.5; overdose 12.8; somnolence 8.4; seizure 8.2.
- **Omeprazole:** hypomagnesaemia 116.4; hypocalcaemia 54.6; chronic kidney
  disease 24.6; acute kidney injury 9.1; drug interaction 8.3.
- **Cetirizine:** somnolence 11.2; urticaria 5.4; pruritus 5.1.
- **Loratadine:** somnolence 4.8; insomnia 2.2. Markedly weaker sedation
  signal than cetirizine.
- **Famotidine:** no strong clinical signal; common symptoms such as nausea
  and diarrhoea had ROR near 1.
- **Dextromethorphan:** accidental overdose 17.9; feeling abnormal 4.2;
  death 3.9; dizziness 3.4.

Forest plots: figures/forest_1.png, figures/forest_2.png.

A clear reporting artifact was identified and excluded from the plots:
"autism spectrum disorder" reports for acetaminophen (ROR ~161), coinciding
with recent media coverage and litigation, a textbook example of stimulated
reporting rather than a pharmacological signal.

## Limitations

1. **Reporting bias.** FAERS is a spontaneous system; underreporting is
   substantial and uneven across drugs and events.
2. **No denominator.** The number of users of each drug is unknown, so ROR
   compares reporting patterns, not risk. Incidence cannot be calculated.
3. **Stimulated reporting / notoriety bias.** Media coverage and litigation
   inflate specific drug-event reports (the acetaminophen-autism pattern).
4. **Confounding by indication.** The condition being treated can cause the
   reported event.
5. **OTC versus prescription channel mixing.** The same ingredient is sold
   both ways; FAERS does not separate them cleanly.
6. **Combination products.** An ingredient can inherit events caused by its
   co-formulated partners (demonstrated by the opioid sensitivity analysis).
7. **Residual duplicates.** Same-event reports from different sources can
   survive FDA deduplication under different case IDs.
8. **Multiple comparisons.** With 10,913 pairs tested, some signals arise by
   chance; small-count pairs have unstable RORs.
9. **MedDRA granularity.** Related events split across several Preferred
   Terms (e.g. "overdose" versus "intentional overdose"), diluting counts.


## Conclusions

Five years of FDA safety reports recover, from 7.2 million cases, the same
safety profile a pharmacist is trained to counsel on: acetaminophen and the
liver, NSAIDs and the kidney, aspirin and bleeding, diphenhydramine and its
anticholinergic and abuse burden, omeprazole and long-term metabolic and
renal effects. That convergence validates the dataset for the counselling
questions this project set out to answer, and the exceptions (famotidine's
clean profile, the cetirizine-loratadine sedation contrast) give pharmacists
evidence-organized answers to everyday questions. Signals are hypotheses for
counselling vigilance, not measures of risk.
