# Script index

[Research pipeline](../PIPELINE.md#code) · [Replication guide](../REPLICATION_GUIDE.md) · [Test index](../tests/README.md)

To follow the analysis, start with [panel selection](#panel-and-model-inputs), [estimation](#estimation) or [tables and figures](#reporting). To run it, use the complete portable v2.6 kit. The [v2.6 archive](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/archive/v2.6-replication) preserves earlier scripts and original paths.

The **40 Python modules** in this folder have three roles.

- **Direct (21)** — The [workflow function](../reproducibility/replication_complete.py#L945-L1094) names these modules in an import or command.
- **Support (17)** — Other modules or estimation workers call or import them. These include the estimators themselves.
- **Optional (2)** — These run separate [checks](#optional-checks) outside the 17 stages.

The index also covers R, PowerShell and replication tools in other folders. See [execution evidence](../PIPELINE.md#execution-evidence) for what can be traced to the original run.

## Setup and execution

Use the [replication guide](../REPLICATION_GUIDE.md#run-the-workflow) for the commands. Download the data once, then use the main script for setup checks and replication.

| File | Role | What it does |
| --- | --- | --- |
| [`TELECHARGER_DONNEES_BRUTES.ps1`](../TELECHARGER_DONNEES_BRUTES.ps1) | Download | Downloads the 31 source archives and checks each file’s size and SHA-256 hash. |
| [`REPRODUIRE_TOUT.ps1`](../REPRODUIRE_TOUT.ps1) | Main script | Sets up Python and starts the requested checks or the replication run. |
| [`replication_complete.py`](../reproducibility/replication_complete.py) | Workflow | Checks the environment, runs the 17 stages in order and records progress for resuming. |
| [`replication_scope.py`](../reproducibility/replication_scope.py) | Selection | Lists the election–scenario pairs for the full run or the shorter check. |
| [`check_r_environment_v2.R`](../reproducibility/check_r_environment_v2.R) | Setup | Checks the R version, package versions and required libraries before estimation. |
| [`estimation_process.py`](../reproducibility/estimation_process.py) | Monitoring | Starts each estimation process, enforces time limits and stops remaining child processes. |
| [`estimation_recovery.py`](../reproducibility/estimation_recovery.py) | Recovery | Records attempts by model and decides which failed fits can be retried. |
| [`failure_report.py`](../reproducibility/failure_report.py) | Recovery | Writes the cause of a failure and the command to resume the run. |

## Panel and model inputs

**Stages 1–2.** Start with the election rules, then follow how the study selects the same 2,000 municipalities across elections. Each eligible election and scenario forms one pair.

| File | Role | What it does |
| --- | --- | --- |
| [`spec_registry.py`](spec_registry.py) | Direct | Defines elections, social groups, voting outcomes and which scenarios apply in each year. |
| [`data_io.py`](data_io.py) | Support | Reads the source ZIPs, reconciles municipal identifiers and avoids counting cities and their districts twice. |
| [`audit_longitudinal.py`](audit_longitudinal.py) | Support | Records whether each municipality appears in each election and why it may be excluded. |
| [`build_panel.py`](build_panel.py) | Support | Supplies the sampling settings through `load_settings()`. |
| [`balance_checks.py`](balance_checks.py) | Support | Compares sample characteristics with the sampling pool and the 2022 reference population. |
| [`build_longitudinal_panel.py`](build_longitudinal_panel.py) | Direct | Selects the first draw that meets the balance criteria and flags the 2,000 municipalities used for analysis. |
| [`prepare_inputs.py`](prepare_inputs.py) | Direct | Turns the panel and source totals into group counts, group shares and electoral outcomes for each pair. |

## Estimation

**Stages 3–4.** A batch groups several fits. For nonlinear least squares (NLS), the first file schedules the pairs, the second fits one pair and the third defines the model.

| File | Role | What it does |
| --- | --- | --- |
| [`run_longitudinal_production.py`](run_longitudinal_production.py) | Direct | Schedules the first 270 NLS fits and checks which completed fits can be reused. |
| [`run_nls_batch.py`](run_nls_batch.py) | Support | Reads one pair’s inputs, calls the NLS estimator and saves estimates and diagnostics. |
| [`nls.py`](nls.py) | Support | Minimises squared differences between observed and predicted vote shares and computes standard errors. |
| [`run_2x2_batch.py`](run_2x2_batch.py) | Support | Fits one King–Rosen–Tanner (KRT) model and saves posterior draws and municipal estimates. |
| [`identification_v2.py`](identification_v2.py) | Support | Checks how much the observed totals and variation in group shares constrain the estimates. |
| [`diagnostics_v2.py`](diagnostics_v2.py) | Support | Checks convergence, effective sample sizes and sampling problems across posterior draws. |
| [`postprocess_aggregates_v2.py`](postprocess_aggregates_v2.py) | Support | Weights municipalities by each group’s size within each draw before computing uncertainty intervals. |

## Consolidation

**Stages 5–6.** The workflow first assembles the abstention and left-vote scenarios H0A and H1, then adds the remaining two-by-two KRT fits.

| File | Role | What it does |
| --- | --- | --- |
| [`release_scope.py`](release_scope.py) | Direct | Reads the [release settings](../config/releases/v1.0.2.json) that define the initial scenarios and expected counts. |
| [`scoped_finalizer.py`](scoped_finalizer.py) | Direct | Selects completed NLS runs and standardises table columns and municipal labels. |
| [`release_artifacts.py`](release_artifacts.py) | Support | Provides the finaliser with a check that each election and scenario has a single selected fit. |
| [`consolidation_core.py`](consolidation_core.py) | Direct | Combines selected fits into municipal and aggregate KRT tables and an NLS table. |
| [`compare_python_r_ei_all_2x2.py`](compare_python_r_ei_all_2x2.py) | Support | Provides readers for validated Python run records and the H0A and H1 tables. |
| [`consolidate_current_krt_all_2x2.py`](consolidate_current_krt_all_2x2.py) | Direct | Combines the initial results with the other selected fits to cover all 240 KRT pairs. |

## R estimation and comparison

**Stages 7–8.** King’s ecological inference (EI) model in R uses the same 240 pairs as Python KRT.

| File | Role | What it does |
| --- | --- | --- |
| [`run_r_ei_all_2x2.py`](run_r_ei_all_2x2.py) | Direct | Matches each pair to its recorded random seed, calls R and checks saved results before reuse. |
| [`run_king_ei_replication.R`](../r_replication/run_king_ei_replication.R) | R script | Fits King’s EI model for one pair and saves municipal and aggregate estimates. |
| [`consolidate_r_ei_all_2x2.py`](consolidate_r_ei_all_2x2.py) | Direct | Combines validated R fits into municipal and aggregate tables. |
| [`compare_python_r_ei_full_240.py`](compare_python_r_ei_full_240.py) | Direct | Matches pairs and municipalities across Python and R and summarises differences in estimates. |

## NLS extensions and coverage

**Stages 9–11.** The multi-category models (RxC) distinguish three or six social groups and five voting outcomes. The covariate checks use the 240 two-by-two pairs.

| File | Role | What it does |
| --- | --- | --- |
| [`run_rxc_panel_extension_v11.py`](run_rxc_panel_extension_v11.py) | Direct | Checks eligibility and municipal order before fitting 22 additional RxC pairs on the fixed panel. |
| [`consolidate_rxc_panel_extension_v11.py`](consolidate_rxc_panel_extension_v11.py) | Direct | Adds the 22 fits to the first 270 to form the 292-pair NLS table. |
| [`build_current_estimation_coverage.py`](build_current_estimation_coverage.py) | Direct | Counts expected and completed NLS and KRT fits and reports diagnostic status by scenario. |
| [`run_fast_nls_covariate_specs.py`](run_fast_nls_covariate_specs.py) | Direct | Fits four sets of covariates per pair and exports the resulting estimates and coefficients. |

## Reporting

**Stages 12–15.** See the [output map](../PIPELINE.md#outputs) for filenames in the results ZIP.

| File | Role | What it does |
| --- | --- | --- |
| [`build_full240_professor_release.py`](build_full240_professor_release.py) | Direct | Checks and assembles the source tables for KRT, R and NLS. |
| [`build_professor_release_assets.py`](build_professor_release_assets.py) | Direct | Writes the eight main tables, panel records, diagnostics and analysis figures. |
| [`compose_slide_figures.ps1`](../reproducibility/presentation/compose_slide_figures.ps1) | PowerShell | Places legislative and presidential trends side by side for eight scenarios. |
| [`export_density_pair_inputs.py`](export_density_pair_inputs.py) | Direct | Exports municipal estimates and weights by method and pair for plotting in R. |
| [`generate_all_pair_density_figures.R`](../r_replication/generate_all_pair_density_figures.R) | R script | Draws a density plot for each pair and method, giving 480 plots. |
| [`finalize_density_bundle.py`](finalize_density_bundle.py) | Direct | Checks that plots exist, have the expected dimensions and cover all pairs and methods. |
| [`build_density_report_atlas.py`](build_density_report_atlas.py) | Direct | Builds the overview and the full-size viewer for the density plots. |
| [`repair_portable_report_from_template.py`](repair_portable_report_from_template.py) | Direct | Inserts current tables and figures into the HTML template. The workflow then renders the PDF. |

## Verification and packaging

**Stages 16–17.** The workflow checks the inventory and creates the ZIP. The [comparison rules](../reproducibility/contract_v2/certification_policy_v1.json) specify which outputs require exact agreement.

| File | Role | What it does |
| --- | --- | --- |
| [`result_scope.py`](../reproducibility/result_scope.py) | Inventory | Derives expected files and table sizes for the selected pairs from the full inventory. |
| [`certify_reproduction.py`](../reproducibility/certify_reproduction.py) | Comparison | Compares the new ZIP with the reference and reports exact matches and differences under the numerical tolerances. |
| [`render_scope_reference.py`](../reproducibility/render_scope_reference.py) | Short run | Renders comparison figures and reports for a subset of the reference data, separately from new results. |

## Shared Python modules

These files supply common definitions and record how estimates were produced.

| File | Role | What it does |
| --- | --- | --- |
| [`__init__.py`](__init__.py) | Support | Makes the election and scenario lists available when Python loads the analysis package. |
| [`paths.py`](paths.py) | Support | Defines the shared locations for inputs, working files, caches and outputs. |
| [`utils.py`](utils.py) | Support | Standardises identifiers, rounds counts while preserving totals and computes file hashes. |
| [`run_registry.py`](run_registry.py) | Support | Records each run’s inputs, settings, identifier, status and output locations. |
| [`output_schema.py`](output_schema.py) | Support | Defines the columns and their order for estimates, diagnostics and exclusion records. |
| [`__init__.py`](../reproducibility/__init__.py) | Package | Marks the replication tools as a Python package. |

## Optional checks

These checks sit outside the 17 stages. The main workflow performs its own input and plot checks.

| File | Role | What it does |
| --- | --- | --- |
| [`audit_all_2x2_model_ready.py`](audit_all_2x2_model_ready.py) | Optional | Rechecks municipal order, count totals and agreement between CSV and Parquet files for the 240 pairs. |
| [`build_r_density_cross_validation.py`](build_r_density_cross_validation.py) | Optional | Calls the supplementary R script and checks the size and values of its density grids. |
| [`generate_king_ei_density_figures.R`](../r_replication/generate_king_ei_density_figures.R) | R script | Produces the King EI density plots and grids used in the supplementary check. |

## Other tools

These utilities support earlier commands, environment setup and inspection of the archived materials. They add no stages to the full run.

| File | Role | What it does |
| --- | --- | --- |
| [`reproduce.ps1`](../reproducibility/reproduce.ps1) | Compatibility | Forwards older PowerShell commands to the main script. |
| [`mini_replay_2022.py`](../reproducibility/mini_replay_2022.py) | Compatibility | Routes older short-run requests to the shared workflow. |
| [`repro.py`](../reproducibility/repro.py) | Audit | Records or checks input, code and output inventories and writes the 240-pair plan. |
| [`build_bundle.py`](../reproducibility/build_bundle.py) | Audit | Packages files for a separate audit ZIP. |
| [`restore_r_environment.R`](../reproducibility/restore_r_environment.R) | Setup | Installs the recorded R package versions when rebuilding the library manually. |
| [`restore_report.py`](../reproducibility/restore_report.py) | Archive | Verifies and copies the archived report PDF. |
| [`restore_presentation.py`](../reproducibility/restore_presentation.py) | Archive | Verifies and copies the archived slide deck. |
