asm LandingPlant
import ../StandardLibrary
signature:
 enum domain LandingSet = {FRONT | LEFT | RIGHT}
 enum domain Channel = {ONE | TWO | THREE}
 enum domain Door = {CLOSED | OPENING | OPEN | CLOSING}
 enum domain Gear = {EXTENDED | EXTENDING | RETRACTED | RETRACTING}
 monitored generalOrder: Boolean
 monitored switchClosed: Boolean
 monitored openOrder: Boolean
 monitored closeOrder: Boolean
 monitored extendOrder: Boolean
 monitored retractOrder: Boolean
 monitored onGround: LandingSet -> Boolean
 controlled door: LandingSet -> Door
 controlled gear: LandingSet -> Gear
 derived pressure: Boolean
 derived openPressure: Boolean
 derived closePressure: Boolean
 derived extendPressure: Boolean
 derived retractPressure: Boolean
 derived doorCylinder: LandingSet -> Door
 derived gearCylinder: LandingSet -> Gear
 derived doorClosedSensor: Prod(LandingSet,Channel) -> Boolean
 derived doorOpenSensor: Prod(LandingSet,Channel) -> Boolean
 derived gearExtendedSensor: Prod(LandingSet,Channel) -> Boolean
 derived gearRetractedSensor: Prod(LandingSet,Channel) -> Boolean
 derived shockSensor: Prod(LandingSet,Channel) -> Boolean
 derived pressureSensor: Channel -> Boolean
 derived switchSensor: Channel -> Boolean
 definitions:
 function pressure = generalOrder and switchClosed
 function openPressure = pressure and openOrder
 function closePressure = pressure and closeOrder
 function extendPressure = pressure and extendOrder
 function retractPressure = pressure and retractOrder
 function doorCylinder($x in LandingSet) = door($x)
 function gearCylinder($x in LandingSet) = gear($x)
 function doorClosedSensor($x in LandingSet,$c in Channel) = door($x) = CLOSED
 function doorOpenSensor($x in LandingSet,$c in Channel) = door($x) = OPEN
 function gearExtendedSensor($x in LandingSet,$c in Channel) = gear($x) = EXTENDED
 function gearRetractedSensor($x in LandingSet,$c in Channel) = gear($x) = RETRACTED
 function shockSensor($x in LandingSet,$c in Channel) = onGround($x)
 function pressureSensor($c in Channel) = pressure
 function switchSensor($c in Channel) = switchClosed
 main rule r_Main =
  forall $x in LandingSet do
   par
    if openPressure and not closePressure then
     if door($x) = CLOSED or door($x) = CLOSING then door($x) := OPENING
     else if door($x) = OPENING then door($x) := OPEN endif endif
    else if closePressure and not openPressure then
     if door($x) = OPEN or door($x) = OPENING then door($x) := CLOSING
     else if door($x) = CLOSING then door($x) := CLOSED endif endif
    endif endif
    if extendPressure and not retractPressure then
     if gear($x) = RETRACTED or gear($x) = RETRACTING then gear($x) := EXTENDING
     else if gear($x) = EXTENDING then gear($x) := EXTENDED endif endif
    else if retractPressure and not extendPressure then
     if gear($x) = EXTENDED or gear($x) = EXTENDING then gear($x) := RETRACTING
     else if gear($x) = RETRACTING then gear($x) := RETRACTED endif endif
    endif endif
   endpar
 default init s0:
 function door($x in LandingSet) = CLOSED
 function gear($x in LandingSet) = EXTENDED
