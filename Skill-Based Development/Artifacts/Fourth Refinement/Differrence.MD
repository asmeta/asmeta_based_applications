# Fourth refinement: manual and skill-based models

Both models add anomaly detection to landing-gear operation, but they monitor different inputs and respond differently after an anomaly. The manual model monitors independent sensors for three landing sets and stops its control rules after an anomaly. The skill-based model represents one set, uses derived sensor readings and internal step counters, and continues executing its controller after an anomaly.

## Functions and types

Counts are signature declarations, excluding imported libraries. A parameterized function counts once; overloaded declarations with different arities count separately.

| Category | Manual `LGS_HM` | Skill-based `LandingSetMonitoring` |
|---|---:|---:|
| Monitored | 7 | 4 |
| Controlled | 8 | 8 |
| Derived | 14 | 14 |
| **Total** | **29** | **26** |

The manual model monitors an enumerated handle, five Boolean sensor functions indexed by `LandingSet`, and Boolean `timeout`. It controls shared enumerated door and gear states, five Boolean valves and Boolean `anomaly`. Its derived functions include two cylinder states in a separate `CylinderStatus` domain, five Boolean all-set sensor aggregates, four Boolean any-set aggregates, and three Boolean lights: green, orange and red.

The skill-based model monitors an enumerated handle and Boolean `onGround`, `doorBlocked` and `gearBlocked`. It controls enumerated door, gear and phase, four integer counters and Boolean `anomaly`. Its derived functions include five Boolean valves, two cylinder functions that mirror the door and gear domains, and seven sensor functions indexed by a three-value `SensorChannel`; six return Boolean and one returns the handle domain. All channels agree because their parameter is unused. It has no corresponding light functions.

## Rules and behavior

The manual model has five named rules: the main rule, closing, retraction, outgoing and health monitoring. While `anomaly` is false, its main rule runs the selected movement rule and health monitoring in parallel. The skill-based model has one main rule containing parallel counter updates, an anomaly check, and a seven-phase controller. Both initialize the door closed, gear extended and anomaly false; manual valves start off, and the skill-based phase and counters start idle and zero.

- **Sensor and set representation:** The manual model uses one shared door and gear state, but independently monitored position and shock inputs for FRONT, LEFT and RIGHT. Movement completion waits for all relevant position readings. Monitoring can detect a single set reporting an opposing endpoint or any set failing to report the required endpoint. The skill-based model represents one door and gear, with sensor readings derived directly from those states; its channel readings cannot disagree or fail independently. Blocking inputs prevent the modeled mechanism from advancing.
- **Detection and timing:** The manual model uses the monitored Boolean `timeout` with an active controlled valve and sensor conditions; no elapsed-time calculation appears in its rules. The skill-based model counts consecutive steps of each derived valve command, resetting a counter when its command is absent. Door checks use threshold 7; gear checks use 7 for the opposing endpoint and 10 for failure to reach the target. Parallel updates evaluate the pre-state counter, so detection occurs on a transition after the counter has reached the threshold. Model steps are not specified as seconds.
- **After detection:** Both anomaly flags latch true, with no reset. Once the manual flag is true, the main rule stops calling both movement and monitoring rules; valve and movement state therefore remain at their last values. Because detection and movement run in parallel, movement may still update on the transition that raises the flag. The skill-based phase controller and counters continue after detection, so movement can resume if a blockage clears.
- **Ground and valve behavior:** In the manual model, starting retraction from extended requires all shock inputs true, although their comment describes true as on ground; reversing from extending does not check them. The skill-based model requires `not onGround` for retraction. If these inputs have the documented meanings, the starting guards have opposite polarity. Manual valves are controlled state; skill-based valves are derived from phase and inputs. In particular, `openEV` stays true during `MOVE_GEAR` and `STOP_GEAR`, unlike the manual opening valve, which turns off when the door reaches open.
- **Properties and scenarios:** The manual model declares invariants, CTL/LTL properties including anomaly persistence, and five fairness assumptions. Four assume `timeout` or the respective aggregate endpoint reading holds infinitely often; the fifth assumes the aggregate shock condition does. The skill-based model declares no corresponding properties or fairness assumptions and includes normal, reversal and blocked-motion scenarios.

This is a static comparison, not a proof of equivalence or a new simulation result. The skill-based README reports prior scenario passes and parsing, which were not independently repeated here. The manual model imports libraries from `../../STDL`; that directory is not present in the supplied artifact tree, although library files are in its model folder.

Sources: [manual model](Manual/model/LGS_HM.asm), [skill-based model](Skill-Based/model/LandingSetMonitoring.asm), [skill-based README](Skill-Based/README.md), and [scenarios](Skill-Based/scenarios/).
