# Research pipeline

## Data

### Data availability

The study uses **31 ZIP archives** from the data of Julia Cagé and Thomas Piketty, *Une histoire du conflit politique. Élections et inégalités sociales en France, 1789–2022* (Le Seuil, 2023). The authors provide public downloads and request that users cite the source. [Provider downloads and citation](https://www.unehistoireduconflitpolitique.fr/download.html)

| Input group | Role |
| --- | --- |
| 26 electoral archives | Municipality-level election results used to construct the political partitions. |
| 5 socioeconomic archives | Municipality characteristics used to construct and harmonise social groups and covariates. |

The [input manifest](reproducibility/contract_v2/DONNEES_REQUISES.csv) gives each archive's filename, source URL, byte size, and SHA-256 hash. The [acquisition script](TELECHARGER_DONNEES_BRUTES.ps1) obtains and checks those files. The [data folder README](DONNEES_BRUTES/README.md) describes where to put the archives. The [source readers](code_longitudinal/data_io.py) harmonise municipal identifiers across elections.

## Code

The [main script](REPRODUIRE_TOUT.ps1) runs [17 stages in order](reproducibility/replication_complete.py#L47-L51) in the portable v2.6 kit. A **pair** is one election and one scenario. For example, [the 1962 legislative election under H0A](reproducibility/contract_v2/krt_replay_240.json#L4-L10) is one pair. The [scenario](code_longitudinal/spec_registry.py#L97-L110) defines two occupational groups and two outcomes (abstention and participation).

Select a stage to see its code, or a research task to see the files behind it. The [full script index](code_longitudinal/README.md) also covers [shared modules](code_longitudinal/README.md#shared-python-modules), [optional checks](code_longitudinal/README.md#optional-checks) and [other tools](code_longitudinal/README.md#other-tools). The [test index](tests/README.md) describes the automated checks.

| Stage | Research task | What the full run does |
| --- | --- | --- |
| [1. `panel`](reproducibility/replication_complete.py#L954-L962) | [Build the panel](code_longitudinal/README.md#panel-and-model-inputs) | [Select municipalities](code_longitudinal/build_longitudinal_panel.py#L115) and check the 2,000 identifiers against the reference panel. |
| [2. `prepare`](reproducibility/replication_complete.py#L963-L982) | [Prepare model inputs](code_longitudinal/README.md#panel-and-model-inputs) | [Construct and check](code_longitudinal/prepare_inputs.py#L516) group counts, shares and voting totals for 292 pairs. |
| [3. `nls270`](reproducibility/replication_complete.py#L983-L987) | [Estimate baseline NLS](code_longitudinal/README.md#estimation) | [Fit 270 pairs](code_longitudinal/run_longitudinal_production.py) by nonlinear least squares (NLS). |
| [4. `krt240`](reproducibility/replication_complete.py#L988-L994) | [Estimate KRT in Python](code_longitudinal/README.md#estimation) | [Fit 240 two-by-two models](code_longitudinal/run_2x2_batch.py#L450) using the [King–Rosen–Tanner model](https://doi.org/10.1177/0049124199028001004) and [recorded settings](reproducibility/contract_v2/krt_replay_240.json). |
| [5. `canonical52`](reproducibility/replication_complete.py#L995-L1013) | [Assemble the initial tables](code_longitudinal/README.md#consolidation) | [Combine results](code_longitudinal/consolidation_core.py) for the 52 H0A and H1 KRT pairs and the 270 baseline NLS fits. |
| [6. `consolidate240`](reproducibility/replication_complete.py#L1014-L1019) | [Consolidate KRT](code_longitudinal/README.md#consolidation) | [Select one fit per pair](code_longitudinal/consolidate_current_krt_all_2x2.py) and build municipal and aggregate tables. |
| [7. `r240`](reproducibility/replication_complete.py#L1020-L1024) | [Estimate King EI in R](code_longitudinal/README.md#r-estimation-and-comparison) | [Run King’s model](code_longitudinal/run_r_ei_all_2x2.py) on the same 240 pairs with [recorded seeds](reproducibility/contract_v2/r_replay_240.json). |
| [8. `r_consolidate`](reproducibility/replication_complete.py#L1025-L1027) | [Compare Python and R](code_longitudinal/README.md#r-estimation-and-comparison) | [Combine the R fits](code_longitudinal/consolidate_r_ei_all_2x2.py) and [compare estimates](code_longitudinal/compare_python_r_ei_full_240.py) for matching pairs. |
| [9. `nls_rxc22`](reproducibility/replication_complete.py#L1028-L1035) | [Extend NLS to more categories](code_longitudinal/README.md#nls-extensions-and-coverage) | [Fit 22 additional pairs](code_longitudinal/run_rxc_panel_extension_v11.py) and [merge them with the first 270](code_longitudinal/consolidate_rxc_panel_extension_v11.py). |
| [10. `coverage`](reproducibility/replication_complete.py#L1036-L1037) | [Check coverage](code_longitudinal/README.md#nls-extensions-and-coverage) | [Summarise completed fits and diagnostics](code_longitudinal/build_current_estimation_coverage.py) for NLS and KRT by scenario. |
| [11. `covariates960`](reproducibility/replication_complete.py#L1038-L1041) | [Test sensitivity to covariates](code_longitudinal/README.md#nls-extensions-and-coverage) | [Fit four specifications](code_longitudinal/run_fast_nls_covariate_specs.py) for each of the 240 pairs, giving 960 fits. |
| [12. `full_sources`](reproducibility/replication_complete.py#L1042-L1055) | [Prepare report inputs](code_longitudinal/README.md#reporting) | [Check and assemble](code_longitudinal/build_full240_professor_release.py) source tables for all three methods. |
| [13. `assets`](reproducibility/replication_complete.py#L1056-L1057) | [Build tables and figures](code_longitudinal/README.md#reporting) | [Write the eight main tables](code_longitudinal/build_professor_release_assets.py#L395-L557), analysis figures and diagnostics. |
| [14. `density480`](reproducibility/replication_complete.py#L1058-L1071) | [Plot distributions](code_longitudinal/README.md#reporting) | [Draw 480 density plots in R](r_replication/generate_all_pair_density_figures.R) and [build the atlas](code_longitudinal/build_density_report_atlas.py). |
| [15. `report`](reproducibility/replication_complete.py#L1072-L1083) | [Render the report](code_longitudinal/README.md#reporting) | [Update the HTML template](code_longitudinal/repair_portable_report_from_template.py) with results and render the PDF. |
| [16. `verify`](reproducibility/replication_complete.py#L1084-L1086) | [Verify outputs](code_longitudinal/README.md#verification-and-packaging) | [Check files, table dimensions and coverage](reproducibility/replication_complete.py#L1115-L1176) against the [output inventory](reproducibility/contract_v2/expected_results_610.json). |
| [17. `package`](reproducibility/replication_complete.py#L1087-L1092) | [Package and compare](code_longitudinal/README.md#verification-and-packaging) | [Write a new results ZIP](reproducibility/replication_complete.py#L1179-L1215) and [compare it](reproducibility/certify_reproduction.py) with the reference archive. |

Use the [replication guide](REPLICATION_GUIDE.md#run-the-workflow) for the Windows commands and instructions on resuming a run.

## Outputs

The [replication guide](REPLICATION_GUIDE.md#obtain-the-replication-materials) lists the location and checksum of `longitudinal_2000_results.zip`. The eight main tables are in `02_TABLES_PRINCIPALES/`. The [table and figure builder](code_longitudinal/build_professor_release_assets.py#L395-L557) writes their final delivered form.

| Tables in the reference archive | Upstream work in the v2.6 workflow |
| --- | --- |
| `longitudinal_krt_aggregate.parquet` and `longitudinal_krt_commune.parquet` | [KRT consolidation](code_longitudinal/consolidate_current_krt_all_2x2.py) with `initial_only` selection. |
| `longitudinal_r_ei_aggregate.parquet` and `longitudinal_r_ei_commune.parquet` | [R King EI consolidation](code_longitudinal/consolidate_r_ei_all_2x2.py). |
| `longitudinal_nls.parquet` | [Baseline NLS](code_longitudinal/run_longitudinal_production.py) and [RxC consolidation](code_longitudinal/consolidate_rxc_panel_extension_v11.py). |
| `longitudinal_nls_covariates.parquet` and `longitudinal_nls_covariate_coefficients.parquet` | [Covariate NLS](code_longitudinal/run_fast_nls_covariate_specs.py). |
| `longitudinal_contrasts_krt_r_nls.parquet` | The asset builder combines the consolidated KRT, R King EI, and NLS tables. |

- `03_FIGURES/` includes trajectories, sensitivities, and 480 full density figures. The [asset builder](code_longitudinal/build_professor_release_assets.py) produces the analysis figures, and the [R density renderer](r_replication/generate_all_pair_density_figures.R) produces the full density figures.
- `01_RAPPORT/` contains the HTML/PDF report and the density atlas. The v2.6 workflow builds the [density atlas](code_longitudinal/build_density_report_atlas.py), generates the [report HTML](code_longitudinal/repair_portable_report_from_template.py), and renders it as PDF. An [archived report PDF](reproducibility/report/RAPPORT_LONGITUDINAL.source.pdf) is available to read.
- `04_PANEL_ET_HARMONISATION/` and `05_DIAGNOSTICS/` contain the delivered panel, harmonisation records, coverage and model diagnostics. The [expected output inventory](reproducibility/contract_v2/expected_results_610.json) lists the 610 files checked by v2.6.

## Execution evidence

- **Traceable to the archived results.** The [KRT replay contract](reproducibility/contract_v2/krt_replay_240.json) records 240 selected run IDs and arguments tied to the reference archive. The [R replay contract](reproducibility/contract_v2/r_replay_240.json) records the historical seeds and their source table. The results ZIP includes `06_DOCUMENTATION/REPRODUCE.md` and `06_DOCUMENTATION/DELIVERY_MANIFEST.json` for documented commands and shipped file hashes.
- **Called by the v2.6 replication workflow.** The code map above comes from the dispatcher and the modules it calls. The archived results ZIP lacks a complete execution transcript. The [release metadata](reproducibility/contract_v2/V26_PACKAGE_METADATA.json) records that a complete independent 610-output rerun after the final fix remains uncertified.

This guide groups code by task, drawing on the [World Bank DIME workflow](https://worldbank.github.io/dime-data-handbook/analysis.html) and the [World Bank guidance on replication packages](https://worldbank.github.io/wb-reproducible-research-repository/reproducibility_FAQs.html#how-should-i-organize-my-package).
