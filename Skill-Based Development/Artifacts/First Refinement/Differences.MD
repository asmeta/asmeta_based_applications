The models implement the same basic landing-gear cycle—open the doors, move the gear, then close the doors—but they represent the valves differently and do not have identical behavior. The most consequential addition in the skill-based model is an `onGround` input that inhibits retraction.

| Function category | Manually written model | Skill-based model |
|---|---:|---:|
| Monitored | 1 | 2 |
| Controlled | 7 | 3 |
| Derived | 2 | 7 |
| **Total** | **10** | **12** |

The manual model monitors `handle`; controls the door and gear states and five electrovalves; and derives two cylinder states. The skill-based model monitors `handle` and `onGround`; controls the door, gear, and a seven-state `phase`; and derives all five valve states and both cylinder states.

The main behavioral differences are:

- **Ground inhibition.** The skill-based model prevents gear retraction when `onGround` is true. The manual model has no ground input and retracts whenever the handle commands UP. In the skill-based model, UP on the ground can still start a cycle and open the doors, after which the doors close without retracting the gear. If `onGround` becomes true while the gear is already retracting, the gear can remain in `RETRACTING` until an input changes.
- **Sequencing and timing.** The manual model advances directly from the current door and gear states, updating valve and mechanical states together. The skill-based model adds explicit phases such as `START`, `STOP_GEAR`, and `STOP_GENERAL`, so comparable cycles take more steps. Its general valve is on in every non-idle phase.
- **Valve behavior.** The manual model explicitly switches each valve on and off as the sequence progresses. In the skill-based model, valve outputs are computed from the phase and inputs. In particular, `openEV` remains true during `MOVE_GEAR` and `STOP_GEAR`, including while the gear is moving. That differs from the manual model, which turns its door-opening valve off when the door reaches `OPEN`.
- **Reversals.** Both models respond to handle changes during a cycle, including reversing gear movement. The skill-based model routes reversals through its phase machine in some situations, adding steps and making behavior depend on `onGround`.
- **Cylinder representation.** The manual model maps door and gear states to a shared `CylinderStatus` domain. The skill-based model’s cylinder functions simply mirror the door and gear states using their respective domains.

The manual model also contains explicit invariants and CTL/LTL properties covering sequencing, valve interlocks, reachability, and eventual completion under a stable handle. The skill-based model contains no such properties in the model file. One particularly relevant difference is that the manual model specifies that a door valve may be active only when the gear is fully extended or retracted; the skill-based model’s `openEV` definition does not maintain that condition during gear movement.

These are differences visible in the model definitions; they are not a report of model-checking results. I compared [the manual model](</Users/andrea/Documents/GitHub/asmeta_based_applications/Skill-Based Development/Artifacts/First Refinement/Manual/model/LandingGearSystemWithCylAndValves.asm>) with [the skill-based model](</Users/andrea/Documents/GitHub/asmeta_based_applications/Skill-Based Development/Artifacts/First Refinement/Skill-Based/model/LandingSetRefined.asm>).