import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.NormNum

namespace VerifiedFedDyn.FedDynSoundnessExtractor

/-- At the shared optimum `θ* = 0`, the local gradients `∇L_1 = -4` and `∇L_2 = +4` cancel. -/
lemma global_gradient_of_two_quadratics_cancels :
    (-4 : ℚ) + 4 = 0 := by
  norm_num

/-- Static FedProx adds only the proximal term `μ (θ - θ*)`. At `θ = θ* = 0` that term is zero, so a nonzero local gradient remains. -/
lemma fedprox_stationarity_fails_when_local_gradient_is_nonzero :
    (-4 : ℚ) + 1 * (0 - 0) ≠ 0 := by
  norm_num

/-- FedDyn subtracts the stored local gradient, so the corrected stationarity residual is exactly zero at `θ*`. -/
lemma feddyn_corrected_stationarity_holds_at_global_optimum :
    (-4 : ℚ) - (-4) + 1 * (0 - 0) = 0 := by
  norm_num

/-- ICLR 2021 counterexample: static FedProx drifts at a global optimum when a local gradient is nonzero, while FedDyn holds exactly. -/
theorem fedprox_drifts_away_from_global_optimum_while_feddyn_holds_exact :
    ((-4 : ℚ) + 4 = 0) ∧ ((-4 : ℚ) + 1 * (0 - 0) ≠ 0) ∧
      ((-4 : ℚ) - (-4) + 1 * (0 - 0) = 0) := by
  norm_num

end VerifiedFedDyn.FedDynSoundnessExtractor
