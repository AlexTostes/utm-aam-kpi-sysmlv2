#!/usr/bin/env bash
# Reproduces the computational results of the paper from this repository and compares them with the
# committed outputs. Takes about a minute. Requires Python 3 with the packages in requirements.txt.
set -euo pipefail
cd "$(dirname "$0")"
OUT=_reproduce
rm -rf "$OUT"; mkdir -p "$OUT"

echo "1/3 E1: calculability of the four KPIs as a query over the SysML v2 models"
python3 e1/e1_from_model.py models "$OUT/e1"
for f in tab_calculability.tex E1_inputs.csv E1_result.json; do
  cmp -s "$OUT/e1/$f" "e1/outputs/$f" && echo "   $f identical" || echo "   $f DIFFERS"; done

echo "2/3 Conformance between the models and the KPI code"
python3 e1/schema_check.py models synthetic/code/kpis.py synthetic/data

echo "3/3 Synthetic experiments E2-E5 (30 replications per condition)"
mkdir -p "$OUT/synthetic"
(cd synthetic/code && python3 run_experiments.py "../../$OUT/synthetic" 30 > /dev/null)
for f in results/summary.csv results/E3_correlation.csv data/UTM_OperationIntent_base.csv data/AAM_FlightRecord_base.csv; do
  cmp -s "$OUT/synthetic/$f" "synthetic/$f" && echo "   $f identical" || echo "   $f DIFFERS"; done
echo "Done. Figures: cd synthetic/code && python3 make_figures.py .. (needs pdflatex with pgfplots)."
