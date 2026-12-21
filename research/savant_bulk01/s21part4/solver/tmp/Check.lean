import Mathlib
open MeasureTheory
variable {α β : Type*} [MeasurableSpace α] [MeasurableSpace β] {μ : Measure α} [IsFiniteMeasure μ] (f : α → β)
#synth IsFiniteMeasure (Measure.map f μ)
#check IsFiniteMeasure.map
#check ULift.up
#check ULift.down_up
#check ULift.ext
