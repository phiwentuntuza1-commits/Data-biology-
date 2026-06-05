# Group A — Yogurt Study Data Guide

This folder contains data from a study where participants were split into two **arms**: a **yogurt** group and an **unchanged_diet** (control) group. Samples were taken at two **time points**: **baseline** (before antibiotics) and **after_antibiotic** (after a course of antibiotics).

There are 4 files. Here's what's in each one.

---

## File 1: `00_sample_ids_yogurt.csv`

**Each row represents** one biological sample collected from a participant at one time point.

| Column | Meaning |
|--------|---------|
| `pid` | Participant ID (e.g. `pid_25`). Links samples from the same person across time points. |
| `time_point` | When the sample was taken — either `baseline` (before antibiotics) or `after_antibiotic` (after the antibiotic course). |
| `arm` | Which study group the participant is in — `yogurt` (ate yogurt) or `unchanged_diet` (control, no yogurt). |
| `sample_id` | Unique ID for this specific sample (e.g. `UNCH001`, `YOG002`). Used to look up lab results in the other files. |

**Key info**: 102 samples total. Each participant appears twice (baseline + after antibiotic). The `sample_id` prefix tells you the arm: `UNCH` = unchanged diet, `YOG` = yogurt.

---

## File 2: `01_participant_metadata_yogurt.csv`

**Each row represents** one participant (person) in the study.

| Column | Meaning |
|--------|---------|
| `pid` | Participant ID — matches the `pid` in file 1. |
| `arm` | Which study group — `yogurt` or `unchanged_diet`. |
| `days_since_last_sex` | Number of days since the participant last had sex when the sample was taken. |
| `birth_control` | Type of birth control — either `no hormonal birth control` or `Depoprovera` (a hormonal contraceptive injection). |
| `age` | Participant's age in years. |
| `education` | Highest education level (categories: `less than grade 9`, `grade 10-12, not matriculated`, `grade 10-12, matriculated`, `post-secondary`). |
| `sex` | Participant's sex (all `female` in this dataset). |

**Key info**: 51 participants. This file has one row per person (not per sample), so it has half as many rows as file 1.

---

## File 3: `02_qpcr_results_yogurt.csv`

**Each row represents** one sample's qPCR results — a lab technique that measures how much bacterial DNA is present.

| Column | Meaning |
|--------|---------|
| `sample_id` | Sample ID — matches file 1. |
| `qpcr_bacteria` | Total amount of bacterial DNA detected in the sample (a measure of the overall bacterial load). |
| `qpcr_crispatus` | Amount of *Lactobacillus crispatus* DNA — a "good" bacteria that's linked to healthy vaginal microbiomes. |
| `qpcr_iners` | Amount of *Lactobacillus iners* DNA — another *Lactobacillus* species, but less protective than *crispatus*. |

**Key info**: These numbers are measurements from qPCR (quantitative polymerase chain reaction), which amplifies and counts specific DNA sequences. Higher numbers = more of that bacteria present.

---

## File 4: `03_luminex_results_yogurt.csv`

**Each row represents** one measurement of one **cytokine** from one sample. Cytokines are proteins the immune system uses to communicate — they signal inflammation or anti-inflammatory responses.

| Column | Meaning |
|--------|---------|
| `sample_id` | Sample ID — matches file 1. |
| `cytokine` | Which cytokine was measured (e.g. IL-1a, IL-8, TNFa, IP-10). See table below. |
| `conc` | The concentration of that cytokine, in some unit (likely pg/mL). |
| `limits` | Whether the measurement was `within limits` (accurate) or `out of range` (too high or too low to measure accurately). |

### What each cytokine tells you

| Cytokine | Role |
|----------|------|
| **IL-1a** | Promotes inflammation — released when cells are damaged. |
| **IL-1b** | A major pro-inflammatory signal — involved in immune responses. |
| **IL-6** | Can be both pro- and anti-inflammatory; often elevated during infection. |
| **IL-8** | Attracts immune cells (neutrophils) to a site of infection/inflammation. |
| **IL-10** | Anti-inflammatory — calms down the immune response. |
| **TNFa** | A key pro-inflammatory signal, involved in many immune responses. |
| **IFN-Y** | Important for fighting viral and bacterial infections. |
| **IP-10** | Attracts immune cells (T cells) to sites of inflammation. |
| **MIG** | Similar to IP-10 — recruits T cells. |
| **MIP-3a** | Attracts immune cells (dendritic cells, T cells) to mucosal surfaces. |

**Key info**: This file is in **long format** — each sample has 10 rows (one per cytokine measured). So there are many more rows than samples. A concentration marked `out of range` means the value was below or above what the lab equipment could reliably measure.

---

## How the files connect

```
01_participant_metadata  ─── pid ───→  00_sample_ids  ─── sample_id ───→  02_qpcr_results
                                              │
                                              └──── sample_id ───→  03_luminex_results
```

- **File 1** links participants to their samples.
- **File 2** gives you info about each participant (one row per person).
- **File 3** gives qPCR bacterial measurements (one row per sample).
- **File 4** gives immune cytokine measurements (10 rows per sample).

So you can join them together by `pid` or `sample_id` to ask questions like: *Does eating yogurt change which bacteria are present after antibiotics? Does it affect inflammation?*
