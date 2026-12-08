import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

namespace VerifiedCenteredClipFL.WorkerMomentumVarianceContraction

/-- Stationary variance of an EMA with gain `a` is a fixed point of one noisy update. -/
theorem ema_stationary_variance_fixed_point (a s : ℝ) (h : 2 - a ≠ 0) :
    a ^ 2 * s + (1 - a) ^ 2 * ((a * s) / (2 - a)) = (a * s) / (2 - a) := by
  field_simp [h]
  ring

/-- For gain in `(0, 1)` the stationary EMA variance is strictly below the raw step variance. -/
theorem ema_variance_strictly_smaller_than_raw_step_variance (a s : ℝ)
    (ha0 : 0 < a) (ha1 : a < 1) (hs : 0 < s) :
    (a * s) / (2 - a) < s := by
  have hden : 0 < 2 - a := by nlinarith [ha0, ha1]
  have hmul : a * s < s * (2 - a) := by nlinarith [ha0, ha1, hs]
  exact (div_lt_iff₀ hden).mpr hmul

/-- The stationary contraction factor of an EMA with gain in `(0, 1)` is strictly below one. -/
lemma ema_contraction_factor_lt_one (a : ℝ) (ha0 : 0 < a) (ha1 : a < 1) :
    a / (2 - a) < 1 := by
  have hden : 0 < 2 - a := by nlinarith [ha0, ha1]
  have hmul : a < 1 * (2 - a) := by nlinarith [ha0, ha1]
  exact (div_lt_iff₀ hden).mpr hmul

end VerifiedCenteredClipFL.WorkerMomentumVarianceContraction
