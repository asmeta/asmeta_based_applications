# One landing set: abstract ASMETA model

`LandingSet.asm` models one door and one gear in normal operation. The monitored
`handle` is UP or DOWN. The controlled `door` and `gear` have endpoint and
directional movement states. Each ASM step is an abstract transition, not a
fixed time interval. No valve, cylinder, sensor, monitoring, failure, emergency
operation, or timing behavior is represented.

## Interpretation and traceability

* Section 1 and section 4.1, retraction: with a closed door and extended gear,
  UP opens the door, retracts the gear, and closes the door (`retraction.avalla`).
* Section 1 and section 4.1, outgoing: with a closed door and retracted gear,
  DOWN opens the door, extends the gear, and closes the door (`outgoing.avalla`).
  Its starting state is reached through normal retraction, not by overriding
  controlled state.
* Section 4.1's counter-order example is represented by
  `counter_order.avalla`: UP while the outgoing sequence is closing the door
  reverses door motion and begins retraction. `counter_order_gear.avalla`
  additionally exercises reversal during gear and door movement.
* The door remains open during gear movement; door movement starts only with
  the gear at an endpoint. This is the one-set, physical-state interpretation
  of the ordering in section 4.1 and R31/R32. R31/R32 themselves are about
  valve stimulation and all three sets, neither of which is represented.
* With a stable handle, the sampled executions reach the requested endpoint
  and remain there (the untimed intent of R11bis/R12bis, for one set). The
  traces also exercise the direction intent of R21/R22. These tests are not
  proofs of the full-system requirements.

## Assumptions and limits

The document does not prescribe an initial state. This model starts with the
gear extended and the door closed. The environment supplies a defined handle
value in each step. An endpoint gear state means locked at that endpoint;
CLOSED means locked closed; OPEN means fully open, maintained there. The text
uses both "locked open" and pressure-maintained open for doors; no open-door
lock is modeled. Movement state direction can reverse immediately on the next
abstract step; position, stopping, and the time needed to return to an endpoint
are not modeled. A movement completes in the next step if its direction does
not change. These are abstraction choices, not physical-time guarantees.

The retraction scenario's shock-absorber condition is outside this model; the
scenario assumes retraction is permitted. With only one set there is no
representation of synchronization with the other sets. Valve-related timing,
15-second deadlines, sensor results, health and failure requirements R4-R8,
and the sensor-dependent or pressure-driven behavior are outside scope. Figure
13's pressure-interruption, duration, and mechanical stopping example cannot be
faithfully represented without the excluded cylinder/pressure and timing
details; it is therefore not presented as a validated scenario.

## Running

Run from this directory, with Java and the supplied JARs and StandardLibrary:

```
java -jar AsmetaV.jar -exit retraction.avalla
java -jar AsmetaV.jar -exit outgoing.avalla
java -jar AsmetaV.jar -exit counter_order.avalla
java -jar AsmetaV.jar -exit counter_order_gear.avalla
java -jar AsmetaS.jar -rnd -n 8 LandingSet.asm
```

The `../LGS/StandardLibrary` import refers to the supplied library in this
directory. This directory-qualified spelling works around a null-parent error
in the supplied AsmetaV version. If the directory is renamed, update that
import to point to the same provided library; do not modify the library.
The random simulation is supplementary and its sampled handle values can vary.
Passing scenarios and finite simulations are not exhaustive verification.
