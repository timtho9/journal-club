# Weekly literature scan: rules

Rules for the automated weekly scan that fills the journal club board. Agreed with Tim on 2026-11-29.
Topics, keywords, labs and journals come from [topics.md](topics.md). Read it fresh before every run: search `[priority]` lines first, skip `[paused]` lines, and sort anything under "Inbox" into the right section.

## 1. Sources

- **PubMed**: the main source, searched with the keywords from topics.md. It covers the journals in section 5, including early-online articles.
- **bioRxiv** (Neuroscience section): preprints.
- **Author searches**: one per lab in sections 3 and 4 of topics.md, so their papers are found even when the keywords miss them.
- Journal tables of contents are not searched separately, because PubMed already indexes those journals.

## 2. Preprints

Include them, with the `preprint` label. When the published version appears later, add a comment with the journal and DOI to the existing issue, remove `preprint`, and do not open a new issue.

## 3. Time window

- Regular runs: papers that appeared in the last 7 days, plus a 3-day overlap for PubMed's indexing delay. Duplicates from the overlap are filtered out (see 7).
- First run: the last week only, to check that everything works.
- A 3-month backfill is planned as a separate run later, once Tim asks for it.

## 4. Relevance score (1-10)

Score from the title and abstract against topics.md:

| Score | Meaning |
|---|---|
| 9-10 | Directly on a `[priority]` topic, typically with macaque or primate electrophysiology |
| 7-8 | A core topic, or a priority topic studied with a different method or species (human MEG/EEG, rodents, models) |
| 5-6 | A methods or related topic from topics.md, or a tracked lab's paper that is somewhat off-topic |
| 1-4 | Only touches the keywords |

Bonuses (the score can't go above 10):
- +1 if an author is from a related lab in section 4 of topics.md.
- +1 for a top journal (Nature/Science family, Neuron, Nat Neurosci) or a review in Trends or Nat Rev Neurosci.
- +1 if the paper cites a tracked lab paper (see 9).

Macaque and primate work ranks above other species for the same topic.
Each issue includes a one-line reason for its score.
Apply the matching `score: …` label and one or more `topic: …` labels, plus `methods` when the paper is mainly a methods paper.

## 5. Cutoff

Create an issue only for papers scoring **5 or higher**. Papers below 5 go into the "also seen" list of the weekly summary issue (see 10).

## 6. Weekly cap

At most **15 paper issues per run**, highest scores first. Two exceptions don't count toward the cap and always get an issue:
- papers scoring 9-10,
- own-lab papers (see 8).

Papers over the cap go into the weekly summary issue.

## 7. Deduplication

Before creating an issue, search all existing issues, open and closed, for:
- the same DOI, PubMed ID (PMID) or bioRxiv ID,
- a near-identical title.

If a match exists, don't create a new issue. A paper that was closed as not relevant never comes back.
Put the DOI and PMID/bioRxiv ID in every issue so that later runs can match them.

## 8. Own lab

Papers by AG Kreiter or close collaborators (section 3 of topics.md: Kreiter, Wegener, Drebitz, Ernst, Pawelzik, Rotermund) always get an issue with the `own lab` label, whatever the topic, and they don't count toward the cap.
They are scored normally.

## 9. Papers citing our work

Each run, check which new papers cite the tracked lab papers in section 3 of topics.md. Currently that is Drebitz, Rausch & Kreiter (2025), Nat Commun 16:7380.
These papers get the `cites our work` label and +1 on their score. They only get an issue if they reach the cutoff of 5.

Related labs (section 4) get the +1 bonus only, with no special handling beyond that.

## 10. Reviews

Reviews and perspectives get the `review` label and are scored like any other paper.

## 11. Issue contents

Each paper issue has the `paper` label, which puts it in the board's "To evaluate" column. It contains:
- title. The issue title is `YYYY-MM-DD Title`, with no other prefix, so the board sorts by date. The date is the online publication date (epub; for preprints the posting date of the current version), else the print date, else the date the paper appeared in PubMed. Example: `2026-11-23 V1 interlaminar coherence decreases with interocular conflict`,
- authors,
- journal (or "bioRxiv"),
- date,
- DOI and PMID/bioRxiv link,
- abstract,
- keywords,
- relevance score with its one-line reason.

## 12. Weekly summary issue

Create one summary issue per run, titled `Scan YYYY-MM-DD`, with no `paper` label. It contains:
- how many papers were found, how many got issues, and how many were cut,
- the "also seen" list (below the cutoff or over the cap), each with its score and link,
- any search or source that failed, so a broken source doesn't go unnoticed.

## 13. Schedule

Every **Tuesday at 6:00 Europe/Berlin**.
