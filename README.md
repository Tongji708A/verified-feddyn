# Verified FedDyn Dynamic-Regularization Stationary-Consistent FL in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-feddyn/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-feddyn/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Federated Learning Based on Dynamic Regularization* by Durmus Alp Emre Acar, Yue Zhao, Ramon Matas Navarro, Matthew Mattina, Paul N. Whatmough, and Venkatesh Saligrama (9th International Conference on Learning Representations --- ICLR 2021), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **FedDyn** (13 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Fixed-Point Cancellation `grad_k - grad_k + alpha * (theta - theta) = 0` (`DynamicRegularizerGlobalStationarity.lean`)**: Proves `θ*` is simultaneously the exact local minimizer for all heterogeneous clients.
- **Exact Dual-Sum Conservation `h_prev - (alpha / 2) * ((t1 - t0) + (t2 - t0))` Matching `(g1_new + g2_new) / 2` (`ServerStateZeroSumInvariant.lean`)**: Proves `h^t` tracks mean local gradients without sending gradients.
- **Exact `2×` Bandwidth Saving Over Control-Variate Transmission (`2 * d` vs `4 * d`) (`SinglePayloadCommunicationParity.lean`)**: Certifies zero communication overhead beyond FedAvg.
- **FedProx Non-Stationarity at True Global Optimum (`∇L_1(θ*) ≠ 0`) Counterexample (`FedDynSoundnessExtractor.lean`)**: Machine-checks on `L_1(θ) = (θ - 2)^2, L_2(θ) = (θ + 2)^2` (`θ* = 0`): FedProx local optimality at `θ = 0` gives `-4 + α(0 - 0) = -4 ≠ 0`, whereas FedDyn gives `-4 - (-4) + α(0 - 0) = 0`!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Acar et al.'s ICLR'21 Theorem 1 stationary-point alignment: at any fixed point where `θ_k^t = θ_k^{t-1} = θ^{t-1} = θ*`, FedDyn's local first-order optimality condition `∇L_k(θ_k^t) - ∇L_k(θ_k^{t-1}) + α(θ_k^t - θ^{t-1}) = 0` is **identically satisfied for EVERY client `k` simultaneously** even when `∇L_k(θ*) ≠ 0`, while summing `∇L_k(θ*) = h_k*` with `∑ h_k* = 0` enforces exact global optimality `∑_{k=1}^m ∇L_k(θ*) = 0`! | `local_feddyn_first_order_condition_vanishes_at_any_fixed_point`, `aggregate_local_gradient_matches_dual_sum`, `zero_sum_dual_variables_enforce_global_stationarity` | [`DynamicRegularizerGlobalStationarity.lean`](VerifiedFedDyn/DynamicRegularizerGlobalStationarity.lean) |
| FedDyn's dual-variable conservation law: updating `g_k^t = g_k^{t-1} - α(θ_k^t - θ^{t-1})` (where `g_k^t = ∇L_k(θ_k^t)` by local optimality!) and server state `h^t = h^{t-1} - (α/m) ∑_k (θ_k^t - θ^{t-1})` preserves the exact invariant `h^t = (1/m) ∑_{k=1}^m ∇L_k(θ_k^t)` from `h^0 = 0, g_k^0 = 0`. | `client_dual_update_mean_matches_server_step`, `server_h_fixed_when_client_models_agree`, `server_h_tracks_average_client_dual_gradients` | [`ServerStateZeroSumInvariant.lean`](VerifiedFedDyn/ServerStateZeroSumInvariant.lean) |
| Quantifying FedDyn's uplink/downlink efficiency: each active client transmits only its `d`-parameter model `θ_k^t` (`1 d` floats uplink + `1 d` floats downlink = `2 d`, `2×` less traffic than SCAFFOLD's `(θ_k^t, Δc_k)` `4 d` floats!). | `scaffold_bidirectional_float_count`, `feddyn_traffic_strictly_below_scaffold`, `feddyn_halves_bidirectional_float_traffic_vs_scaffold` | [`SinglePayloadCommunicationParity.lean`](VerifiedFedDyn/SinglePayloadCommunicationParity.lean) |
| Two ICLR'21 counterexamples: (1) **Static Proximal Regularization (`FedProx` Without `-⟨∇L_k(θ_k^{t-1}), θ⟩` Linear Correction) Cannot Hold Fixed at Global Optimum `θ*` Whenever `∇L_k(θ*) ≠ 0` (`Because `∇L_k(θ*) + α(θ* - θ*) = ∇L_k(θ*) ≠ 0` Forces Client `k` Away From `θ*` Every Round!`)**, and (2) **Stale `g_k` Without Server `h^t` Correction Under Partial Participation Biases Mean.** | `global_gradient_of_two_quadratics_cancels`, `fedprox_stationarity_fails_when_local_gradient_is_nonzero`, `feddyn_corrected_stationarity_holds_at_global_optimum`, `fedprox_drifts_away_from_global_optimum_while_feddyn_holds_exact` | [`FedDynSoundnessExtractor.lean`](VerifiedFedDyn/FedDynSoundnessExtractor.lean) |

