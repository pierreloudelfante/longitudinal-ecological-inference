# R requirements

Install **R 4.6.0** on Windows. The portable kit supplies the pinned package library in `.cache/R/library`. The main script uses that library and checks it before estimation. Use `-RscriptExe` to identify the R executable if needed.

| Package | Version | Use |
| --- | --- | --- |
| `ei` | 1.3.3 | King ecological inference |
| `eiPack` | 0.2.2 | Estimation dependencies and environment checks |
| `jsonlite` | 2.0.0 | JSON metadata |
| `digest` | 0.6.39 | SHA-256 checks |
| `data.table` | 1.18.4 | Data handling |
| `MASS` | 7.3-65 | Density plots |
| `coda` | 0.19-4.1 | MCMC diagnostics |

The [R library manifest](reproducibility/r-runtime-library-manifest.json) lists all 33 packages. See the [replication guide](REPLICATION_GUIDE.md) for setup.
