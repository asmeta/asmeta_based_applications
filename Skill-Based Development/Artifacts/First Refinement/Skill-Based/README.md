# Landing set abstraction

Source: Boniol and Wiels, *The Landing Gear System Case Study*, sections 3.2–3.3 and 4.1–4.2, requirements R1–R5. One set represents the common, synchronized operation of all three sets. It refines the pre-existing Ground Model/LandingSet.asm and starts with door closed, gear locked extended.

## Mapping and assumptions

- The door and gear states include intermediate motion; doorCylinder and gearCylinder alias these positions (section 2.2). The CLOSED, EXTENDED and RETRACTED endpoints abstract latching. Door OPEN represents the pressured open position, not a physical open latch.
- The general and four directional electro-valves are derived electrical orders. General pressure is abstracted as immediately available while generalEV is true; directional pressure is available while its order and generalEV are true. The main rule advances position only in the associated operational phase. In MOVE_GEAR the door opening valve stays energized. Hydraulic pressure decay and partial pressure are not represented.
- The phase machine gives separate steps to starting the general valve, opening the door, moving the gear, stopping the gear order, closing the door, and stopping the general valve (section 4.1). Handle reversals reverse gear motion or reopen a closing door. onGround abstracts whether any shock absorber is compressed; retraction is inhibited while true. If it becomes true during gear motion, the intermediate position persists until a valid direction is commanded.
- Steps are logical, not seconds. Switch operation, timing constraints and durations, variable pressure, electrical and cylinder failures, sensor triplication, health monitoring, pilot indicators and multi-set disagreement are outside this model. R1's 15-second deadline, section 4.2 separations, and R6–R8 cannot be assessed. R1bis/R2–R5 are represented only under the synchronized, fault-free abstraction, and are not formally proved. The three-door condition is reduced to one representative door. OPEN is treated as the open indication despite the document's inconsistent references to an open lock.
- The gear valve equations respond immediately to handle changes. Opposite orders are therefore separated by logical steps only when the phase structure does so; no 100 ms guarantee is claimed.

## Scenarios

Run individually, since this AsmetaV version fails to enumerate directory paths containing spaces:

```
java -jar AsmetaV.jar 'Landing Set/retraction.avalla'
java -jar AsmetaV.jar 'Landing Set/outgoing.avalla'
java -jar AsmetaV.jar 'Landing Set/reversal.avalla'
```

The first covers section 4.1 retraction; the second reaches the specified retracted initial condition via retraction then covers outgoing; the third reaches outgoing door closure and applies the section 4.1 counter-order. They check representative intermediate states and valve orders, not real-time bounds. All three passed with the provided AsmetaV.jar.

Figure 13's independently controlled pressure loss and resumption, precise timings and partial cylinder position cannot be faithfully encoded in this model: the model has no independent pressure input, clock or intermediate position magnitude. It is not represented by these scenarios. The PDF itself gives 0.4 s unlock in the example but 0.8 s in the preceding table, so its timed example also needs clarification before a faithful timed scenario can be asserted.
