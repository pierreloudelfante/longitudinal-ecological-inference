# Replication guide

## Obtain the replication materials

Obtain both v2.6 ZIP files from the Dropbox delivery under `Part2/00_CURRENT`. Use a fresh extraction of the portable kit in a local folder with write access. Keep the reference results ZIP next to the main script.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `longitudinal_2000_reproduction_complete_PORTABLE_CERTIFICATION.zip` | 31,008,043 | `37948ed0862d63c206481bb61aa68234717644b4512ef2629fdf5ccc9caf65fc` |
| `longitudinal_2000_results.zip` | 143,246,075 | `a5c0978e822e2276c7607764cfa74dd6ece8f135f2af1d290a8a880202cd5b79` |

Use the portable ZIP for execution. It includes the Windows R package library and the original file layout. [Source provenance](SOURCE_PROVENANCE.md)

## Requirements

- Windows x86-64, Python **3.12.10** with `py.exe` and `pip`, and R **4.6.0**.
- Edge or Chrome for PDF output. Internet access to PyPI for initial Python setup.
- 16 GB RAM, with at least 5 GiB available, and 50 GiB of free disk space.

The main script creates a local Python environment from the [Python dependency list](reproducibility/requirements-python312.lock.txt), with `mistune==3.3.4` for the report. The kit includes the [pinned R package library](R_REQUIREMENTS.md).

## Run the workflow

From the extracted kit, acquire the 31 source archives, check the setup, and then run all 17 stages. Wait for the setup check to succeed before starting step 3. Run one command at a time in each extraction.

```powershell
# 1. Acquire and verify the source archives
powershell -ExecutionPolicy Bypass -File .\TELECHARGER_DONNEES_BRUTES.ps1

# 2. Check the setup without estimation
powershell -ExecutionPolicy Bypass -File .\REPRODUIRE_TOUT.ps1 -PreflightSeulement -ExigerRessourcesRecommandees -MinimumFreeDiskGB 50 -MinimumAvailableMemoryGB 5

# 3. Run all stages and compare results
powershell -ExecutionPolicy Bypass -File .\REPRODUIRE_TOUT.ps1 -ExigerRessourcesRecommandees -MinimumFreeDiskGB 50 -MinimumAvailableMemoryGB 5
```

The [data availability notes](PIPELINE.md#data) list the sources. Keep the archive ZIPs compressed. For data elsewhere, add `-DossierDonneesBrutes "D:\Data\Cage_Piketty"` to steps 2 and 3. Use `-RscriptExe` to set the R executable if needed.

## Outputs and recovery

| Item | Location |
| --- | --- |
| New results ZIP | `deliverables/longitudinal_2000_results_recalcules.zip` |
| Comparison report | `deliverables/longitudinal_2000_results_recalcules.certification.json` |
| Run progress | `.runtime/replication_v2/state.json` |
| Failure summary | `JOURNAUX_REPRODUCTION/DERNIER_ECHEC.txt` and its JSON companion |

The [outputs map](PIPELINE.md#outputs) links results to the producing code. To resume an interrupted run, use the same command, extraction, and inputs after the previous processes have stopped. If the failure summary calls for a retry, fix the cause and use the command it records. Start from a fresh extraction if the code or inputs change. [Detailed v2.6 instructions](https://github.com/pierreloudelfante/longitudinal-ecological-inference/blob/62d8c03e318b794e8dc044c979fc240cc57df2c7/COMMENCER_ICI.md)

## Verification status

The [comparison rules](reproducibility/contract_v2/certification_policy_v1.json) distinguish exact file matches from numerical agreement within preset tolerances. Completed checks cover file integrity, tests, a clean-environment setup check, and limited model reruns. A complete independent rerun of all 610 outputs after the final fix remains uncertified. [Release evidence](reproducibility/contract_v2/V26_PACKAGE_METADATA.json)

## Developer checks

Run tests that check the complete file inventory from the full v2.6 kit. The orchestration tests use substitutes for expensive estimators. The NLS tests use synthetic data. [Test instructions](reproducibility/README.md)
