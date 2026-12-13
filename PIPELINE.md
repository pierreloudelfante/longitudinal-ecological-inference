# Research pipeline

## Data

The study uses **31 ZIP archives** from the data of Julia Cagé and Thomas Piketty, *Une histoire du conflit politique. Élections et inégalités sociales en France, 1789–2022* (Le Seuil, 2023). The authors provide public downloads and request that users cite the source. [Provider downloads and citation](https://www.unehistoireduconflitpolitique.fr/download.html)

| Input group | Role |
| --- | --- |
| 26 electoral archives | Municipality-level election results used to construct the political partitions. |
| 5 socioeconomic archives | Municipality characteristics used to construct and harmonise social groups and covariates. |

The [input manifest](reproducibility/contract_v2/DONNEES_REQUISES.csv) gives each archive's filename, source URL, byte size, and SHA-256 hash. The [acquisition script](TELECHARGER_DONNEES_BRUTES.ps1) obtains and checks those files. The [replication guide](REPLICATION_GUIDE.md#obtain-the-replication-materials) gives the location of the portable kit and reference archive.

## Code

[REPRODUIRE_TOUT.ps1](REPRODUIRE_TOUT.ps1) is the master script for v2.6. Its [dispatcher](reproducibility/replication_complete.py#L944) runs 17 stages. The map groups the main entry points by research task. This branch keeps the pipeline modules and their identified dependencies. The [complete v2.6 archive](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/archive/v2.6-replication) retains earlier workflows, alternate estimators, and the full test suite at their original paths.

| Research task | Main code in the v2.6 workflow | Produces |
| --- | --- | --- |
| Clean and harmonise | [Source readers and harmonisation](code_longitudinal/data_io.py), as used by the panel builder | Municipal data and identifiers harmonised across sources. |
| Construct the analysis inputs | [Longitudinal panel](code_longitudinal/build_longitudinal_panel.py) and [model inputs](code_longitudinal/prepare_inputs.py) | The fixed 2,000-municipality panel and election-by-scenario model matrices. |
| Estimate | [Python KRT](code_longitudinal/run_2x2_batch.py), [R King EI](r_replication/run_king_ei_replication.R) via the [R runner](code_longitudinal/run_r_ei_all_2x2.py), [baseline NLS](code_longitudinal/run_longitudinal_production.py), [RxC NLS](code_longitudinal/run_rxc_panel_extension_v11.py), and [covariate NLS](code_longitudinal/run_fast_nls_covariate_specs.py) | 240 KRT fits, 240 R King EI fits, 292 baseline NLS fits including RxC, and 960 covariate NLS specifications. |
| Consolidate and report | [KRT consolidation](code_longitudinal/consolidate_current_krt_all_2x2.py), [R consolidation](code_longitudinal/consolidate_r_ei_all_2x2.py), and the [release asset builder](code_longitudinal/build_professor_release_assets.py). See the output map for figure and report entry points. | Final tables, diagnostics, figures, and the report. |
| Validate and package | [Output inventory](reproducibility/contract_v2/expected_results_610.json) and [certification code](reproducibility/certify_reproduction.py) | A candidate results archive and its comparison with the frozen reference. |

The [replication guide](REPLICATION_GUIDE.md#run-the-workflow) gives the supported Windows commands and explains how to resume interrupted runs.

## Outputs

The reference delivery is `longitudinal_2000_results.zip`. Its location, byte size and SHA-256 are in the [replication guide](REPLICATION_GUIDE.md#obtain-the-replication-materials). The eight Parquet tables below are in `02_TABLES_PRINCIPALES/`. The [release asset builder](code_longitudinal/build_professor_release_assets.py#L414-L544) writes their final delivered form.

| Tables in the reference archive | Upstream work in the v2.6 workflow |
| --- | --- |
| `longitudinal_krt_aggregate.parquet` and `longitudinal_krt_commune.parquet` | [KRT consolidation](code_longitudinal/consolidate_current_krt_all_2x2.py) with `initial_only` selection. |
| `longitudinal_r_ei_aggregate.parquet` and `longitudinal_r_ei_commune.parquet` | [R King EI consolidation](code_longitudinal/consolidate_r_ei_all_2x2.py). |
| `longitudinal_nls.parquet` | [Baseline NLS](code_longitudinal/run_longitudinal_production.py) and [RxC consolidation](code_longitudinal/consolidate_rxc_panel_extension_v11.py). |
| `longitudinal_nls_covariates.parquet` and `longitudinal_nls_covariate_coefficients.parquet` | [Covariate NLS](code_longitudinal/run_fast_nls_covariate_specs.py). |
| `longitudinal_contrasts_krt_r_nls.parquet` | The asset builder combines the consolidated KRT, R King EI, and NLS tables. |

- `03_FIGURES/` includes trajectories, sensitivities, and 480 full density figures. The [asset builder](code_longitudinal/build_professor_release_assets.py) produces the analysis figures, and the [R density renderer](r_replication/generate_all_pair_density_figures.R) produces the full density figures.
- `01_RAPPORT/` contains the HTML/PDF report and the density atlas. The v2.6 workflow builds the [density atlas](code_longitudinal/build_density_report_atlas.py), assembles the [report HTML](code_longitudinal/repair_portable_report_from_template.py), and renders that HTML as PDF.
- `04_PANEL_ET_HARMONISATION/` and `05_DIAGNOSTICS/` contain the delivered panel, harmonisation records, coverage and model diagnostics. The [expected output inventory](reproducibility/contract_v2/expected_results_610.json) lists the 610 files checked by v2.6.

## Execution evidence

- **Traceable to the archived results.** The [KRT replay contract](reproducibility/contract_v2/krt_replay_240.json) records 240 selected run IDs and arguments tied to the reference archive. The [R replay contract](reproducibility/contract_v2/r_replay_240.json) records the historical seeds and their source table. The results ZIP includes `06_DOCUMENTATION/REPRODUCE.md` and `06_DOCUMENTATION/DELIVERY_MANIFEST.json` for documented commands and shipped file hashes.
- **Called by the v2.6 replication workflow.** The code map above comes from the dispatcher and the modules it calls. The archived results ZIP lacks a complete execution transcript. The [release metadata](reproducibility/contract_v2/V26_PACKAGE_METADATA.json) records that a complete independent 610-output rerun after the final fix remains uncertified.

The layout of this guide follows the [World Bank DIME data workflow](https://worldbank.github.io/dime-data-handbook/analysis.html) and the [World Bank's guidance on organizing replication packages](https://worldbank.github.io/wb-reproducible-research-repository/reproducibility_FAQs.html#how-should-i-organize-my-package).
