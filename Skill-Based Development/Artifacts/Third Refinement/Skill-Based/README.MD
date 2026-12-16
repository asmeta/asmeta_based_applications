# Three Landing Sets

This ASMETA model refines the earlier landing-set models to represent the front, left and right landing sets described in *The Landing Gear System Case Study* by Boniol and Wiels. It covers nominal door and gear operation, the associated cylinders, and shared electro-valves.

## Files

- `ThreeLandingSets.asm` — specification, importing `../StandardLibrary.asm`.
- `retraction.avalla` — retracts the initially extended gears with all shock absorbers relaxed.
- `outgoing.avalla` — first retracts the gears, then extends them.
- `reversal.avalla` — reverses an outgoing sequence while the doors are closing.

## Model

Each landing set has a door and a gear. Their cylinder states are derived directly from the corresponding door and gear states. The general, door-opening, door-closing, gear-extension and gear-retraction electro-valves are shared by all three sets and are derived from the current phase and inputs.

The monitored inputs are `handle` (`UP` or `DOWN`) and `onGround` for each landing set. Retraction is enabled only when `onGround` is false for all three sets. Initially, all doors are closed, all gears are extended and the controller is idle. Monitored inputs must be supplied by the environment.

A normal maneuver starts the general valve, opens the doors, moves the gears, closes the doors and stops the general valve. A change of handle can redirect the sequence; the reversal scenario exercises a change during door closure.

## Assumptions and limits

- The three doors and gears move in lockstep. Sequence guards inspect the front set; this relies on the lockstep assumption and does not model independent delays or failures.
- Motion takes discrete model steps; a step has no specified duration. Hydraulic pressure dynamics, cylinder travel and locking times, and the timing constraints in the case study are not modeled.
- Cylinder states mirror door and gear states; they are not independent physical models. Failures, health monitoring, emergency operation and the timed front-gear example in Figure 13 are outside this model.
- The scenarios cover selected executions. Passing them does not establish correctness for all input sequences.

## Run the scenarios

From the project root, with Java and the provided `AsmetaV.jar` and `StandardLibrary.asm` available:

```sh
java -jar AsmetaV.jar 'Third Refinement/retraction.avalla'
java -jar AsmetaV.jar 'Third Refinement/outgoing.avalla'
java -jar AsmetaV.jar 'Third Refinement/reversal.avalla'
```

Each scenario should report successful checks and `validation terminated without errors`. All three passed when originally generated. The model was also parsed by AsmetaS; a separate interactive simulation was not completed because monitored inputs were not supplied.
