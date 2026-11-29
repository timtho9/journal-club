# Weekly digest deck: format

A short slide deck that sums up the main results and new directions from each weekly scan. It is made after the scan (see `SCAN_RULES.md`) and shared as a Claude Slides artifact (it exports to PowerPoint or PDF).

The first one is the digest for scan #21 (2026-11-29). Its source files are in `digests/2026-11-29/` and serve as the template for later weeks.

## Which papers go in

- Papers from that week's scan with a **relevance score of 8 or higher** (score from the paper issue).
- Papers at 7 are listed on the last slide as "just below the cutoff".
- Change the cutoff here if the group wants a different one.

## Slide order

1. **Cover** (dark): "Journal Club Digest", week range, scan issue number, how many papers were screened and how many made the digest.
2. **This week at a glance**: one row per paper with score, short title, authors · venue, and topic tags.
3. **Per paper, one or two slides:**
   - Text slide: eyebrow "Paper N · Score X", a one-line claim as the title, authors · venue · sample size, the question in a teal banner, four key findings in two columns, and a dark "Why it matters for us" strip.
   - Figure slide (optional, alternate background): a schematic or a chart of numbers the paper reports.
   - Footer: DOI and issue number, page number.
4. **Across the papers** (dark): three theme cards and one closing sentence.
5. **New vistas**: numbered ideas for the lab, clearly marked as suggestions, not results.
6. **Read further**: issue number, DOI link and licence or access for each paper, plus the score-7 papers.

Speaker notes carry details, caveats and numbers that don't fit on the slide.

## Figures

- Only draw numbers that the paper states. Bar lengths are drawn to scale, and the source is named in the footer.
- Schematics that explain an idea (for example a model) are labelled "Illustration, not data".
- Figures from open preprints can be reused with credit if the licence allows it (check the bioRxiv licence: CC BY, CC BY-NC, CC0 are fine with credit; CC BY-ND only unmodified; "all rights reserved" not at all). Each figure needs to be saved to a computer first, so the deck so far uses redrawn schematics.

## Look

- Fonts: EB Garamond for headings, Public Sans for text.
- Colours: ink `#1B2433`, paper `#F6F4EF`, alternate paper `#ECE8DE`, teal `#0F6E6C` (accent, "explore", "dioptic"), orange `#B4561F` (second condition, "attended", "exploit").
- Type sizes: 96 / 56 / 36 / 30 / 24 px on a 1920×1080 slide.
- The shared styles are in `digests/2026-11-29/project/deck.css`; reuse it so each week looks the same.

## Making next week's deck

1. Read the new scan summary issue and the paper issues with score 8+.
2. Read the full text where it's open (bioRxiv, PMC). PubMed and bioRxiv are blocked from the cloud, so use the built-in browser on Tim's computer.
3. Copy `digests/2026-11-29/` to a new dated folder, keep `deck.css`, and replace the slides.
4. Publish it as a new Slides artifact and link it in the scan summary issue.
