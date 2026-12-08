import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedFedDyn.ServerStateZeroSumInvariant

/-- The mean of the updated client duals equals the server auxiliary step from the old mean. -/
lemma client_dual_update_mean_matches_server_step
    (g1 g2 alpha t1 t2 t0 : ℝ) :
    ((g1 - alpha * (t1 - t0)) + (g2 - alpha * (t2 - t0))) / 2
      = (g1 + g2) / 2 - (alpha / 2) * ((t1 - t0) + (t2 - t0)) := by
  ring

/-- Identical client models leave the server auxiliary state unchanged. -/
lemma server_h_fixed_when_client_models_agree
    (h alpha t0 : ℝ) :
    h - (alpha / 2) * ((t0 - t0) + (t0 - t0)) = h := by
  ring

/-- Server auxiliary state stays equal to the mean of the client dual gradients after one update. -/
theorem server_h_tracks_average_client_dual_gradients
    (g1 g2 h alpha t1 t2 t0 : ℝ) (hh : h = (g1 + g2) / 2) :
    let g1_new := g1 - alpha * (t1 - t0)
    let g2_new := g2 - alpha * (t2 - t0)
    let h_new := h - (alpha / 2) * ((t1 - t0) + (t2 - t0))
    h_new = (g1_new + g2_new) / 2 := by
  dsimp
  rw [‹h = (g1 + g2) / 2›]
  ring

end VerifiedFedDyn.ServerStateZeroSumInvariant
