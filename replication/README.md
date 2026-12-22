# Replication

Start with [run.ps1](../run.ps1) at the repository root. It runs **one action at a time** in the separate portable v2.6 kit. Only `Run` starts model estimation.

[Materials and commands](../REPLICATION_GUIDE.md) · [17 research stages](../PIPELINE.md#code) · [Analysis scripts](../code/README.md) · [Tests](../tests/README.md)

## How the launcher works

1. [Read the arguments](../run.ps1#L2-L8). `-Kit` points to the extracted kit. `-Action` defaults to `Plan`. Use `-DataPath` for a separate data folder and `-Rscript` for a specific R executable.
2. [Check both entry scripts](../run.ps1#L10-L22). The launcher stops if either script is missing or its SHA-256 hash differs from the original.
3. [Select the action](../run.ps1#L24-L45). `Download` calls the kit’s data script, `TELECHARGER_DONNEES_BRUTES.ps1`. The other actions call its workflow script with different options.
4. [Run the selected script](../run.ps1#L47-L48) in a separate PowerShell process and return its exit code. Zero indicates success for that action.

| Action | What happens in the kit | What to look for |
| --- | --- | --- |
| [Plan](workflow/pipeline.py#L338-L381) | Checks the study design, model settings and recorded seeds before setting up the environment. | A printed plan with 31 input archives, 26 elections and 610 expected files. |
| [Download](workflow/download_data.ps1) | Reuses verified ZIPs, downloads missing ones and checks sizes and hashes. | 31 verified source archives. An invalid existing file can stop the download. |
| [Check](workflow/pipeline.py#L715-L778) | Sets up Python, installs missing or mismatched dependencies if needed, checks the kit, data, reference ZIP, R and resources, and tests PDF creation. | A setup report in `JOURNAUX_REPRODUCTION/PREFLIGHT_DERNIER.txt`. |
| [Run](workflow/pipeline.py#L1325-L1425) | Repeats the setup checks, runs or resumes the analysis, then verifies, packages and compares the results. | A new ZIP and a comparison report under `deliverables/`. |

The kit writes its logs and results inside the extraction folder. The [file map](reference/source_paths.csv) matches each GitHub source to its original path. Editing a GitHub copy does not change the code executed by the kit.

## Workflow files

Follow [run_workflow.ps1](workflow/run_workflow.ps1#L300-L305) into [pipeline.py](workflow/pipeline.py#L1513-L1535) to see how PowerShell passes control to Python. Their original names in the kit are `REPRODUIRE_TOUT.ps1` and `reproducibility/replication_complete.py`. The links below use their public names.

| File | Role |
| --- | --- |
| [`download_data.ps1`](workflow/download_data.ps1) | Reads the [source list](reference/source_archives.json) and saves each download under its final name after verification. |
| [`run_workflow.ps1`](workflow/run_workflow.ps1) | Handles the plan request or prepares the local Python environment, locates R and a browser, and calls Python. |
| [`pipeline.py`](workflow/pipeline.py) | Defines the [stage order](workflow/pipeline.py#L47-L51), [dispatches each stage](workflow/pipeline.py#L945-L1094) and records progress. |
| [`select_models.py`](workflow/select_models.py) | Selects election–scenario pairs. The public launcher uses the full study. |
| [`estimation_process.py`](workflow/estimation_process.py) | Monitors individual fits, enforces time limits and stops child processes after failure. |
| [`estimation_recovery.py`](workflow/estimation_recovery.py) | Tracks each fit and retries a temporary failure once. Records failures that require an explicit retry. |
| [`failure_report.py`](workflow/failure_report.py) | Records the failed stage, log location and recovery command. |
| [`combine_figures.ps1`](workflow/combine_figures.ps1) | Places legislative and presidential figures side by side for eight scenarios. The archived [slides](../outputs/presentation/slides.pptx) are separate. |
| [`report_template.html`](workflow/report_template.html) | Supplies the page layout for the [report builder](../code/python/reporting/render_report.py) before PDF rendering. |
| [`__init__.py`](workflow/__init__.py) | Identifies the kit’s workflow directory as a Python package. |

## Environment, reference files and validation

- [Environment](environment/README.md) holds the [Python dependencies](environment/requirements-python312.lock.txt), [R package versions](environment/r-packages.lock.json) and [R library inventory](environment/r-runtime-library-manifest.json). [`check_r_environment.R`](environment/check_r_environment.R) checks versions and loads native packages.
- [Reference files](reference/README.md) record the sources, panel, model settings, output inventory and comparison rules. These are inputs to the checks.

| Validation file | Role |
| --- | --- |
| [`expected_outputs.py`](validation/expected_outputs.py) | Lists expected files and table sizes for the selected pairs. |
| [`compare_results.py`](validation/compare_results.py) | Compares the new ZIP with the reference using [exact matches and numerical tolerances](reference/comparison_rules.json). |
| [`render_reference.py`](validation/render_reference.py) | Builds comparison figures and reports for a reduced study scope. The full run does not use it. |

## Progress and recovery

The kit writes one log per stage and saves progress in `.runtime/replication_v2/state.json`. On restart, it [checks that the inputs, study scope, code, reference files and Python dependencies still match](workflow/pipeline.py#L1338-L1367). It skips completed stages except for verification and packaging, which run again.

After a failure, read `JOURNAUX_REPRODUCTION/DERNIER_ECHEC.txt`. Follow the [recovery instructions](../REPLICATION_GUIDE.md#outputs-and-recovery) before restarting.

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
