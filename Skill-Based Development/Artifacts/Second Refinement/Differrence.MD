# Second refinement: manual and skill-based models

The manual model uses independent monitored sensors to determine when movements finish. The skill-based model instead derives sensor values from its controlled state and advances its phase machine without waiting for sensor inputs. Consequently the models do not have equivalent sensor-dependent behavior.

## Functions and types

Counts are declared function symbols in the model signatures, excluding imported libraries; a parameterized function counts once, not once per channel.

| Category | Manual `LGS_SE` | Skill-based `LandingSetSensors` |
|---|---:|---:|
| Monitored | 6 | 2 |
| Controlled | 7 | 3 |
| Derived | 2 | 14 |
| Total | 15 | 19 |

The manual model monitors the enumerated `handle` and five Boolean inputs: `gearsExtended`, `gearsRetracted`, `doorsClosed`, `doorsOpen`, and `gearsShockAbsorber`. It controls enumerated door and gear states and five Boolean valves. Its two cylinder functions map those states to a separate four-value `CylinderStatus` domain.

The skill-based model monitors enumerated `handle` and Boolean `onGround`; controls enumerated `door`, `gear`, and seven-valued `phase`; and derives five Boolean valves and two cylinders that mirror the door and gear domains. Seven more derived functions accept a three-valued `SensorChannel`: door open/closed, gear extended/retracted, shock and pressure return Boolean, and handle returns `Handle`. All channels of each sensor agree because the parameter is unused; they cannot independently fail or disagree. Pressure mirrors the general valve, rather than an independently measured pressure.

## Rules and behavior

The manual model has four named rules: a main dispatcher and separate closing, retraction, and outgoing rules. Parallel updates change the mechanical state and valve outputs together. The skill-based model has one main rule with a seven-phase switch (`IDLE`, `START`, `OPEN_DOOR`, `MOVE_GEAR`, `STOP_GEAR`, `CLOSE_DOOR`, `STOP_GENERAL`); its valve outputs are expressions over phase, state and inputs. Both start with the door closed and gear extended; manual valves start false, while the skill-based phase starts idle.

* **Sensor waits:** the manual model remains in `OPENING`, `CLOSING`, `EXTENDING`, or `RETRACTING` until the corresponding monitored endpoint sensor is true. The skill-based model advances these states in successive steps without waiting for a sensor. Manual sensor inputs are unconstrained by the mechanical state, so inconsistent readings are possible.
* **Ground guard:** despite its comment saying that `gearsShockAbsorber` means on ground, the manual rule starts retraction from `EXTENDED` when it is true. The skill-based rule permits retraction only when `onGround` is false. If the names and comments describe the same physical condition, these guards have opposite polarity. The manual reversal from `EXTENDING` to `RETRACTING` does not test the shock absorber. The skill-based model can stall in `MOVE_GEAR` with gear retracting if `onGround` becomes true and the handle remains UP.
* **Valves and timing:** manual valves are controlled state, switched with movement; skill-based valves are derived from phase. In particular, `openEV` remains true through `MOVE_GEAR` and `STOP_GEAR`, including during gear movement, unlike the manual model's opening valve. The phase machine adds intermediate steps. Both allow direction changes, but their response depends on the current rule or phase and inputs.
* **Properties:** the manual model declares two invariants, CTL/LTL properties and five `JUSTICE` fairness assumptions requiring each sensor to be true infinitely often for fair-path verification. These assumptions do not force a sensor to be true on a particular step. The skill-based model declares no corresponding properties or fairness constraints; its scenarios illustrate selected traces.

This is a static comparison, not a simulation or proof of equivalence or property satisfaction. The manual model imports libraries from `../../STDL`, which is not present in the supplied artifact tree; its model folder contains library files instead. Execution requires resolving those imports.

Sources: [manual model](Manual/model/LGS_SE.asm), [skill-based model](Skill-Based/model/LandingSetSensors.asm), [skill-based scenarios](Skill-Based/scenarios/).
