# AG Kreiter Journal Club

Paper pipeline for the journal club of the Cognitive Neurophysiology group (AG Kreiter), Brain Research Institute, Uni Bremen. It replaces the old WeKan board where members scanned journals by hand.

> **Temporary home.** This repository and its board live under Tim's personal account (`timtho9`) for now. Once the lab has its own GitHub organization they move there, see [Moving to the lab organization](#moving-to-the-lab-organization).

## How it works

1. **Weekly scan.** Once a week an automated Claude task reads [`topics.md`](topics.md) (topics, labs, journals and sources we follow), searches new papers and preprints, and opens **one issue per relevant paper**. Each issue has title, authors, journal, link, abstract, keywords, a **relevance score from 1 to 10** and a short note on why it matters for us. Papers that already have an issue are skipped. Issue titles start with the publication date (`YYYY-MM-DD Title`), so sorting a column by title sorts it by date (column menu > *Sort by* > *Title*, descending for newest first). The full scan rules are in [`SCAN_RULES.md`](SCAN_RULES.md).
2. **Board.** New issues land automatically in the **To evaluate** column of the Journal Club Project board.
3. **Evaluate.** Anyone in the group skims the column and drags each paper on:

   | Column | Meaning |
   |---|---|
   | **To evaluate** | New from the scan, nobody has looked yet |
   | **To present** | Picked for a session. Fill in *Presenter* and *Session date* on the card |
   | **Presented** | Discussed in journal club. Close the issue, add notes as a comment if you like |
   | **Rejected** | Not relevant enough. Optionally comment why, it helps tune `topics.md` |

4. **Suggest a paper yourself.** New issue, choose the **Paper** template. It goes to *To evaluate* like the scanned ones.

### Labels

- `paper`: every paper issue. The board's auto-add workflow uses this label.
- `score: 9-10`, `score: 7-8`, `score: 5-6`, `score: 1-4`: relevance bands, so you can filter or sort the board (e.g. `label:"score: 9-10"`).
- `topic: ...`: the core lab topics from `topics.md` (gamma synchronization, selective attention, causal manipulation, cell assemblies, decision making, working memory, rhythmic attention, population coding, theta, microsaccades, refractive errors).
- `methods`, `own lab`, `cites our work`, `review`, `preprint`: extra tags.

The full list with colours is in [`scripts/labels.tsv`](scripts/labels.tsv).

### Changing what gets searched

Edit [`topics.md`](topics.md): add a topic, lab or source as a bullet in the right section, or drop it under *Inbox*. Prefix with `[priority]` to search it first or `[paused]` to skip it. When you add a new core topic, also add a `topic:` label (add a line to `labels.tsv` and run `scripts/setup-labels.sh`).

> Right now the scan reads the copy of `topics.md` in Tim's Claude project. The copy in this repo is kept in sync and becomes the source of truth after a handover.

## Repository contents

| Path | What it is |
|---|---|
| `topics.md` | Topics, labs, journals and news sources the scan follows |
| `.github/ISSUE_TEMPLATE/paper.yml` | Issue form for papers |
| `scripts/labels.tsv` | Label names, colours and descriptions |
| `scripts/setup-labels.sh` | Creates or updates all labels in a repo |
| `scripts/setup-board.sh` | Creates the Project board with the four columns and links it to the repo |

## Setting up the board from scratch

You need the [GitHub CLI](https://cli.github.com) (and `jq`) logged in with the `project` scope:

```bash
gh auth login
gh auth refresh -s project
```

Then, from a clone of this repo:

```bash
scripts/setup-labels.sh OWNER/journal-club
scripts/setup-board.sh OWNER journal-club
```

`setup-board.sh` creates the project, replaces the Status options with *To evaluate / To present / Presented / Rejected*, adds *Presenter* (text) and *Session date* (date) fields and links the repo. GitHub only allows three things in the web UI, and the script prints them at the end:

1. **Board view.** Open the project, view menu > *Layout* > *Board*, rename the view to "Board".
2. **Workflows** (project menu `...` > *Workflows*):
   - *Auto-add to project*: on, repository `journal-club`, filter `is:issue label:paper`
   - *Item added to project*: set Status to **To evaluate**
   - *Item closed*: set Status to **Presented** (optional)
3. **Access.** Project settings > *Manage access*: add lab members.

The auto-add workflow matters: the weekly scan only creates issues, the workflow puts them on the board.

## Moving to the lab organization

GitHub can transfer the repository, but **not** a Project owned by a personal account (it can only be copied without its cards). So the move is:

1. Create the lab organization and add members.
2. Transfer this repository: *Settings* > *General* > *Danger zone* > *Transfer* > the new org. Issues, labels and history come along. The old URL redirects.
3. Recreate the board in the org: `scripts/setup-board.sh LAB-ORG journal-club`, then the three web UI steps above.
4. Bring the existing cards over. The auto-add workflow only catches new or updated issues, so add the old ones once:
   ```bash
   gh issue list --repo LAB-ORG/journal-club --label paper --state all --limit 1000 --json url --jq '.[].url' \
     | while read -r u; do gh project item-add NUMBER --owner LAB-ORG --url "$u"; done
   ```
   Then set the Status of presented or rejected papers (closed issues can be bulk-edited in the table view).
5. Point the weekly scan at the new repo (see the handover guide, step 3) and install the Claude GitHub App on the org.
6. Delete the old project under `timtho9` once everything looks right.

## Handover: running the weekly scan from another Claude account

The scan is a scheduled Claude task. To move it to someone else (a new maintainer or a lab account):

1. **Accounts.** The new person needs a Claude plan that includes Claude Code on the web and scheduled tasks, and a GitHub account with write access to this repo.
2. **Connect GitHub.** In Claude, connect GitHub (claude.ai/connect-github) and install the Claude GitHub App on this repository, or on the lab org (github.com/apps/claude).
3. **Create the project and task.** In Claude, create a project for the journal club, attach this repository, and add a weekly scheduled task (for example Monday 7:00 Europe/Berlin) with a prompt like:

   > Read `topics.md` in the journal-club repo. Search the journals, preprint servers, labs and news sources it lists for papers from the last 7 days that match its topics (priority items first, skip `[paused]`). For each relevant paper, check that no issue with the same DOI or title exists, then open an issue in `OWNER/journal-club` following `SCAN_RULES.md` and `.github/ISSUE_TEMPLATE/paper.yml`: title = `YYYY-MM-DD Title` (online publication date), body with authors, journal and year, DOI link, abstract, keywords, a 1-10 relevance score for AG Kreiter with a one-line reason. Add the labels `paper`, the matching `score:` band, the matching `topic:` labels, and `preprint`, `review`, `own lab` or `cites our work` where they apply. Skip anything scoring below 4. Finish with a short summary of what was added.

4. **Check the board workflow.** Make sure *Auto-add to project* is on (see above), otherwise new issues won't appear on the board.
5. **Turn off the old task** in the previous owner's Claude account so papers aren't added twice.
6. **Update this README** if anything changed (owner, schedule, repo location).

## Status

- [x] Repository, labels, issue template, README
- [x] Project board created (by hand in the web UI, 2026-11-29)
- [ ] Weekly scan scheduled
- [ ] Moved to lab organization
