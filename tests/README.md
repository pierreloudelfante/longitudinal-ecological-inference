# Test index

[Research pipeline](../PIPELINE.md#code) · [Script index](../code/README.md) · [Test commands](../replication/README.md#technical-checks)

Run the following command at the repository root in an environment with the [study dependencies](../replication/environment/README.md) and pytest.

```powershell
python -m pytest -q -rs tests
```

The 25 test modules share a temporary copy of the sources. The setup uses the [path list](../replication/reference/source_paths.csv) to restore the import paths of the original scripts. Changes to this public copy do not affect a separate replication kit.

Some tests require external files. Set the relevant environment variables before running pytest. Tests without the required materials report a skip. Supplying an incorrect path fails the corresponding check.

| PowerShell variable | Value |
| --- | --- |
| `$env:LONGITUDINAL_TEST_KIT` | Path to the extracted original v2.6 kit for the inventory, original guide and script checks |
| `$env:LONGITUDINAL_TEST_PANEL` | Folder containing the saved panels, presence records, panel manifest and master Parquet file |
| `$env:LONGITUDINAL_TEST_REFERENCE_ZIP` | Path to the original results ZIP for comparisons of the report text and panel exports |

The [short-run fixture](fixtures/short_run_compatibility.py) checks the older command interface. The [extended](fixtures/extended_scope.json) and [fallback](fixtures/pymc_fallback.json) settings exercise additional scenarios.

## Analysis checks

| File | What it checks |
| --- | --- |
| [`conftest.py`](conftest.py) | Copies sources to their original paths in a temporary directory and sets the test import and cache paths. |
| [`test_panel.py`](analysis/test_panel.py) | Checks sample balance, reproducibility, nesting and municipal identifiers. |
| [`test_partitions.py`](analysis/test_partitions.py) | Checks group totals, rounding, municipal codes and electoral denominators. |
| [`test_nls.py`](analysis/test_nls.py) | Tests fitted probabilities, the least squares objective, standard errors and group weights on synthetic data. |
| [`test_identification.py`](analysis/test_identification.py) | Checks feasible bounds and detects model designs that cannot distinguish groups. |
| [`test_diagnostics.py`](analysis/test_diagnostics.py) | Checks how convergence, sampling problems and missing metrics affect the reported status. |
| [`test_postprocess_aggregates.py`](analysis/test_postprocess_aggregates.py) | Verifies group weights, municipal alignment and uncertainty intervals across posterior draws. |
| [`test_consolidation_core.py`](analysis/test_consolidation_core.py) | Checks that aggregate KRT tables can use a saved contrast when the trace is unavailable. |
| [`test_release_scope.py`](analysis/test_release_scope.py) | Checks expected counts, reproducible seeds, model settings and diagnostic warnings. |
| [`test_rxc_panel_extension.py`](analysis/test_rxc_panel_extension.py) | Checks eligibility for the 22 additional RxC pairs and rejects incomplete audits. |
| [`test_density_report_atlas.py`](analysis/test_density_report_atlas.py) | Checks navigation across years and methods and links to full-size density plots. |

## Replication and recovery

| File | What it checks |
| --- | --- |
| [`test_replication.py`](replication/test_replication.py) | Checks the stage order, file integrity, setup requirements and input validation before estimation. |
| [`test_production_scope.py`](replication/test_production_scope.py) | Checks pair selection and output requirements for full and shorter runs. |
| [`test_short_run.py`](replication/test_short_run.py) | Confirms that the short run uses the same stages, sampling settings and table formats. |
| [`test_r_replay.py`](replication/test_r_replay.py) | Checks each R seed against the recorded seed and rejects reuse of a fit with the wrong seed. |
| [`test_covariate_lookup_scope.py`](replication/test_covariate_lookup_scope.py) | Verifies that selecting fewer elections preserves the covariate inputs for each retained pair. |
| [`test_supervised_dispatch.py`](replication/test_supervised_dispatch.py) | Checks that model settings and seeds reach each worker and that it saves the required files. |
| [`test_estimation_process.py`](replication/test_estimation_process.py) | Tests time limits, progress signals and cleanup of child processes. |
| [`test_estimation_recovery.py`](replication/test_estimation_recovery.py) | Checks how interruptions, failed attempts and retries affect saved progress. |
| [`test_estimation_failure_integration.py`](replication/test_estimation_failure_integration.py) | Checks which fits can continue after a failure and when consolidation must stop. |
| [`test_krt_recovery_outputs.py`](replication/test_krt_recovery_outputs.py) | Rejects incomplete KRT results even if the worker reports success. |
| [`test_failure_report.py`](replication/test_failure_report.py) | Checks that the failure report records the problem and the correct command to resume. |

## Output checks

| File | What it checks |
| --- | --- |
| [`test_historical_asset_assembly.py`](replication/test_historical_asset_assembly.py) | Checks that the tables retain original labels and metadata and count each contrast once. |
| [`test_certification.py`](replication/test_certification.py) | Tests comparison rules for tables, identifiers, figures, text and numerical differences. |
| [`test_certification_scope.py`](replication/test_certification_scope.py) | Checks that comparing a subset preserves the reference and cannot certify a full run. |
| [`test_scoped_delivery_builders.py`](replication/test_scoped_delivery_builders.py) | Checks output inventories, coverage text, atlas labels and panel files for the selected pairs. |
