# Landing gear: one-set abstract ASM

`model/LandingGear.asm` models one normal-mode door/gear set, its two cylinders, the five electro-valve commands and the associated hydraulic pressure paths. The gear and door positions are also the discrete cylinder positions: CLOSED/DOWN and OPEN/UP are endpoints, and INTERMEDIATE represents an unlocked cylinder between endpoints. A door is latched at CLOSED; OPEN is held by opening pressure, not by an open latch. Gear endpoints are latched. The derived position sensors indicate endpoints. No numeric cylinder position is modeled.

## Boundary and assumptions

* Initial configuration is door closed, gear locked down, last handle DOWN, all valves off. The source does not specify a universal initial state; this is a scenario starting point.
* `handle`, `shockRelaxed`, `hydraulicAvailable`, `doorAdvance`, and `gearAdvance` are environment inputs. `hydraulicAvailable` abstracts supply and switch availability. Pressure on each path requires the general valve, its maneuvering valve and available supply. A false `*Advance` means no physical progression in that step. Once a cylinder moves, its first advancing step unlocks/leaves its endpoint and its second reaches and locks at the opposite endpoint. This is a finite abstraction, not a time model. Loss of pressure holds the current discrete position.
* The model keeps door-opening pressure on while the gear moves. It assumes no spontaneous movement of a door if its opening pressure is lost: its state remains fixed until a command produces movement. This abstracts away gravity and pressure decay.
* Each handle reversal is recognized in one step and replaces the previous operation; motion in that recognition step is suppressed. An already intermediate gear reverses after the door has opened. A retraction is inhibited if the shock absorber is not relaxed when gear movement would start. If this happens while the gear is intermediate, the door stays open and retraction waits; when the gear is down the door closes. Changes to the shock absorber after retraction starts are not modeled as an interruption.
* The general valve has a separate startup step and a separate shutdown state, with no numerical duration. The analog switch, pressure ramps, timing constraints, failure behavior, redundant channels, sensor voting and cockpit anomaly logic are omitted. No claim is made about 100 ms/200 ms/1 s separations, 15 s deadlines, R6–R8, or behavior under permanent cylinder/valve failures. The abstract progress inputs can withhold progress indefinitely, so eventual completion requires environmental progress.
* R31, R32, R41–R42 and R51 speak of three sets; this model can only express their one-set projections. R32 says door valves can only be stimulated when gears are locked; the normal sequence holds the opening valve on to maintain open pressure while a gear moves (sections 3.3 and 4.1). This model follows that sequence and sustained-pressure description, so a literal state-based interpretation of R32 is not satisfied during gear travel. The document's description of door-open sensors as 'locked open' also conflicts with the open door being held hydraulically; this model uses open position and pressure, not a fictitious lock.

## Scenarios and traceability

Each file loads the same delivered model and checks independently chosen expected states. Since the source speaks of all three sets, these files project its sequences to one set; the number of ASM steps is not a duration.

| Source | Scenario | Projection and checks |
| --- | --- | --- |
| Section 4.1, retraction | `retraction.avalla` | Open door, retract gear, close door, switch off general valve. |
| Section 4.1, outgoing | `outgoing.avalla` | First establish the required gear-up initial state by retraction, then extend and close the door. |
| Section 4.1, counter-order example | `counter_order.avalla` | Reverse from DOWN to UP while the door is closing; opening replaces closing, followed by gear retraction. |
| Section 3.3, figure 13 and adjacent text | `cylinder_interruption.avalla` | Establish gear up; start extension, remove pressure in the intermediate position, restore pressure with a retraction order, then complete a later uninterrupted extension. This is qualitative: angles, speed, elapsed times, and the isolated-cylinder pressure input are abstracted through the one-set controller. The prose gives 0.4 s for the first unlock while its table gives 0.8 s; no timing choice is made. |
| Section 4.1, retraction branch | `shock_absorber.avalla` | A compressed shock absorber prevents retraction and the door closes. |

The position, valve and pressure rules also cover source sections 3.2 and 3.3. The scenarios check representative progress, inhibition, reversal, pressure loss and persistence, not all combinations. The intermediate-gear shock-absorber branch and further repeated reversals are not separately tested. The paper's other scenarios concern components or failure detection outside this model.

## Running the checks

The supplied local `StandardLibrary.asm` is imported via `../StandardLibrary`; keep it alongside `model/`. The supplied `AsmetaS.jar` parsed the model and executed one step with handle UP, producing CLOSED/DOWN/OPENING. From this directory:

```sh
printf 'UP\n' | java -jar AsmetaS.jar -n 1 model/LandingGear.asm
```

All five AVALLA files were run against the delivered model with the supplied `AsmetaV.jar`, producing respectively 23, 32, 27, 17 and 6 successful checks for counter-order, cylinder interruption, outgoing, retraction and shock absorber. The installed validator throws a path-handling exception when run from the project directory; run it from `/tmp` with absolute paths instead. For example, replacing PROJECT with this directory's absolute path:

```sh
cd /tmp
java -jar 'PROJECT/AsmetaV.jar' 'PROJECT/retraction.avalla'
```

Inspect the output for `check succeeded` and `validation terminated without errors`; exit status alone is not sufficient. These are sampled executions, not exhaustive verification.
