# Landing set with motion monitoring

## Scope and files

`LandingSetMonitoring.asm` refines the existing `Second Refinement/LandingSetSensors.asm` for one landing set. It imports the project-provided `../StandardLibrary.asm`. The model starts with the door closed, gear extended, controller idle, monitoring counters at zero, and no detected anomaly.

The pilot handle and ground status are monitored inputs. `doorBlocked` and `gearBlocked` model failures that prevent the corresponding mechanism from moving. Set both to `false` for normal operation. Door and gear positions, controller phase, monitoring counters, and the anomaly flag are controlled state. Valve commands, cylinder positions, and sensor readings are derived from that state and the inputs.

## Requirement correspondence

| Requirement | Model representation | Limitation |
| --- | --- | --- |
| Normal retraction and extension | Controller phases open the door, move the gear, and close the door; the general and maneuvering valve commands reflect the phase. Retraction requires `onGround` to be false. | One set replaces the document's three-set coordination. |
| Counter-orders | The handle influences gear direction and can restart opening during door closure. | Not every interruption point has been verified. |
| Door and gear cylinders | Cylinder positions are derived from door and gear positions. | No independent hydraulic dynamics, valve failures, locks, or continuous position. |
| Position sensors | Three channel-indexed sensor readings reflect each physical endpoint. | Channels always agree. Sensor failures, channel elimination and sensor-invalid anomalies are absent. |
| Door motion monitoring | `openTime` and `closeTime` track consecutive commanded steps; the anomaly flag is set if endpoint readings remain incorrect after the model threshold. | Steps are not established as real seconds. Detection reads the pre-state counter, so it occurs on the transition after the counter reaches 7. |
| Gear motion monitoring | `retractTime` and `extendTime` track commanded steps, with checks at model counts 7 and 10. | Steps are not established as real seconds; detection likewise reads the pre-state. |

The counters reset when the corresponding valve command is absent; the anomaly flag remains true once raised. These are modeling choices. The document's detailed continuous-time front-gear example and its hydraulic timing constraints are not represented. The model is therefore a partial abstraction, not a complete implementation of the requirements.

## Scenarios and validation

The AVALLA files `retraction.avalla`, `outgoing.avalla`, and `reversal.avalla` adapt the normal sequences and closure-phase reversal described in section 4.1 of the requirement document to one set. The outgoing and reversal scenarios first establish the retracted initial condition through a simulated retraction. `blocked_door.avalla` and `blocked_gear.avalla` exercise the added abstract fault inputs and anomaly detection; they are illustrative monitoring checks rather than transcriptions of a detailed timed execution example.

All five scenarios were run with the project's `AsmetaV.jar`, and their checks succeeded. For example, from the project root:

```sh
java -jar AsmetaV.jar 'Fourth Refinement/retraction.avalla'
```

The installed simulator parsed the model, but its standalone interactive run did not complete because monitored inputs were not supplied. Passing scenarios cover only the executions they exercise; they do not prove all requirements, timing properties, or absence of conflicting updates.
