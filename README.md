# Computable Capacity and Predictability Indicators for UTM and AAM in SysML v2

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24811729.svg)](https://doi.org/10.5281/zenodo.24811729)

Model, code and data for the paper *"Computable Capacity and Predictability Indicators for UTM and AAM: A SysML v2
Model Anchored in the FAA Concepts of Operations"* (A. S. M. Tostes, D. R. Pleffken and C. S. Cerqueira; submitted
to *IEEE Access*).

The repository contains:
- a SysML v2 model of four Key Performance Indicators (KPIs) for Unmanned Aircraft System Traffic Management (UTM)
  and Advanced Air Mobility (AAM), derived from the ICAO Capacity and Predictability Key Performance Areas and
  anchored in the FAA UTM ConOps v2.0 and UAM ConOps v2.0: UTM-CAP-01, UTM-PRED-01, AAM-CAP-01 and AAM-PRED-01;
- the calculability analysis (E1), computed as a query over the model;
- synthetic data generators and experiments (E2–E5) for the four KPIs;
- an interactive dashboard of the synthetic results.

> **Scope.** All scenario values are illustrative assumptions. The synthetic results characterize the behaviour
> of the KPIs in a model, namely computability, sensitivity and discrimination. They are not empirical
> validation and are not evidence about real UTM or AAM operations.

## Quick start

```bash
pip install -r requirements.txt
./reproduce.sh          # runs E1, the model–code conformance check and E2–E5, and compares with the committed outputs
```

The SysML v2 notebooks run in the OMG SysML v2 Pilot Implementation (Jupyter kernel `jupyter-sysml-kernel` 0.62.0,
conda-forge):

```bash
conda create -n sysml -c conda-forge jupyter-sysml-kernel=0.62.0
conda activate sysml
jupyter lab             # open models/*.ipynb with the "SysML" kernel
```

`KPI_Core.ipynb` holds the shared core; `UTM_Performance.ipynb` and `AAM_Performance.ipynb` repeat the core and run
on their own.

## Contents

| Path | Content |
|---|---|
| `models/KPI_Core.*` | Shared core: KPI and data-source metadata, the eleven ICAO KPAs, the UTM and AAM system boundaries, and the calculation patterns |
| `models/UTM_Performance.*`, `models/AAM_Performance.*` | Minimum architecture of each concept of operations, data items with source classes, measurement parameters, Performance Objectives, the two KPIs per domain, diagnostics, traceability with input roles, analysis case and targets |
| `e1/` | `e1_from_model.py` (E1 query), `sysml_text.py` (reader of the textual notation), `schema_check.py` (model–code conformance) |
| `e1/outputs/` | E1 result as JSON and CSV, and the LaTeX table of the paper |
| `synthetic/code/` | Parameters, UTM and UAM generators, the four KPIs and their diagnostics, experiments and figures |
| `synthetic/data/` | Logs of one base-case run per domain (seed 20261106), with the fields of the `item def`s |
| `synthetic/results/` | `runs.csv` (one row per run), `summary.csv` (mean and 95% CI per condition), `E3_correlation.csv` |
| `synthetic/figures/` | pgfplots sources, plotted data and PDFs of the figures |
| `dashboard/` | Self-contained HTML dashboard (English and Portuguese) and the data it embeds |

## How the model is used in the analysis

- **Source classes as metadata.** Every data-item attribute that a KPI consumes carries `@DataSource`
  (network-shared, provider-archived, internally held, not addressed, with the ConOps section and printed page),
  and every dependency from a KPI to such an attribute carries `@KPIInputRole` (principal or supporting).
- **E1 as a query.** `e1/e1_from_model.py` reads the `.sysml` files, follows the dependencies from each KPI,
  collects the annotations and applies the rule: C1 if every input is network-shared or provider-archived; C2 if
  the principal input is, but another is not; C3 if the principal input is internally held or not addressed.
  The reader recovers the containment tree only; it is not a SysML v2 parser and assumes models already
  validated by the Pilot Implementation.
- **Model–code conformance.** `e1/schema_check.py` checks that every data-item attribute a KPI depends on is a
  column of the generated logs, and that every column the KPI code reads is declared in the model.
- **Targets as requirements.** Each target specializes its Performance Objective with a `require constraint`, is
  bound to the analysis result, and is asserted of the base case with `satisfy`. Target values are illustrative.

## Reproducibility

Seeds are fixed (base seed 20261106; per-condition seeds by CRC32), so `reproduce.sh` regenerates the committed
results byte for byte. Tested with Python 3.13, numpy 2.5, pandas 3.0 and scipy 1.18. Figures also need
`pdflatex` with `pgfplots`. The FAA concepts of operations are not redistributed here; see the references in
the paper.

## Versions

- **v2.0.0** (2026-12-03, https://doi.org/10.5281/zenodo.24811729): the repository now covers only the four KPIs of the paper, which derives them itself
  from the ICAO framework. The 30-candidate catalog of earlier releases is removed; the domain models are renamed
  `UTM_Performance` and `AAM_Performance`, and the core `KPI_Core`. E1 is computed for the four KPIs. The synthetic
  data and results are unchanged.
- **v1.1.0** (2026-11-24): https://doi.org/10.5281/zenodo.24506400
- **v1.0.0** (2026-11-09): https://doi.org/10.5281/zenodo.24091466

## Citation

See `CITATION.cff`. Please cite the paper and, for this material, the archived release used in the paper (v2.0.0).

## License

- Code (`e1/*.py`, `synthetic/code/`, `reproduce.sh`): MIT License, see `LICENSE`.
- Models, data, results, figures and dashboard: Creative Commons Attribution 4.0 International (CC BY 4.0),
  see `LICENSE-CC-BY-4.0.md`.
