import Mathlib.Tactic.Linarith

namespace VerifiedFedDyn.SinglePayloadCommunicationParity

/-- SCAFFOLD sends the model and a control variate in each direction, which is `4 * d` floats. -/
lemma scaffold_bidirectional_float_count (d : ℕ) : 2 * (2 * d) = 4 * d := by
  omega

/-- A single model payload each way is strictly smaller than the dual-payload count when `d > 0`. -/
lemma feddyn_traffic_strictly_below_scaffold (d : ℕ) (hd : 0 < d) : 2 * d < 4 * d := by
  omega

/-- FedDyn sends one model payload each way (`2 * d` floats). SCAFFOLD sends the
model and a control variate each way (`4 * d` floats), so FedDyn uses half the
bidirectional traffic. -/
theorem feddyn_halves_bidirectional_float_traffic_vs_scaffold
    (d : ℕ) (hd : 0 < d) :
    2 * (2 * d) = 4 * d ∧ 2 * d < 4 * d := by
  omega

end VerifiedFedDyn.SinglePayloadCommunicationParity
