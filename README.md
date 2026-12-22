# Longitudinal Ecological Inference in France

This study estimates group-level voting behaviour from aggregate results for 26 French elections (1962–2022) on a fixed panel of 2,000 municipalities. It compares the King–Rosen–Tanner model in Python, King’s ecological inference model in R and nonlinear least squares.

**[Research pipeline](PIPELINE.md)** · [Source data](data/README.md) → [17 stages](PIPELINE.md#code) → [Tables and figures](PIPELINE.md#outputs)

| Research task | Where to start |
| --- | --- |
| Read the findings | [Study report (PDF)](outputs/report/study.pdf) · [Slides (PowerPoint)](outputs/presentation/slides.pptx) |
| Find a script | [Script index](code/README.md) · [Python](code/python) · [R](code/r) |
| Inspect the study design | [Elections and scenarios](code/python/preparation/spec_registry.py) · [Settings](config/README.md) |
| Reproduce the results | [Replication guide](REPLICATION_GUIDE.md) · [How the launcher works](replication/README.md#how-the-launcher-works) · [Run commands](REPLICATION_GUIDE.md#run-the-workflow) |
| Check the evidence | [Reference files](replication/reference/README.md) · [Tests](tests/README.md) · [Verification status](REPLICATION_GUIDE.md#verification-status) |

For replication, use [run.ps1](run.ps1) with the separate **portable v2.6 kit**. GitHub groups the source files by task. The kit keeps their original paths and software environment. A full independent rerun of all 610 outputs after the final fix remains uncertified.

[Previous layout](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/archive/before-reorganization) · [Frozen v2.6 source](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/archive/v2.6-replication) · [All branches](https://github.com/pierreloudelfante/longitudinal-ecological-inference/branches)

Pierre-Lou Delfante · Source data retain their providers’ terms. The repository has no open-source software licence.
