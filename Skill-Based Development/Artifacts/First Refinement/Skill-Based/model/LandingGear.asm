asm LandingGear
import ../StandardLibrary

signature:
    enum domain Handle = {UP | DOWN}
    enum domain Door = {DOOR_CLOSED | DOOR_INTERMEDIATE | DOOR_OPEN}
    enum domain Gear = {GEAR_DOWN | GEAR_INTERMEDIATE | GEAR_UP}
    enum domain Phase = {IDLE | OPENING | MOVING | CLOSING | SHUTDOWN}
    dynamic monitored handle: Handle
    dynamic monitored shockRelaxed: Boolean
    dynamic monitored hydraulicAvailable: Boolean
    dynamic monitored doorAdvance: Boolean
    dynamic monitored gearAdvance: Boolean
    dynamic controlled door: Door
    dynamic controlled gear: Gear
    dynamic controlled phase: Phase
    dynamic controlled lastHandle: Handle
    derived generalEV: Boolean
    derived openEV: Boolean
    derived closeEV: Boolean
    derived extendEV: Boolean
    derived retractEV: Boolean
    derived openPressure: Boolean
    derived closePressure: Boolean
    derived extendPressure: Boolean
    derived retractPressure: Boolean
    derived gearAtTarget: Boolean
    derived doorClosedSensor: Boolean
    derived doorOpenSensor: Boolean
    derived gearExtendedSensor: Boolean
    derived gearRetractedSensor: Boolean

definitions:
    function generalEV = phase != IDLE
    function openEV = phase = OPENING or phase = MOVING
    function closeEV = phase = CLOSING
    function extendEV = phase = MOVING and lastHandle = DOWN
    function retractEV = phase = MOVING and lastHandle = UP
    function openPressure = hydraulicAvailable and generalEV and openEV
    function closePressure = hydraulicAvailable and generalEV and closeEV
    function extendPressure = hydraulicAvailable and generalEV and extendEV
    function retractPressure = hydraulicAvailable and generalEV and retractEV
    function gearAtTarget = (lastHandle = DOWN and gear = GEAR_DOWN) or (lastHandle = UP and gear = GEAR_UP)
    function doorClosedSensor = door = DOOR_CLOSED
    function doorOpenSensor = door = DOOR_OPEN
    function gearExtendedSensor = gear = GEAR_DOWN
    function gearRetractedSensor = gear = GEAR_UP

    main rule r_Main =
        par
            lastHandle := handle
            if handle != lastHandle then
                if door = DOOR_OPEN and ((handle = DOWN and gear = GEAR_DOWN) or (handle = UP and gear = GEAR_UP)) then
                    phase := CLOSING
                else
                    phase := OPENING
                endif
            else
                switch phase
                    case IDLE: skip
                    case OPENING:
                        if door = DOOR_OPEN then
                            if gearAtTarget then
                                phase := CLOSING
                            else
                                if lastHandle = UP and not shockRelaxed then
                                    if gear = GEAR_DOWN then phase := CLOSING endif
                                else
                                    phase := MOVING
                                endif
                            endif
                        endif
                    case MOVING:
                        if gearAtTarget then phase := CLOSING endif
                    case CLOSING:
                        if door = DOOR_CLOSED then phase := SHUTDOWN endif
                    case SHUTDOWN: phase := IDLE
                endswitch
            endif
            // Counter-orders take effect before any further old-direction motion.
            if handle = lastHandle then
                par
                    if openPressure and doorAdvance and door != DOOR_OPEN then
                        if door = DOOR_CLOSED then door := DOOR_INTERMEDIATE
                        else door := DOOR_OPEN endif
                    endif
                    if closePressure and doorAdvance and door != DOOR_CLOSED then
                        if door = DOOR_OPEN then door := DOOR_INTERMEDIATE
                        else door := DOOR_CLOSED endif
                    endif
                    if door = DOOR_OPEN and gearAdvance then
                      par
                        if extendPressure and gear != GEAR_DOWN then
                            if gear = GEAR_UP then gear := GEAR_INTERMEDIATE
                            else gear := GEAR_DOWN endif
                        endif
                        if retractPressure and gear != GEAR_UP then
                            if gear = GEAR_DOWN then gear := GEAR_INTERMEDIATE
                            else gear := GEAR_UP endif
                        endif
                      endpar
                    endif
                endpar
            endif
        endpar

default init s0:
    function door = DOOR_CLOSED
    function gear = GEAR_DOWN
    function phase = IDLE
    function lastHandle = DOWN
