import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace VerifiedCenteredClipFL.SmallRadiusExactMeanRecovery

/-- A deviation at most `tau` is unchanged by the upper clip. -/
lemma min_tau_id_of_le (tau d : ℝ) (h : d ≤ tau) : min tau d = d :=
  min_eq_right h

/-- A deviation at least `-tau` is unchanged by the lower clip. -/
lemma max_neg_tau_id_of_ge (tau d : ℝ) (h : -tau ≤ d) : max (-tau) d = d :=
  max_eq_right h

/-- Inside the clip radius, centered clipping of two scalars recovers their exact mean. -/
theorem centered_clip_recovers_exact_mean_when_within_radius
    (v x1 x2 tau : ℝ)
    (h1lo : -tau ≤ x1 - v) (h1hi : x1 - v ≤ tau)
    (h2lo : -tau ≤ x2 - v) (h2hi : x2 - v ≤ tau) :
    v + (max (-tau) (min tau (x1 - v)) + max (-tau) (min tau (x2 - v))) / 2
      = (x1 + x2) / 2 := by
  rw [min_eq_right h1hi, max_eq_right h1lo, min_eq_right h2hi, max_eq_right h2lo]
  ring

end VerifiedCenteredClipFL.SmallRadiusExactMeanRecovery
