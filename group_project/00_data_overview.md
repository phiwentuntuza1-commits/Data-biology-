# Group A — Yogurt & Antibiotics Study: Data Overview

This study looks at how eating yogurt affects the vaginal microbiome and immune
markers, before and after taking antibiotics.

---

## File 1: `00_sample_ids_yogurt.csv`

**What a row represents:** one biological sample collected from one participant
at one time point.

| Column | Meaning |
|---|---|
| `pid` | Participant ID (e.g. `pid_25`). Links to the same `pid` in the participant metadata file. |
| `time_point` | When the sample was taken: `baseline` (before antibiotics) or `after_antibiotic` (after taking antibiotics) |
| `arm` | Which group the participant is in: `yogurt` (ate yogurt) or `unchanged_diet` (no yogurt, control group) |
| `sample_id` | Unique ID for this specific sample. Starts with `UNCH` (unchanged diet) or `YOG` (yogurt group). Links to the qPCR and Luminex result files. |

**Key fact:** each participant appears twice (baseline + after antibiotic), so
this is a **paired** study design — each person is their own control.

---

## File 2: `01_participant_metadata_yogurt.csv`

**What a row represents:** one study participant's background info (51
participants total, 26 in yogurt group, 25 in unchanged diet).

| Column | Meaning |
|---|---|
| `pid` | Participant ID (same as in file 1) |
| `arm` | Study group: `yogurt` or `unchanged_diet` |
| `days_since_last_sex` | Self-reported days since last sexual activity |
| `birth_control` | Type of birth control used: `no hormonal birth control` or `Depoprovera` (an injectable hormonal contraceptive) |
| `age` | Participant's age in years (range: 24–37) |
| `education` | Highest education level: `less than grade 9`, `grade 10-12, not matriculated`, `grade 10-12, matriculated`, or `post-secondary` |
| `sex` | All participants are female |

---

## File 3: `02_qpcr_results_yogurt.csv`

**What a row represents:** the amount of different bacteria found in one
sample, measured by qPCR (a technique that counts DNA).

| Column | Meaning |
|---|---|
| `sample_id` | Unique sample ID (links to file 1) |
| `qpcr_bacteria` | Total bacteria count (all bacteria combined). A measure of the overall bacterial load in the sample. |
| `qpcr_crispatus` | Amount of *Lactobacillus crispatus* — a "good" bacterium that keeps the vaginal environment healthy |
| `qpcr_iners` | Amount of *Lactobacillus iners* — another common vaginal bacterium, less protective than *crispatus* |

---

## File 4: `03_luminex_results_yogurt.csv`

**What a row represents:** the concentration of one immune-signaling protein
(cytokine) measured in one sample. So each sample has **10 rows** (one per
cytokine).

| Column | Meaning |
|---|---|
| `sample_id` | Unique sample ID (links to file 1) |
| `cytokine` | Which immune protein was measured. The cytokines measured are: **IL-1a**, **IL-1b**, **IL-6**, **IL-8**, **IL-10**, **TNFa**, **IFN-Y**, **IP-10**, **MIG**, **MIP-3a** |
| `conc` | Concentration of that cytokine in the sample (units are pg/mL) |
| `limits` | Whether the measured value was `within limits` (reliable reading) or `out of range` (too low or too high for the test to measure accurately — the actual value may be an upper or lower bound) |

### What these cytokines tell us (in plain language):

- **IL-1a, IL-1b** — inflammation starters
- **IL-6** — general inflammation signal
- **IL-8** — recruits immune cells to the site
- **IL-10** — anti-inflammatory (calms things down)
- **TNFa** — strong inflammation signal
- **IFN-Y** — antiviral immune response
- **IP-10, MIG, MIP-3a** — chemical signals that attract immune cells

---

## How the files connect

```
01_participant_metadata  ──┬── pid
                           │
00_sample_ids  ────────────┼── pid + time_point + sample_id
                           │
02_qpcr_results  ──────────┘── sample_id
03_luminex_results  ───────┘── sample_id
```

So you can join them together using `pid` (for participant info) and
`sample_id` (for the lab results).