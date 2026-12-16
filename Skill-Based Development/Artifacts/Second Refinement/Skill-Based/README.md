# Landing set abstraction

`LandingSetSensors.asm` refines the existing `First Refinement/LandingSetRefined.asm`. It models one nominal set, not the synchronization of three sets. Initially the door is closed and the gear extended. `handle` and `onGround` are environment inputs. The three sensor channels are ideal identical derived observations, not independent fault-prone devices. `shockSensor` is true on ground. The door and gear cylinder states follow the respective mechanical states. The general and four maneuvering valve functions represent sustained electrical orders. Ideal pressure follows the general valve; aircraft supply is assumed available. The analog switch is abstracted away.

The controller progresses through opening the door, moving the gear, stopping the gear valve and closing the door. Retraction is inhibited on ground. Steps represent logical phases, not elapsed time. The opening valve remains energized while the gear moves to hold the door open. A counter-order during closing reopens the door. A reversal during gear motion reverses the gear while the door stays open.

## Scenario mapping and validation

- `retraction.avalla`: Section 4.1 retraction, flight case.
- `outgoing.avalla`: Section 4.1 outgoing, preceded by retraction to establish the required initial state.
- `reversal.avalla`: Section 4.1 example interrupting outgoing during door closure, preceded by retraction.

Run from the project root: `java -jar AsmetaV.jar 'Landing Set Model/retraction.avalla'`, and likewise for the other two. All three produced successful checks with the supplied AsmetaV.jar. `java -jar AsmetaS.jar -rnd -n 8 'Landing Set Model/LandingSetSensors.asm'` parsed and ran an eight-step sample. These runs are not exhaustive verification.

## Limits and unresolved requirements

The model does not model continuous time, pressure buildup/decay, the analog switch, physical failures, sensor channel disagreement and elimination, anomaly reporting, or lights. Consequently R1 timed bounds, Section 4.2 separations, and R6–R8 cannot be checked. The Section 3.3 front-gear pressure interruption example requires independent pressure inputs and a stopped intermediate cylinder state, which this controller-driven abstraction does not provide; it is not represented by a scenario. Shock sensors of other sets are outside the boundary. The given table and the front-gear example disagree on the initial unlock duration (0.8 versus 0.4 seconds).

R2, R3, R4 and R5 are not proven. In particular R32 as literally stated prohibits an energized opening valve while a gear is moving, whereas Section 3.3 says open doors require maintained opening pressure and Section 4.1 stops the opening valve only after the gear reaches its endpoint. This model follows the latter sequence. Retraction requested on the ground can restart after closing because the inherited controller uses handle level, not handle-change detection. Sensor values are perfect and the controller observes mechanical states directly, so no sensor failure or voting behavior is represented. Door and gear cylinder values are abstractions of movement direction, not independent hydraulic dynamics. No real-time or universal guarantees are claimed.
