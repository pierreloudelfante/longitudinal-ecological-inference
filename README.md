# Longitudinal Ecological Inference in France

This study estimates group-level voting behaviour from aggregate results for **26 French elections (1962–2022)** on a fixed panel of **2,000 municipalities**. It uses Python KRT, R King ecological inference, and nonlinear least squares.

## Start here

| | Where to go |
| --- | --- |
| Data | [Sources and access](PIPELINE.md#data) lists the provider and the exact input manifest. |
| Code | [Pipeline map](PIPELINE.md#code) follows the v2.6 workflow from source archives through the panel, estimation, and reporting. |
| Outputs | [Results map](PIPELINE.md#outputs) links the main tables, figures, and report to their producing code and identifies the reference archive. |
| Replication | [Replication guide](REPLICATION_GUIDE.md) provides the archive names and SHA-256 hashes, software versions, launch commands, and recovery instructions. |

## Source tree

This branch contains a curated view of the analysis code. The [complete v2.6 archive](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/archive/v2.6-replication) retains the original scripts, experimental workflows, and full test suite. Use the portable kit in the replication guide for execution.

## Replication status

The [frozen v2.6 source snapshot](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/62d8c03e318b794e8dc044c979fc240cc57df2c7) accompanies the Windows portable kit and reference results distributed separately. The [evidence notes](PIPELINE.md#execution-evidence) distinguish records tied to the archived results from calls in the current launcher. **A complete independent rerun of all 610 outputs after the final infrastructure fix remains uncertified.**

## Author and source data

Pierre-Lou Delfante. Source data retain their providers' terms. No open-source software licence is currently attached to this repository.
