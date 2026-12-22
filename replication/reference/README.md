# Reference files

These files record what the study used and what a replication should produce. The [workflow](../workflow/pipeline.py) reads them automatically in the portable kit.

| Question | Reference |
| --- | --- |
| Where do the inputs come from? | [31 source archives](source_archives.csv) and [download checksums](source_archives.json) |
| Which municipalities enter the panel? | [Selected IDs](panel_ids.json) and [reference panel](panel.csv) |
| Which models enter the analysis? | [Study scope](scope.json), [KRT plan](krt_plan.csv) and [RxC eligibility](rxc_eligibility.csv) |
| Which parameters were recorded? | [KRT settings and run IDs](krt_settings.json) and [R seeds](king_ei_seeds.json) |
| What does the workflow verify? | [610 expected files](expected_results.json), [comparison rules](comparison_rules.json) and [verification status](verification_status.json) |

## Source provenance

The portable v2.6 kit was frozen on 8 October 2026. Its historical base revision was `5b243c6b3b63f8cc4102182a65f9e88e714e1370` in `ARE/part2/longitudinal_2022`. The [replication guide](../../REPLICATION_GUIDE.md#obtain-the-replication-materials) identifies the two ZIP archives by checksum.

The [path list](source_paths.csv) matches public source and reference filenames to the names used in the kit. For example, `code/python/estimation/nls.py` corresponds to `code_longitudinal/nls.py`. Public copies include explanatory comments. For byte comparisons use the [original inventory](original_package_files.json), [kit file checksums](kit_files.csv) and [critical R versions](critical_r_versions.json) with the original files.

- [Previous GitHub layout](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/d275642de156f8548a9bfefeff4fddcdd55b3b00) preserves the source tree immediately before the reorganisation.
- [Frozen v2.6 source](https://github.com/pierreloudelfante/longitudinal-ecological-inference/tree/62d8c03e318b794e8dc044c979fc240cc57df2c7) includes the historical scripts, [source notes](https://github.com/pierreloudelfante/longitudinal-ecological-inference/blob/62d8c03e318b794e8dc044c979fc240cc57df2c7/PROVENANCE_SOURCE.md) and [audit notes](https://github.com/pierreloudelfante/longitudinal-ecological-inference/blob/62d8c03e318b794e8dc044c979fc240cc57df2c7/reproducibility/AUDIT_CORRECTIONS_V2.md).
