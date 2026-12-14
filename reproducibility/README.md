# Verification

Use the [replication guide](../REPLICATION_GUIDE.md) and the complete portable v2.6 kit. The [workflow](replication_complete.py) builds the panel, fits the models, creates the results ZIP, and compares it with the reference ZIP.

| Reference | Contents |
| --- | --- |
| [Input manifest](contract_v2/raw_sources_31.json) | 31 source archives and their checksums |
| [Expected outputs](contract_v2/expected_results_610.json) | 610 files and table requirements |
| [Comparison rules](contract_v2/certification_policy_v1.json) | Exact matches and numerical tolerances |
| [Verification status](contract_v2/V26_PACKAGE_METADATA.json) | Checks completed for v2.6 |

## Technical checks

The [script index](../code_longitudinal/README.md#setup-and-execution) explains the setup and recovery tools. The [test index](../tests/README.md) lists the checks for each part of the workflow.

Run these commands from the complete kit after setting up the pinned environment.

```powershell
python -m reproducibility.replication_complete plan
python -m reproducibility.replication_complete integrity
python -m unittest discover -s reproducibility/tests_v2 -v
python -m pytest -q tests/test_nls.py
```

The orchestration tests use substitutes for expensive estimators. The NLS tests use synthetic data. Use the following command to compare an existing results ZIP with the reference archive.

```powershell
python -m reproducibility.replication_complete certify --reference-results .\longitudinal_2000_results.zip --candidate-results .\deliverables\longitudinal_2000_results_recalcules.zip
```

A complete independent rerun of all 610 outputs remains uncertified. See the archived [verification notes](https://github.com/pierreloudelfante/longitudinal-ecological-inference/blob/62d8c03e318b794e8dc044c979fc240cc57df2c7/reproducibility/CERTIFICATION_SCIENTIFIQUE_V2_2.md) and [audit notes](https://github.com/pierreloudelfante/longitudinal-ecological-inference/blob/62d8c03e318b794e8dc044c979fc240cc57df2c7/reproducibility/AUDIT_CORRECTIONS_V2.md) for technical history.
