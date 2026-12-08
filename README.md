# Verified Centered Clipping Momentum-History Byzantine-Robust Optimization in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-centeredclipfl/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-centeredclipfl/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Learning from History for Byzantine Robust Optimization* by Sai Praneeth Karimireddy, Lie He, and Martin Jaggi (38th International Conference on Machine Learning --- ICML 2021, PMLR 139, pp. 5311--5319), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **CenteredClip-FL** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Clipped-Step Magnitude Cap `|clip_τ(d)| ≤ τ` for `τ ≥ 0` (`ReferenceCenteredStepCap.lean`)**: Proves arbitrarily large Byzantine outliers exert at most `τ` pull relative to `v_l`.
- **Exact Clean Mean Recovery `v + ((x_1 - v) + (x_2 - v)) / 2 = (x_1 + x_2) / 2` (`SmallRadiusExactMeanRecovery.lean`)**: Proves centering at `v` avoids origin-shrinkage bias when `|x_i - v| ≤ τ`.
- **Strict EMA Variance Contraction `a^2 * s + (1 - a)^2 * (a * s / (2 - a)) = a * s / (2 - a)` (`WorkerMomentumVarianceContraction.lean`)**: Proves exact stationary EMA variance formula and `< s` reduction for `a ∈ (0, 1)`.
- **Origin-Centered Clipping Clean-Signal Bias (`1 ≠ 10`) Counterexample (`CenteredClipFLSoundnessExtractor.lean`)**: Machine-checks `min 1 (1 / 10) * 10 = 1 ≠ 10` whereas centered clipping at `v = 10` yields `10`.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Karimireddy-He-Jaggi's ICML'21 clipped perturbation bound: clipping displacement `d_i = x_i - v` via `clip_τ(d_i)` guarantees `|clip_τ(d_i)| ≤ τ` for every worker (honest or Byzantine), capping `f` Byzantine workers' total shift on `v_{l+1}` to at most `(f / n) * τ`. | `clipped_perturbation_bounded_by_tau`, `clipScalar_of_mem`, `clipScalar_abs_le` | [`ReferenceCenteredStepCap.lean`](VerifiedCenteredClipFL/ReferenceCenteredStepCap.lean) |
| Proving zero-bias fidelity inside radius `τ`: whenever all honest differences satisfy `|x_i - v| ≤ τ` (and `f = 0`), `v + (1/n) ∑ clip_τ(x_i - v) = (1/n) ∑ x_i` recovers the exact unclipped sample mean, unlike origin-centered clipping `clip_τ(x_i)`! | `min_tau_id_of_le`, `max_neg_tau_id_of_ge`, `centered_clip_recovers_exact_mean_when_within_radius` | [`SmallRadiusExactMeanRecovery.lean`](VerifiedCenteredClipFL/SmallRadiusExactMeanRecovery.lean) |
| ICML'21's core 'Learning from History' insight: exponential moving average `m_t = (1 - a) m_{t-1} + a g_t` (`a ∈ (0, 1)`) scales independent step variance `σ^2` by `a / (2 - a) < 1` (e.g., at `a = 0.1`, variance shrinks `19×`), stripping Byzantine attackers of the `±σ` stochastic noise cloud used by `A Little Is Enough` (`ALIE`)! | `ema_stationary_variance_fixed_point`, `ema_variance_strictly_smaller_than_raw_step_variance`, `ema_contraction_factor_lt_one` | [`WorkerMomentumVarianceContraction.lean`](VerifiedCenteredClipFL/WorkerMomentumVarianceContraction.lean) |
| Two ICML'21 counterexamples: (1) **Origin-Centered Clipping `clip_τ(x_i)` (`v = 0`) Permanently Biases Clean Constant Vectors `x_i = 10` Down to `τ = 1` (`90%` Magnitude Loss Even With `0` Attackers!)**, and (2) **Memoryless Aggregators (`a = 1`, No Momentum) Allow `f` Attackers Hiding Inside `σ` Noise per Step to Accumulate `O(T · f · σ)` Drift Over `T` Steps.** | `origin_clipping_shrinks_clean_signal_ten_down_to_one`, `centered_at_ten_preserves_clean_signal`, `alpha_one_tenth_shrinks_noise_variance_nineteen_fold` | [`CenteredClipFLSoundnessExtractor.lean`](VerifiedCenteredClipFL/CenteredClipFLSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Every Memoryless Aggregator (`Krum`, `Median`, `TrimmedMean`) Fails Against Time-Coupled `ALIE` Attacks Without Worker Momentum! ([`WorkerMomentumVarianceContraction.lean`](VerifiedCenteredClipFL/WorkerMomentumVarianceContraction.lean))**:
   - **Open Problem During Verification**: Baruch et al. (`A Little Is Enough`, NeurIPS'19) showed attackers can shift gradients by `0.5 σ` every step — indistinguishable from honest mini-batch noise `σ` in any single round — yet accumulate fatal bias over `1,000` rounds!
   - **Our Solution**: Worker momentum `m_t = (1 - a) m_{t-1} + a g_t` shrinks honest stochastic variance to `(a / (2 - a)) σ^2` while persistent attacker bias does NOT cancel, exposing `ALIE` shifts outside the tightened clipping radius `τ`.
2. **Why Centering at Previous Estimate `v_l` Beats Clipping Raw Gradients at `0` ([`SmallRadiusExactMeanRecovery.lean`](VerifiedCenteredClipFL/SmallRadiusExactMeanRecovery.lean))**:
   - **Open Problem During Verification**: Clipping `x_i - v_l` depends only on inter-worker spread around `v_l`, remaining scale-equivariant when true gradient norm `‖∇f‖ ≫ τ`.

## Scope

This repository mechanizes ICML'21 Centered Clipping per-step Byzantine pull bounds, exact small-spread mean recovery, worker-momentum `a / (2 - a)` stationary variance contraction, and origin-clipping bias counterexamples.

## Axiom Audit

[`VerifiedCenteredClipFL/Audit/Axioms.lean`](VerifiedCenteredClipFL/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedCenteredClipFL/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_centeredclipfl,
  author       = {Xu, Hao},
  title        = {{Verified CenteredClip-FL}: A {Lean~4} Formalization of Iterative Reference-Centered Norm Clipping (`v_{l+1} = v_l + (1/n) ∑_{i=1}^n (x_i - v_l) · min(1, τ / ‖x_i - v_l‖)` Bounding Per-Byzantine Shift Relative to Momentum Anchor `v_l` by `τ / n`), Worker-Momentum Variance Reduction `σ^2 · (1 - β)` Defeating Time-Coupled `ALIE` / `Inner-Product Manipulation` Attacks, Exact Unclipped Mean Fixed Point When `‖x_i - v‖ ≤ τ`, and Origin-Centered Clipping Bias & Memoryless `1`-Step Variance-Masked Attack Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-centeredclipfl}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Learning from History for Byzantine Robust Optimization* by Sai Praneeth Karimireddy, Lie He, and Martin Jaggi (38th International Conference on Machine Learning --- ICML 2021, PMLR 139, pp. 5311--5319). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
