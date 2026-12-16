# Third refinement: manual and skill-based models

The current skill-based model, `LandingSetThree`, and the manual model, `LGS_3L`, both implement a handle-driven sequence for three landing sets. They differ in sensor independence, state representation, valve control and ground interlock, so their behaviors are not equivalent.

## Functions and types

Counts are signature declarations, excluding imported libraries. Each parameterized function counts once; overloaded declarations with different arities count separately.

| Category | Manual `LGS_3L` | Skill-based `LandingSetThree` |
|---|---:|---:|
| Monitored | 6 | 2 |
| Controlled | 7 | 3 |
| Derived | 7 | 15 |
| **Total** | **20** | **20** |

Both models have a three-value `LandingSet` domain and an enumerated handle. The manual model monitors the handle and five Boolean sensor functions indexed by landing set: gear extended, gear retracted, door closed, door open and shock absorber. It controls one shared enumerated door state, one shared gear state and five Boolean electrovalves. Five nullary derived Boolean functions aggregate the sensors using `forall`; two derived cylinder functions map the shared states to a separate `CylinderStatus` domain.

The skill-based model monitors the handle and Boolean `onGround` indexed by set. It controls enumerated door and gear functions indexed by set and a seven-valued phase. Its 15 derived functions comprise five Boolean valve outputs, two indexed cylinder functions mirroring the door and gear domains, seven channel-indexed sensor functions, and Boolean `allFlight`. Five sensors take both landing set and channel and return Boolean; pressure takes a channel and returns Boolean, while handle takes a channel and returns `Handle`. Channels report identical values for a given set; they cannot fail or disagree independently.

## Rules and behavior

The manual model has four named rules: the main dispatcher and separate closing, retraction and outgoing rules. The latter update mechanical and valve states in parallel. The skill-based model has one main rule with parallel per-set updates and a seven-phase controller. Both initialize all represented doors closed and gears extended; the manual valves start false and the skill-based phase starts `IDLE`. Parallel guards and right-hand sides read the pre-state.

- **Sensor feedback and synchronization:** The manual model waits for all three corresponding monitored position sensors to be true simultaneously before completing an opening, closing, extension or retraction. The readings can disagree and are not constrained to match the shared mechanical state. The skill-based model derives position sensors from its controlled states; they do not gate physical movement. Phase transitions check that all doors are open or closed, while several gear and valve guards use `FRONT`. Identical initialization and per-set rules keep states synchronized in executions from the initial state; independent delays and faults are not modeled.
- **Ground condition:** The manual model starts retraction from extended when all three `gearsShockAbsorber` readings are true, although its comment says true means on the ground; reversal from extending to retracting does not check the shock sensors. The skill-based model requires `allFlight`, meaning all three `onGround` values are false, to retract or reverse into retraction. Under the documented input meanings, the starting guards have opposite polarity. If a ground input becomes true during retraction while the handle remains UP, the skill-based gears can remain stalled in `MOVE_GEAR` until an input changes.
- **Valves and timing:** Manual valves are controlled state, updated alongside movement. Skill-based valves are derived from phase and inputs; the extra phases add discrete steps. For example, `openEV` remains true in `MOVE_GEAR` and `STOP_GEAR`, including during gear movement, while the manual model turns its opening valve off when the door reaches open. No physical duration is assigned to a step.
- **Counter-orders:** Both models respond to handle changes. Their responses depend on the current state or phase, and the skill-based response additionally depends on `allFlight`; intermediate phase transitions can add steps.
- **Properties:** The manual model declares two invariants, CTL/LTL properties and five active `JUSTICE` assumptions requiring each aggregate sensor condition to hold infinitely often on fair paths. For an aggregate, all three readings must be true simultaneously; separate per-sensor fairness declarations are commented out. The skill-based model declares no corresponding properties or fairness constraints and supplies sequence, ground and reversal scenarios.

This is a static comparison, not a proof of equivalence or a new simulation result. The skill-based README reports prior scenario passes, which were not independently repeated here. The skill-based model's `../StandardLibrary` is absent from the current `Skill-Based` folder; the manual model imports libraries from `../../../STDL`. These imports must be available at their stated paths to reproduce validation.

Sources: [manual model](Manual/model/LGS_3L.asm), [skill-based model](Skill-Based/model/LandingSetThree.asm), [skill-based README](Skill-Based/README.md), and [scenarios](Skill-Based/scenarios/).
