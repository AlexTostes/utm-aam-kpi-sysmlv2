"""Experiment E1 as a query over the SysML v2 model.

Domain models (UTM_Performance, AAM_Performance): each KPI reaches data-item attributes through dependencies
annotated with @KPIInputRole; the attributes carry @DataSource.
The calculability rule is applied to what the query returns:
  C1 every input is NetworkShared or ProviderArchived
  C2 the principal input is NetworkShared or ProviderArchived, another input is InternallyHeld or NotAddressed
  C3 the principal input is InternallyHeld or NotAddressed
Usage: e1_from_model.py <models dir> [output dir]
"""
import json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sysml_text import parse, text_of, metadata

ABBR = {"NetworkShared": "NS", "ProviderArchived": "PA", "InternallyHeld": "IH", "NotAddressed": "NA"}
DEFINED = {"NS", "PA"}


def rule(inputs):
    """inputs: list of (role, class)."""
    principal = [c for r, c in inputs if r == "Principal"]
    assert len(principal) == 1, inputs
    if principal[0] not in DEFINED:
        return "C3"
    return "C1" if all(c in DEFINED for _, c in inputs) else "C2"


def focused(path):
    root = parse(open(path, encoding="utf-8").read())
    pkg = root.children[0]
    attr_src = {}
    for d in pkg.children:
        m = re.match(r"(?:item|part) def (\w+)", d.header)
        if m:
            for a in d.children:
                ma = re.match(r"attribute (\w+)\s*:", a.header)
                ds = metadata(a, "DataSource") if ma else None
                if ds:
                    attr_src[f"{m.group(1)}::{ma.group(1)}"] = (ABBR[ds["sourceClass"]], ds["conopsRef"])
    kpis = {}
    for d in pkg.children:
        m = re.match(r"calc def <'([^']+)'>\s+(\w+)", d.header)
        if m:
            kpis[m.group(2)] = m.group(1)
    found = {}
    for d in pkg.children:
        m = re.match(r"dependency (\w+) from (\w+) to (\w+::\w+)$", d.header)
        if m and m.group(2) in kpis and m.group(3) in attr_src:
            role = metadata(d, "KPIInputRole")["role"]
            cls, ref = attr_src[m.group(3)]
            found.setdefault(kpis[m.group(2)], []).append((m.group(3), cls, ref, role))
    return {k: {"inputs": v, "calc": rule([(r, c) for _, c, _, r in v])} for k, v in found.items()}


LATEX_CLASS = {"NS": "NS", "PA": "PA", "IH": "IH", "NA": "NA"}


def tex(s):
    return s.replace("_", r"\_").replace("§", r"\S").replace("&", r"\&")


if __name__ == "__main__":
    models, out = sys.argv[1], (sys.argv[2] if len(sys.argv) > 2 else None)
    res = {**focused(os.path.join(models, "UTM_Performance.sysml")), **focused(os.path.join(models, "AAM_Performance.sysml"))}
    from collections import Counter
    for k, v in res.items():
        print(k, v["calc"], [(a, c, r[0]) for a, c, _, r in v["inputs"]])
    print("inputs by class", Counter(c for v in res.values() for _, c, _, _ in v["inputs"]))
    if out:
        os.makedirs(out, exist_ok=True)
        json.dump(res, open(os.path.join(out, "E1_result.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
        with open(os.path.join(out, "E1_inputs.csv"), "w", encoding="utf-8") as f:
            f.write("kpi,class,input,role,source_class,conops_ref\n")
            for k, v in res.items():
                for a, c, ref, r in v["inputs"]:
                    f.write(f'{k},{v["calc"]},{a},{r},{c},"{ref}"\n')
        lines = [r"\begin{table}[!t]",
                 r"\caption{Inputs of the four KPIs, their source in the concepts of operations, and the resulting calculability class, as returned by the query over the model. (P) marks the principal input; NS, network-shared; PA, provider-archived; IH, internally held; NA, not addressed.}",
                 r"\label{tab:calculability}", r"\centering", r"\footnotesize", r"\renewcommand{\arraystretch}{1.08}",
                 r"\setlength{\tabcolsep}{4pt}",
                 r"\begin{tabularx}{\columnwidth}{@{}>{\raggedright\arraybackslash}p{0.46\columnwidth}c>{\raggedright\arraybackslash}X@{}}",
                 r"\toprule", r"\textbf{Data-item attribute} & \textbf{Source} & \textbf{ConOps reference} \\"]
        for k in ["UTM-CAP-01", "UTM-PRED-01", "AAM-CAP-01", "AAM-PRED-01"]:
            v = res[k]
            lines.append(r"\midrule")
            lines.append(r"\multicolumn{3}{@{}l}{\textit{" + k + ", class " + v["calc"] + r"}} \\")
            ins = sorted(v["inputs"], key=lambda x: (x[3] != "Principal", x[0]))
            for a, c, ref, r in ins:
                it, at = a.split("::")
                lines.append(r"\texttt{" + tex(it) + r"::\allowbreak " + tex(at) + "}" + (" (P)" if r == "Principal" else "")
                             + " & " + c + " & " + (tex(ref) if ref and not ref.startswith("-") else "--") + r" \\")
        lines += [r"\bottomrule", r"\end{tabularx}", r"\end{table}"]
        open(os.path.join(out, "tab_calculability.tex"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
