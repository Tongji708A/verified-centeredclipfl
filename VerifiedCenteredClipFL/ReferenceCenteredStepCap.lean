import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith

namespace VerifiedCenteredClipFL.ReferenceCenteredStepCap

/-- One-dimensional centered clip of a scalar perturbation `d` at radius `tau`. -/
def clipScalar (tau d : ℝ) : ℝ := max (-tau) (min tau d)

/-- Karimireddy–He–Jaggi (ICML 2021): a clipped perturbation stays inside `[-tau, tau]`. -/
theorem clipped_perturbation_bounded_by_tau (tau d : ℝ) (h : 0 ≤ tau) :
    -tau ≤ clipScalar tau d ∧ clipScalar tau d ≤ tau := by
  unfold clipScalar
  constructor
  · exact le_max_left (-tau) (min tau d)
  · apply max_le
    · linarith
    · exact min_le_left tau d

/-- A scalar already inside the clip window is left unchanged. -/
theorem clipScalar_of_mem (tau d : ℝ) (hlo : -tau ≤ d) (hhi : d ≤ tau) :
    clipScalar tau d = d := by
  unfold clipScalar
  rw [min_eq_right hhi, max_eq_right hlo]

/-- Absolute value of a clipped perturbation is at most the clip radius. -/
theorem clipScalar_abs_le (tau d : ℝ) (h : 0 ≤ tau) :
    |clipScalar tau d| ≤ tau :=
  abs_le.mpr (clipped_perturbation_bounded_by_tau tau d h)

end VerifiedCenteredClipFL.ReferenceCenteredStepCap
