# Configuration

[Run settings](run_settings.json) define the panel size and seed, balance and diagnostic thresholds, resource limits, estimator settings, and pilot scenarios. Probabilities and fractions use the 0–1 scale. Time limits are set in hours and converted to seconds by the code. The [study registry](../code_longitudinal/spec_registry.py) defines the elections and scenarios.

The production defaults are four chains, 1,000 draws, 1,000 tuning iterations, and `target_accept=0.99`. A change in settings creates a new run key. Use the pinned settings when comparing with the archived results.
