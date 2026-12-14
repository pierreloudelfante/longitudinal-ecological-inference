# Test index

[Research pipeline](../PIPELINE.md#code) · [Script index](../code_longitudinal/README.md) · [Test commands](../reproducibility/README.md#technical-checks)

This page covers the 25 test modules and the shared setup file on `main`. Use the complete portable v2.6 kit for tests that check the original file inventory. The [archived test suite](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/archive/v2.6-replication/tests) includes tests for earlier code.

## Analysis checks

| File | What it checks |
| --- | --- |
| [`conftest.py`](conftest.py) | Sets the project path and local cache directories for the tests. |
| [`test_panel.py`](test_panel.py) | Checks sample balance, reproducibility, nesting and municipal identifiers. |
| [`test_partitions.py`](test_partitions.py) | Checks group totals, rounding, municipal codes and electoral denominators. |
| [`test_nls.py`](test_nls.py) | Tests fitted probabilities, the least squares objective, standard errors and group weights on synthetic data. |
| [`test_identification_v2.py`](test_identification_v2.py) | Checks feasible bounds and detects model designs that cannot distinguish groups. |
| [`test_diagnostics_v2.py`](test_diagnostics_v2.py) | Checks how convergence, sampling problems and missing metrics affect the reported status. |
| [`test_postprocess_aggregates_v2.py`](test_postprocess_aggregates_v2.py) | Verifies group weights, municipal alignment and uncertainty intervals across posterior draws. |
| [`test_consolidation_core.py`](test_consolidation_core.py) | Checks that aggregate KRT tables can use a saved contrast when the trace is unavailable. |
| [`test_release_scope.py`](test_release_scope.py) | Checks expected counts, reproducible seeds, model settings and diagnostic warnings. |
| [`test_rxc_panel_extension_v11.py`](test_rxc_panel_extension_v11.py) | Checks eligibility for the 22 additional RxC pairs and rejects incomplete audits. |
| [`test_density_report_atlas.py`](test_density_report_atlas.py) | Checks navigation across years and methods and links to full-size density plots. |

## Replication and recovery

| File | What it checks |
| --- | --- |
| [`test_replication.py`](../reproducibility/tests_v2/test_replication.py) | Checks the stage order, file integrity, setup requirements and input validation before estimation. |
| [`test_production_scope.py`](../reproducibility/tests_v2/test_production_scope.py) | Checks pair selection and output requirements for full and shorter runs. |
| [`test_mini_replay_2022.py`](../reproducibility/tests_v2/test_mini_replay_2022.py) | Confirms that the short run uses the same stages, sampling settings and table formats. |
| [`test_r_replay.py`](../reproducibility/tests_v2/test_r_replay.py) | Checks each R seed against the recorded seed and rejects reuse of a fit with the wrong seed. |
| [`test_covariate_lookup_scope.py`](../reproducibility/tests_v2/test_covariate_lookup_scope.py) | Verifies that selecting fewer elections preserves the covariate inputs for each retained pair. |
| [`test_supervised_dispatch.py`](../reproducibility/tests_v2/test_supervised_dispatch.py) | Checks that model settings and seeds reach each worker and that it saves the required files. |
| [`test_estimation_process.py`](../reproducibility/tests_v2/test_estimation_process.py) | Tests time limits, progress signals and cleanup of child processes. |
| [`test_estimation_recovery.py`](../reproducibility/tests_v2/test_estimation_recovery.py) | Checks how interruptions, failed attempts and retries affect saved progress. |
| [`test_estimation_failure_integration.py`](../reproducibility/tests_v2/test_estimation_failure_integration.py) | Checks which fits can continue after a failure and when consolidation must stop. |
| [`test_krt_recovery_outputs.py`](../reproducibility/tests_v2/test_krt_recovery_outputs.py) | Rejects incomplete KRT results even if the worker reports success. |
| [`test_failure_report.py`](../reproducibility/tests_v2/test_failure_report.py) | Checks that the failure report records the problem and the correct command to resume. |

## Output checks

| File | What it checks |
| --- | --- |
| [`test_historical_asset_assembly.py`](../reproducibility/tests_v2/test_historical_asset_assembly.py) | Checks that the tables retain original labels and metadata and count each contrast once. |
| [`test_certification.py`](../reproducibility/tests_v2/test_certification.py) | Tests comparison rules for tables, identifiers, figures, text and numerical differences. |
| [`test_certification_scope.py`](../reproducibility/tests_v2/test_certification_scope.py) | Checks that comparing a subset preserves the reference and cannot certify a full run. |
| [`test_scoped_delivery_builders.py`](../reproducibility/test_scoped_delivery_builders.py) | Checks output inventories, coverage text, atlas labels and panel files for the selected pairs. |
