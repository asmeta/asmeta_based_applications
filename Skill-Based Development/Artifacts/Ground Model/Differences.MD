The two ground models have the **same monitored and controlled functions and the same behavior from their shared initial state**, assuming a defined handle value at each step. Their main differences are how the rules are organized and how behavior is documented and checked. There is also a difference for certain states that neither model can reach through normal execution.

| Aspect | Manually written model | Skill-based model |
|---|---|---|
| Monitored functions | **1:** `handle` | **1:** `handle` |
| Controlled functions | **2:** `doors`, `gears` | **2:** `door`, `gear` |
| Function values | Handle: `UP`, `DOWN`; door and gear: four states each | Same values; singular names for door and gear |
| Initial state | Door closed, gear extended | Same |
| Rule structure | Separate rules for retraction, outgoing, and door closing, called by the main rule | All behavior expressed in one nested main rule |
| Properties in model | 2 invariants, 14 active CTL specifications, and 4 active LTL specifications | No invariants or temporal specifications in the model |
| Accompanying scenarios | None found in the supplied manual-model folder | Four Avalla scenarios: retraction, outgoing, door counter-order, and gear counter-order |

The models represent the same normal sequences. With a stable handle, each opens the door, moves the gear to the requested endpoint, and closes the door. Each completes these sequences in six abstract steps from a closed-door endpoint. Both also permit a handle change to reverse an ongoing gear movement or door movement, and both keep the door open while the gear moves. Neither model assigns a physical duration to a step.

The behavioral difference appears if the models are placed in a state where the **door is closed or closing while the gear is moving**. For example, with the door closing, the gear retracting, and the handle up, the manual model changes the door to opening; the skill-based model changes it to closed. Such combinations violate the manual model’s safety invariants and are unreachable from the supplied initial state under either model’s rules. They therefore do not create a difference in their normal executions.

The manual model expresses safety, reachability, stability, and eventual-response properties directly in its ASM file. The skill-based model instead supplies concrete execution scenarios and a README explaining its assumptions and scope. The presence of properties or scenarios does not by itself establish that they pass: this comparison is based on reading the files, not on running a model checker or the scenarios. The scenario files also refer to `../LandingSet.asm`, whereas the supplied model is in the `model` subfolder, so their paths may need adjustment before execution.

Both are abstract normal-operation models: they omit sensors, valves, cylinders, failures, emergency operation, and timing. The skill-based README makes these limits and other assumptions explicit, including that one modeled set does not represent synchronization among multiple landing sets.

Sources: [manual model](</Users/andrea/Library/CloudStorage/Google Drive-andrea.bombarda@unibg.it/My Drive/Ricerca/LGS/Ground Model/Manual/model/LGS_GM.asm>), [skill-based model](</Users/andrea/Library/CloudStorage/Google Drive-andrea.bombarda@unibg.it/My Drive/Ricerca/LGS/Ground Model/Skill-Based/model/LandingSet.asm>), and [skill-based README](</Users/andrea/Library/CloudStorage/Google Drive-andrea.bombarda@unibg.it/My Drive/Ricerca/LGS/Ground Model/Skill-Based/README.md>).