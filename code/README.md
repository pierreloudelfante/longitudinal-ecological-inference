# Script index

[Research pipeline](../PIPELINE.md#code) · [Replication guide](../REPLICATION_GUIDE.md) · [Test index](../tests/README.md)

To follow the analysis, start with [panel selection](#panel-and-model-inputs), [estimation](#estimation) or [tables and figures](#reporting). To run it, use the complete portable v2.6 kit. The [v2.6 archive](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/archive/v2.6-replication) preserves earlier scripts and original paths.

The [40 Python modules](python) have three roles.

- **Direct (21)** — The [workflow function](../replication/workflow/pipeline.py#L945-L1094) names these modules in an import or command.
- **Support (17)** — Other modules or estimation workers call or import them. These include the estimators themselves.
- **Optional (2)** — These run separate [checks](#optional-checks) outside the 17 stages.

Files are grouped by task. The [path list](../replication/reference/source_paths.csv) maps the names here to the imports and filenames in the kit. See [execution evidence](../PIPELINE.md#execution-evidence) for what can be traced to the original run.

## Setup and execution

Use the [replication guide](../REPLICATION_GUIDE.md#run-the-workflow) for the commands. Download the data once, then use the main script for setup checks and replication.

| File | Role | What it does |
| --- | --- | --- |
| [`run.ps1`](../run.ps1) | Start here | Checks the original scripts in the extracted kit and calls the requested action. |
| [`download_data.ps1`](../replication/workflow/download_data.ps1) | Download | Downloads the 31 source archives and checks each file’s size and SHA-256 hash. |
| [`run_workflow.ps1`](../replication/workflow/run_workflow.ps1) | Kit script | Sets up Python and starts the requested checks or the replication run. |
| [`pipeline.py`](../replication/workflow/pipeline.py) | Workflow | Checks the environment, runs the 17 stages in order and records progress for resuming. |
| [`select_models.py`](../replication/workflow/select_models.py) | Selection | Lists the election–scenario pairs for the full run or the shorter check. |
| [`check_r_environment.R`](../replication/environment/check_r_environment.R) | Setup | Checks the R version, package versions and required libraries before estimation. |
| [`estimation_process.py`](../replication/workflow/estimation_process.py) | Monitoring | Starts each estimation process, enforces time limits and stops remaining child processes. |
| [`estimation_recovery.py`](../replication/workflow/estimation_recovery.py) | Recovery | Records attempts by model and decides which failed fits can be retried. |
| [`failure_report.py`](../replication/workflow/failure_report.py) | Recovery | Writes the cause of a failure and the command to resume the run. |

## Panel and model inputs

**Stages 1–2.** Start with the election rules, then follow how the study selects the same 2,000 municipalities across elections. Each eligible election and scenario forms one pair.

| File | Role | What it does |
| --- | --- | --- |
| [`spec_registry.py`](python/preparation/spec_registry.py) | Direct | Defines elections, social groups, voting outcomes and which scenarios apply in each year. |
| [`data_io.py`](python/preparation/data_io.py) | Support | Reads the source ZIPs, reconciles municipal identifiers and avoids counting cities and their districts twice. |
| [`audit_longitudinal.py`](python/preparation/audit_longitudinal.py) | Support | Records whether each municipality appears in each election and why it may be excluded. |
| [`build_panel.py`](python/preparation/build_panel.py) | Support | Supplies the sampling settings through `load_settings()`. |
| [`balance_checks.py`](python/preparation/balance_checks.py) | Support | Compares sample characteristics with the sampling pool and the 2022 reference population. |
| [`build_longitudinal_panel.py`](python/preparation/build_longitudinal_panel.py) | Direct | Selects the first draw that meets the balance criteria and flags the 2,000 municipalities used for analysis. |
| [`prepare_inputs.py`](python/preparation/prepare_inputs.py) | Direct | Turns the panel and source totals into group counts, group shares and electoral outcomes for each pair. |

## Estimation

**Stages 3–4.** A batch groups several fits. For nonlinear least squares (NLS), the first file schedules the pairs, the second fits one pair and the third defines the model.

| File | Role | What it does |
| --- | --- | --- |
| [`run_longitudinal_production.py`](python/estimation/run_longitudinal_production.py) | Direct | Schedules the first 270 NLS fits and checks which completed fits can be reused. |
| [`run_nls_batch.py`](python/estimation/run_nls_batch.py) | Support | Reads one pair’s inputs, calls the NLS estimator and saves estimates and diagnostics. |
| [`nls.py`](python/estimation/nls.py) | Support | Minimises squared differences between observed and predicted vote shares and computes standard errors. |
| [`run_2x2_batch.py`](python/estimation/run_2x2_batch.py) | Support | Fits one King–Rosen–Tanner (KRT) model and saves posterior draws and municipal estimates. |
| [`identification.py`](python/estimation/identification.py) | Support | Checks how much the observed totals and variation in group shares constrain the estimates. |
| [`diagnostics.py`](python/estimation/diagnostics.py) | Support | Checks convergence, effective sample sizes and sampling problems across posterior draws. |
| [`postprocess_aggregates.py`](python/estimation/postprocess_aggregates.py) | Support | Weights municipalities by each group’s size within each draw before computing uncertainty intervals. |

## Consolidation

**Stages 5–6.** The workflow first assembles the abstention and left-vote scenarios H0A and H1, then adds the remaining two-by-two KRT fits.

| File | Role | What it does |
| --- | --- | --- |
| [`release_scope.py`](python/consolidation/release_scope.py) | Direct | Reads the [release settings](../config/baseline.json) that define the initial scenarios and expected counts. |
| [`scoped_finalizer.py`](python/consolidation/scoped_finalizer.py) | Direct | Selects completed NLS runs and standardises table columns and municipal labels. |
| [`release_artifacts.py`](python/consolidation/release_artifacts.py) | Support | Provides the finaliser with a check that each election and scenario has a single selected fit. |
| [`consolidation_core.py`](python/consolidation/consolidation_core.py) | Direct | Combines selected fits into municipal and aggregate KRT tables and an NLS table. |
| [`read_krt_comparisons.py`](python/consolidation/read_krt_comparisons.py) | Support | Provides readers for validated Python run records and the H0A and H1 tables. |
| [`consolidate_current_krt_all_2x2.py`](python/consolidation/consolidate_current_krt_all_2x2.py) | Direct | Combines the initial results with the other selected fits to cover all 240 KRT pairs. |

## R estimation and comparison

**Stages 7–8.** King’s ecological inference (EI) model in R uses the same 240 pairs as Python KRT.

| File | Role | What it does |
| --- | --- | --- |
| [`run_king_ei.py`](python/estimation/run_king_ei.py) | Direct | Matches each pair to its recorded random seed, calls R and checks saved results before reuse. |
| [`fit_king_ei.R`](r/fit_king_ei.R) | R script | Fits King’s EI model for one pair and saves municipal and aggregate estimates. |
| [`consolidate_king_ei.py`](python/consolidation/consolidate_king_ei.py) | Direct | Combines validated R fits into municipal and aggregate tables. |
| [`compare_krt_and_king_ei.py`](python/consolidation/compare_krt_and_king_ei.py) | Direct | Matches pairs and municipalities across Python and R and summarises differences in estimates. |

## NLS extensions and coverage

**Stages 9–11.** The multi-category models (RxC) distinguish three or six social groups and five voting outcomes. The covariate checks use the 240 two-by-two pairs.

| File | Role | What it does |
| --- | --- | --- |
| [`run_rxc_panel_extension.py`](python/estimation/run_rxc_panel_extension.py) | Direct | Checks eligibility and municipal order before fitting 22 additional RxC pairs on the fixed panel. |
| [`consolidate_rxc_panel_extension.py`](python/consolidation/consolidate_rxc_panel_extension.py) | Direct | Adds the 22 fits to the first 270 to form the 292-pair NLS table. |
| [`build_current_estimation_coverage.py`](python/consolidation/build_current_estimation_coverage.py) | Direct | Counts expected and completed NLS and KRT fits and reports diagnostic status by scenario. |
| [`run_fast_nls_covariate_specs.py`](python/estimation/run_fast_nls_covariate_specs.py) | Direct | Fits four sets of covariates per pair and exports the resulting estimates and coefficients. |

## Reporting

**Stages 12–15.** See the [output map](../PIPELINE.md#outputs) for filenames in the results ZIP.

| File | Role | What it does |
| --- | --- | --- |
| [`assemble_report_inputs.py`](python/reporting/assemble_report_inputs.py) | Direct | Checks and assembles the source tables for KRT, R and NLS. |
| [`build_tables_and_figures.py`](python/reporting/build_tables_and_figures.py) | Direct | Writes the eight main tables, panel records, diagnostics and analysis figures. |
| [`combine_figures.ps1`](../replication/workflow/combine_figures.ps1) | PowerShell | Places legislative and presidential trends side by side for eight scenarios. |
| [`export_density_pair_inputs.py`](python/reporting/export_density_pair_inputs.py) | Direct | Exports municipal estimates and weights by method and pair for plotting in R. |
| [`plot_densities.R`](r/plot_densities.R) | R script | Draws a density plot for each pair and method, giving 480 plots. |
| [`finalize_density_bundle.py`](python/reporting/finalize_density_bundle.py) | Direct | Checks that plots exist, have the expected dimensions and cover all pairs and methods. |
| [`build_density_report_atlas.py`](python/reporting/build_density_report_atlas.py) | Direct | Builds the overview and the full-size viewer for the density plots. |
| [`render_report.py`](python/reporting/render_report.py) | Direct | Inserts current tables and figures into the HTML template. The workflow then renders the PDF. |

## Verification and packaging

**Stages 16–17.** The workflow checks the inventory and creates the ZIP. The [comparison rules](../replication/reference/comparison_rules.json) specify which outputs require exact agreement.

| File | Role | What it does |
| --- | --- | --- |
| [`expected_outputs.py`](../replication/validation/expected_outputs.py) | Inventory | Derives expected files and table sizes for the selected pairs from the full inventory. |
| [`compare_results.py`](../replication/validation/compare_results.py) | Comparison | Compares the new ZIP with the reference and reports exact matches and differences under the numerical tolerances. |
| [`render_reference.py`](../replication/validation/render_reference.py) | Short run | Renders comparison figures and reports for a subset of the reference data, separately from new results. |

## Shared Python modules

These files supply common definitions and record how estimates were produced.

| File | Role | What it does |
| --- | --- | --- |
| [`__init__.py`](python/shared/__init__.py) | Support | Makes the election and scenario lists available when Python loads the analysis package. |
| [`paths.py`](python/shared/paths.py) | Support | Defines the shared locations for inputs, working files, caches and outputs. |
| [`utils.py`](python/shared/utils.py) | Support | Standardises identifiers, rounds counts while preserving totals and computes file hashes. |
| [`run_registry.py`](python/shared/run_registry.py) | Support | Records each run’s inputs, settings, identifier, status and output locations. |
| [`output_schema.py`](python/shared/output_schema.py) | Support | Defines the columns and their order for estimates, diagnostics and exclusion records. |
| [`__init__.py`](../replication/workflow/__init__.py) | Package | Marks the replication tools as a Python package. |

## Optional checks

These checks sit outside the 17 stages. The main workflow performs its own input and plot checks.

| File | Role | What it does |
| --- | --- | --- |
| [`audit_all_2x2_model_ready.py`](python/checks/audit_all_2x2_model_ready.py) | Optional | Rechecks municipal order, count totals and agreement between CSV and Parquet files for the 240 pairs. |
| [`build_r_density_cross_validation.py`](python/checks/build_r_density_cross_validation.py) | Optional | Calls the supplementary R script and checks the size and values of its density grids. |
| [`check_king_ei_densities.R`](r/check_king_ei_densities.R) | R script | Produces the King EI density plots and grids used in the supplementary check. |

## Test support

The [test index](../tests/README.md) covers the test modules and their shared setup. The [short-run compatibility fixture](../tests/fixtures/short_run_compatibility.py) lets the tests check that older commands use the same workflow. The [previous layout](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/archive/before-reorganization/reproducibility) preserves the older packaging and recovery utilities.
