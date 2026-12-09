The two models describe the same broad landing-gear operation—open the doors, move the gear, and close the doors—but use different abstractions. The **manual model** emphasizes direction-specific states, controlled valve commands, and temporal properties. The **skill-based model** adds environmental conditions, explicit phases, hydraulic pressure and sensors, but represents movement with direction-neutral intermediate positions.

The comparison below concerns the two model files and their accompanying README and scenarios; it does not establish that either model satisfies its properties exhaustively.

| Aspect | Manual model | Skill-based model |
|---|---:|---:|
| Monitored functions | 1 | 5 |
| Controlled functions | 7 | 4 |
| Derived functions | 2 | 14 |
| Total declared functions | 10 | 23 |
| Invariants | 2 | 0 |
| Active CTL specifications | 20 | 0 |
| Active LTL specifications | 9 | 0 |

## Functions and state

The manual model monitors only `handle`. It controls the door and gear states and all five electrovalve commands. Its two derived functions map the door and gear states to cylinder states.

The skill-based model additionally monitors **shock-absorber condition, hydraulic availability, door progress and gear progress**. It controls the door, gear, operation phase and previous handle position. Its five valve commands are derived from the phase, as are four pressure paths, four endpoint sensors and the “gear at target” condition.

This means the function counts do not directly measure the amount of physical equipment represented. For example, both models represent five valve commands, but the manual model stores them as controlled state while the skill-based model calculates them from other state.

## Behavioral differences

| Behavior | Manual model | Skill-based model |
|---|---|---|
| **Movement representation** | Doors and gears each have four states, including separate opening/closing or extending/retracting states. Cylinder states are derived from them. | Doors and gears each have three positions: two endpoints and an intermediate position. Movement direction comes from the phase and valve commands. |
| **Progress** | Movement advances deterministically in successive steps when the relevant sequence continues. | Progress depends on hydraulic availability and the corresponding monitored `doorAdvance` or `gearAdvance` input. Movement may remain incomplete indefinitely. |
| **Pressure loss** | No hydraulic availability or pressure path is modeled. | Loss of pressure holds the current discrete position; movement can resume when pressure and progress are available. |
| **Shock absorber** | Not modeled. | A compressed shock absorber inhibits starting retraction. The README specifies that changes after retraction starts do not interrupt it. |
| **Handle reversal** | The current handle selects the sequence each step; rules explicitly reverse door or gear movement when applicable. | A handle change is recognized in a separate step, with physical motion suppressed during that step; subsequent behavior follows the new order. |
| **Door-opening valve during gear travel** | The opening valve is switched off when the door reaches open, before gear movement. | The opening valve remains on during gear movement to represent pressure holding the door open. |
| **General valve** | Controlled explicitly by the sequence; it is switched off when door closing completes. | Derived from the operation phase. A distinct `SHUTDOWN` phase precedes return to `IDLE`. |
| **Sensors** | No explicit sensor functions. | Four derived sensors report the door and gear endpoints. |

Both start with the door closed and gear extended/down, with valve commands off. The skill-based model also initializes its phase to `IDLE` and remembers the handle as `DOWN`.

## Verification and scope

The manual model contains invariants and temporal specifications covering, among other things, door/gear safety relationships, valve exclusivity, handle reversals and eventual completion under sustained handle inputs. Their presence expresses intended properties; the files examined do not themselves show model-checking results.

The skill-based model has no corresponding invariants or temporal specifications in its ASM file. Its accompanying README reports five **sampled scenarios** covering retraction, extension, a counter-order, pressure interruption and shock-absorber inhibition. It also explicitly notes a trade-off: retaining door-opening pressure during gear travel conflicts with a literal state-based interpretation of the stated R32 requirement that door valves be stimulated only when gears are locked.

Neither model represents numerical timing. The skill-based README also explicitly excludes, among other things, failure detection, redundant channels and timing deadlines. Its additional inputs make environmental interruption visible, but they also mean completion depends on the environment allowing progress.

Sources: [manual model](</Users/andrea/Library/CloudStorage/Google Drive-andrea.bombarda@unibg.it/My Drive/Ricerca/LGS/First Refinement/Manual/model/LandingGearSystemWithCylAndValves.asm>), [skill-based model](</Users/andrea/Library/CloudStorage/Google Drive-andrea.bombarda@unibg.it/My Drive/Ricerca/LGS/First Refinement/Skill-Based/model/LandingGear.asm>), and [skill-based README](</Users/andrea/Library/CloudStorage/Google Drive-andrea.bombarda@unibg.it/My Drive/Ricerca/LGS/First Refinement/Skill-Based/README.md>).