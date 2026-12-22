"""Pipeline longitudinal d'inference ecologique Cagé-Piketty, 1962-2022."""

# Re-export the registries so every pipeline stage uses the same declared study design.
from .spec_registry import ELECTIONS, SCENARIOS

__all__ = ["ELECTIONS", "SCENARIOS"]
