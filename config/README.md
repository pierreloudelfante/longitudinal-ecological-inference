# Configuration

[Run settings](run_settings.json) define the panel size and seed, balance and diagnostic thresholds, resource limits, estimator settings, and pilot scenarios. Probabilities and fractions use the 0–1 scale. Time limits are set in hours and converted to seconds by the code. The [study registry](../code/python/preparation/spec_registry.py) defines the elections and scenarios.

The production defaults are four chains, 1,000 draws, 1,000 tuning iterations, and `target_accept=0.99`. A change in settings creates a new run key. Use the pinned settings when comparing with the archived results.

The [baseline settings](baseline.json) define the initial H0A and H1 tables at stage 5. The [recorded KRT settings](../replication/reference/krt_settings.json) and [R seeds](../replication/reference/king_ei_seeds.json) specify the actual values for each pair in the replication plan.
