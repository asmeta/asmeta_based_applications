# Third refinement: manual and skill-based models

Both models represent three landing sets and shared valves, but their treatment of the three sets differs substantially. The manual model has one shared door and gear state, with independent monitored sensors for each set. The skill-based model has separate door and gear locations, updated together in lockstep; it does not use position sensors to decide when movement completes.

## Functions and types

Counts are signature declarations, excluding imported libraries. Each parameterized function counts once; overloaded declarations with different arities count separately.

| Category | Manual `LGS_3L` | Skill-based `ThreeLandingSets` |
|---|---:|---:|
| Monitored | 6 | 2 |
| Controlled | 7 | 3 |
| Derived | 7 | 7 |
| **Total** | **20** | **12** |

Both use a three-element `LandingSet` domain and an enumerated handle. The manual model monitors the handle and five Boolean sensor functions indexed by landing set: gear extended, gear retracted, door closed, door open, and shock absorber. Five overloaded nullary derived Boolean functions calculate whether all three readings of each type are true. It controls one enumerated door state, one gear state and five Boolean valves. Its two derived cylinders map the shared door and gear states to a separate `CylinderStatus` domain.

The skill-based model monitors the handle and a Boolean `onGround` function indexed by landing set. It controls door and gear functions indexed by landing set and one seven-valued phase. Its five Boolean valves are derived from phase, handle and state; its two indexed cylinder functions simply mirror each set's door and gear states. There are no independent monitored door or gear position sensors.

## Rules and behavior

The manual model has four named rules: the main dispatcher and separate closing, retraction and outgoing rules. The latter update mechanical state and valve state in parallel. The skill-based model has one main rule that switches between seven phases; `forall` updates write the same new state to all three doors or gears in parallel. Both initialize all represented doors closed and gears extended, with valves off or the phase idle, respectively.

- **Synchronization and sensors:** The manual model waits for all three corresponding sensor inputs to be true simultaneously before completing an opening, closing, extension or retraction. The inputs can disagree and need not match the shared mechanical state. The skill-based model advances without such sensor feedback. Its guards inspect `FRONT`, while updates affect every set; identical initialization and lockstep updates keep the three states equal in normal execution. It does not model independent movement delays or failures.
- **Ground condition:** The manual model starts retraction from extended when all three `gearsShockAbsorber` readings are true, although its comment says true means on the ground. The skill-based model permits retraction when all three `onGround` values are false. Under the documented meaning of the inputs these guards have opposite polarity. The manual reversal from extending to retracting does not check the shock sensors. In the skill-based model, if a ground input becomes true while retracting with the handle UP, movement can remain stalled until inputs change.
- **Valves and sequencing:** Manual valve values are controlled and updated alongside movements. The skill-based valves are derived and its extra phases add discrete steps. For example, `openEV` remains true in `MOVE_GEAR` and `STOP_GEAR`, including during gear motion; the manual opening valve is switched off when the door reaches open. Both can respond to handle reversals, with phase and sensor inputs affecting the timing.
- **Properties:** The manual model declares two invariants, CTL and LTL properties, and five active `JUSTICE` assumptions requiring each aggregate sensor condition to hold infinitely often on fair paths. For an aggregate condition, all three readings must be true at the same time; separate per-sensor fairness declarations are commented out. The skill-based model has no corresponding properties or fairness declarations and supplies three example scenarios.

This comparison is based on reading the specifications, not on running the scenarios or model checking. The skill-based README reports earlier scenario passes and parsing, but those results have not been independently repeated here.

Sources: [manual model](Manual/model/LGS_3L.asm), [skill-based model](Skill-Based/model/ThreeLandingSets.asm), [skill-based README](Skill-Based/README.MD), and [scenarios](Skill-Based/scenarios/).
