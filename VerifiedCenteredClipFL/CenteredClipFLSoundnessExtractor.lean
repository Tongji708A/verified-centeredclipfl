import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.NormNum

namespace VerifiedCenteredClipFL.CenteredClipFLSoundnessExtractor

/-- Origin-centered clipping of a clean signal `10` yields `1`, which is not `10`.
Centered at `v = 10`, the same signal is unchanged. -/
theorem origin_clipping_shrinks_clean_signal_ten_down_to_one :
    (max (-1 : ℚ) (min 1 10) = 1 ∧ (1 : ℚ) ≠ 10) ∧
      10 + max (-1 : ℚ) (min 1 (10 - 10)) = 10 := by
  norm_num

/-- Centered at `v = 10`, the clean signal is left unchanged by a unit clip. -/
theorem centered_at_ten_preserves_clean_signal :
    10 + max (-1 : ℚ) (min 1 (10 - 10)) = 10 := by
  norm_num

/-- EMA noise variance factor at step size `a = 1/10` is `a / (2 - a) = 1/19`. -/
theorem alpha_one_tenth_shrinks_noise_variance_nineteen_fold :
    ((1 / 10 : ℚ) / (2 - 1 / 10)) = 1 / 19 := by
  norm_num

end VerifiedCenteredClipFL.CenteredClipFLSoundnessExtractor