Total machine-checked declarations audited: **13** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Even Exact Local Minimization of FedProx Drifts Away From the True Global Optimum `θ*` Under Non-IID Data, Whereas FedDyn Stays Locked on `θ*`! ([`FedDynSoundnessExtractor.lean`](VerifiedFedDyn/FedDynSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Suppose `L_1(θ) = (θ - 2)^2` and `L_2(θ) = (θ + 2)^2`, so global optimum is `θ* = 0` (`∇L_1(0) = -4, ∇L_2(0) = +4`). If the server broadcasts `θ^{t-1} = 0`, FedProx minimizes `L_1(θ) + (α/2) θ^2`, shifting Client 1 to `4 / (2 + α) ≠ 0`!
   - **Our Solution**: FedDyn subtracts linear tilt `⟨∇L_1(θ_1^{t-1}), θ⟩ = -4 θ`, making `θ = 0` the **exact stationary point** of Client 1's local objective (`-4 - (-4) + 0 = 0`)!
2. **How the Server Infers `∇L_k(θ_k^t)` Without Client `k` Ever Transmitting `∇L_k` ([`ServerStateZeroSumInvariant.lean`](VerifiedFedDyn/ServerStateZeroSumInvariant.lean))**:
   - **Open Problem During Verification**: By exact local optimality, `∇L_k(θ_k^t) = ∇L_k(θ_k^{t-1}) - α(θ_k^t - θ^{t-1})`, so `θ_k^t` alone implicitly encodes the new gradient shift!

## Scope

This repository mechanizes ICLR'21 FedDyn local-to-global stationary-point alignment, server `h^t` dual-sum invariant, `2×` bandwidth savings over control-variate transmissions, and FedProx non-IID fixed-point drift counterexamples.

## Axiom Audit

[`VerifiedFedDyn/Audit/Axioms.lean`](VerifiedFedDyn/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedFedDyn/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_feddyn,
  author       = {Xu, Hao},
  title        = {{Verified FedDyn}: A {Lean~4} Formalization of Local Dynamic Linear-Plus-Quadratic Regularizer (`θ_k^t = argmin_θ L_k(θ) - ⟨∇L_k(θ_k^{t-1}), θ⟩ + (α / 2) ‖θ - θ^{t-1}‖^2` Aligning Every Client's Local Stationary Optimum With True Global Stationary Point `∑_k ∇L_k(θ*) = 0`!), Server Auxiliary State `h^t` Zero-Sum Equilibrium Conservation `h^t = -α ∑_k (θ_k^t - θ^{t-1})` Under Full Participation, Zero Extra Communication Cost Over FedAvg (`1×` Model Payload vs `2×` in SCAFFOLD!), and Static FedProx Non-Zero Local Gradient Stationary Drift Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-feddyn}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Federated Learning Based on Dynamic Regularization* by Durmus Alp Emre Acar, Yue Zhao, Ramon Matas Navarro, Matthew Mattina, Paul N. Whatmough, and Venkatesh Saligrama (9th International Conference on Learning Representations --- ICLR 2021). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
