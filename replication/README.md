# Replication

Start with the [replication guide](../REPLICATION_GUIDE.md#run-the-workflow). The single entry point is [run.ps1](../run.ps1) at the repository root. It runs the original scripts in a separate, extracted v2.6 kit.

| Folder | Purpose | Key file |
| --- | --- | --- |
| [workflow](workflow) | Prepare data, coordinate the 17 stages and resume interrupted work | [Stage order](workflow/pipeline.py#L47-L51) |
| [environment](environment/README.md) | Specify Python and R dependencies | [Python versions](environment/requirements-python312.lock.txt) |
| [reference](reference/README.md) | Identify the source archives, panel, model settings and expected outputs | [Expected results](reference/expected_results.json) |
| [validation](validation) | Compare a new results ZIP with the original | [Comparison code](validation/compare_results.py) |

The [Python](../code/python) and [R](../code/r) files implement the analysis. The [test index](../tests/README.md) lists the automated checks. See the [report and slides](../outputs) for the published findings.

## Technical checks

Use [Plan](../REPLICATION_GUIDE.md#run-the-workflow) to inspect the scope without estimating models. The following optional commands run from the **extracted kit** in its pinned Python environment. The module names follow the [original paths](reference/source_paths.csv).

```powershell
python -m reproducibility.replication_complete integrity
python -m unittest discover -s reproducibility/tests_v2 -v
python -m pytest -q tests/test_nls.py
```

The full run compares the rebuilt ZIP automatically. To repeat only the comparison from the extracted kit, use the following command.

```powershell
python -m reproducibility.replication_complete certify --reference-results .\longitudinal_2000_results.zip --candidate-results .\deliverables\longitudinal_2000_results_recalcules.zip
```

See the [verification status](../REPLICATION_GUIDE.md#verification-status) and [original verification notes](https://github.com/pierreloudelfante/longitudinal-ecological-inference/blob/62d8c03e318b794e8dc044c979fc240cc57df2c7/reproducibility/CERTIFICATION_SCIENTIFIQUE_V2_2.md).
