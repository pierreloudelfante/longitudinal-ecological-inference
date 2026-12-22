# Replication guide

Use [run.ps1](run.ps1) from the GitHub download and point it to the **extracted portable v2.6 kit**. The kit contains the original code, filenames and R library. The [source map](replication/reference/source_paths.csv) shows where each analysis file sits on GitHub.

## Obtain the replication materials

The two ZIP files are distributed separately through Dropbox under `Part2/00_CURRENT`. Access to that delivery is required. Download the GitHub repository as well, or use a local checkout of `main`.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `longitudinal_2000_reproduction_complete_PORTABLE_CERTIFICATION.zip` | 31,008,043 | `37948ed0862d63c206481bb61aa68234717644b4512ef2629fdf5ccc9caf65fc` |
| `longitudinal_2000_results.zip` | 143,246,075 | `a5c0978e822e2276c7607764cfa74dd6ece8f135f2af1d290a8a880202cd5b79` |

Verify the downloads against the hashes above. Extract the portable kit into a fresh, writable local folder. Place `longitudinal_2000_results.zip` beside the original scripts in that folder and leave it compressed. Keep the GitHub checkout separate.

## Requirements

- Windows x86-64, Python **3.12.10** with `py.exe` and `pip`, and R **4.6.0**.
- Edge or Chrome for PDF output. Internet access for the data downloads and initial Python setup.
- 50 GiB of free disk space and at least 15 GiB of physical RAM as reported by Windows. By default, the [memory check](replication/workflow/pipeline.py#L244-L265) requires the greater of 5 GiB or 20% of total RAM plus 1 GiB to be available.

See the [Python and R requirements](replication/environment/README.md) for package versions.

## Run the workflow

Open Windows PowerShell in the **GitHub repository root**. Replace the example path with the folder containing the two original PowerShell scripts. Run each line separately and proceed only after it succeeds.

```powershell
$kit = 'D:\Study\kit'

# Inspect the plan without estimating models
powershell -NoProfile -ExecutionPolicy Bypass -File .\run.ps1 -Kit $kit -Action Plan

# Download and verify the 31 source archives
powershell -NoProfile -ExecutionPolicy Bypass -File .\run.ps1 -Kit $kit -Action Download

# Check the environment, inputs and resources
powershell -NoProfile -ExecutionPolicy Bypass -File .\run.ps1 -Kit $kit -Action Check

# Run the 17 stages and compare results
powershell -NoProfile -ExecutionPolicy Bypass -File .\run.ps1 -Kit $kit -Action Run
```

The default action is `Plan`. Only `Run` estimates models. `Check` may create a local Python environment and install dependencies. See [how the launcher works](replication/README.md#how-the-launcher-works) for each action and its output.

For a separate [data directory](data/README.md), append `-DataPath 'D:\Study\data'` to Download, Check and Run. To specify R, append `-Rscript 'C:\Program Files\R\R-4.6.0\bin\Rscript.exe'` to Check and Run. The original kit also supports its [original commands](https://github.com/pierreloudelfante/longitudinal-ecological-inference/blob/d275642de156f8548a9bfefeff4fddcdd55b3b00/REPLICATION_GUIDE.md#run-the-workflow).

## Outputs and recovery

All locations below are relative to the extracted kit.

| Item | Location |
| --- | --- |
| New results ZIP | `deliverables/longitudinal_2000_results_recalcules.zip` |
| Comparison report | `deliverables/longitudinal_2000_results_recalcules.certification.json` |
| Run progress | `.runtime/replication_v2/state.json` |
| Failure summary | `JOURNAUX_REPRODUCTION/DERNIER_ECHEC.txt` and its JSON companion |

The [outputs map](PIPELINE.md#outputs) links results to the producing code. For an interruption, wait until the previous processes have stopped, then repeat `Run` from the GitHub root with the same extraction and inputs. If the failure summary calls for an explicit retry, fix the cause and run the command it records **from the extracted kit root**. Start from a fresh extraction if the code or inputs change. [Detailed v2.6 instructions](https://github.com/pierreloudelfante/longitudinal-ecological-inference/blob/62d8c03e318b794e8dc044c979fc240cc57df2c7/COMMENCER_ICI.md)

## Verification status

The [comparison rules](replication/reference/comparison_rules.json) distinguish exact file matches from numerical agreement within preset tolerances. Completed checks cover file integrity, tests, a clean-environment setup check, and limited model reruns. A complete independent rerun of all 610 outputs after the final fix remains uncertified. [Release evidence](replication/reference/verification_status.json)

## Developer checks

The [test index](tests/README.md) explains how to check the public sources and which tests need the original kit. The [technical checks](replication/README.md#technical-checks) cover the kit itself.
