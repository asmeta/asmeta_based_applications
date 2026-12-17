asm LandingSetHealth
import ../StandardLibrary
signature:
 enum domain SensorChannel = {SENSORONE | SENSORTWO | SENSORTHREE}
 enum domain Handle = {UP | DOWN}
 enum domain Door = {CLOSED | OPENING | OPEN | CLOSING}
 enum domain Gear = {EXTENDED | EXTENDING | RETRACTED | RETRACTING}
 enum domain Phase = {IDLE | START | OPEN_DOOR | MOVE_GEAR | STOP_GEAR | CLOSE_DOOR | STOP_GENERAL}
 monitored now: Integer
 monitored doorBlocked: Boolean
 monitored gearBlocked: Boolean
 monitored handle: Handle
 monitored onGround: Boolean
 controlled door: Door
 controlled gear: Gear
 controlled phase: Phase
 controlled anomaly: Boolean
 controlled prevOpen: Boolean
 controlled prevClose: Boolean
 controlled prevExtend: Boolean
 controlled prevRetract: Boolean
 controlled startOpen: Integer
 controlled startClose: Integer
 controlled startExtend: Integer
 controlled startRetract: Integer
 derived generalEV: Boolean
 derived openEV: Boolean
 derived closeEV: Boolean
 derived extendEV: Boolean
 derived retractEV: Boolean
 derived doorCylinder: Door
 derived gearCylinder: Gear
 derived doorClosedSensor: SensorChannel -> Boolean
 derived doorOpenSensor: SensorChannel -> Boolean
 derived gearExtendedSensor: SensorChannel -> Boolean
 derived gearRetractedSensor: SensorChannel -> Boolean
 derived shockSensor: SensorChannel -> Boolean
 derived pressureSensor: SensorChannel -> Boolean
 derived handleSensor: SensorChannel -> Handle
 definitions:
 function doorClosedSensor($s in SensorChannel) = door = CLOSED
 function doorOpenSensor($s in SensorChannel) = door = OPEN
 function gearExtendedSensor($s in SensorChannel) = gear = EXTENDED
 function gearRetractedSensor($s in SensorChannel) = gear = RETRACTED
 function shockSensor($s in SensorChannel) = onGround
 function pressureSensor($s in SensorChannel) = generalEV
 function handleSensor($s in SensorChannel) = handle
 function generalEV = phase != IDLE
 function openEV = phase = OPEN_DOOR or phase = MOVE_GEAR or phase = STOP_GEAR
 function closeEV = phase = CLOSE_DOOR
 function extendEV = phase = MOVE_GEAR and handle = DOWN and (gear = RETRACTED or gear = EXTENDING or gear = RETRACTING)
 function retractEV = phase = MOVE_GEAR and handle = UP and not onGround and (gear = EXTENDED or gear = RETRACTING or gear = EXTENDING)
 function doorCylinder = door
 function gearCylinder = gear
 rule r_Controller =
 switch phase
 case IDLE:
  if (handle = UP and gear = EXTENDED) or (handle = DOWN and gear = RETRACTED) then phase := START endif
 case START: phase := OPEN_DOOR
 case OPEN_DOOR:
  if door = CLOSED or door = CLOSING then if not doorBlocked then door := OPENING endif
  else if door = OPENING then if not doorBlocked then door := OPEN endif
  else if door = OPEN then
   if (handle = UP and gear != RETRACTED and not onGround) or (handle = DOWN and gear != EXTENDED) then phase := MOVE_GEAR
   else phase := STOP_GEAR endif
  endif endif endif
 case MOVE_GEAR:
  if handle = UP and not onGround then
   if gear = RETRACTED then phase := STOP_GEAR
   else if gear = RETRACTING then if not gearBlocked then gear := RETRACTED endif else if not gearBlocked then gear := RETRACTING endif endif endif
  else if handle = DOWN then
   if gear = EXTENDED then phase := STOP_GEAR
   else if gear = EXTENDING then if not gearBlocked then gear := EXTENDED endif else if not gearBlocked then gear := EXTENDING endif endif endif
  else if gear = EXTENDED or gear = RETRACTED then phase := STOP_GEAR endif endif endif
 case STOP_GEAR:
  if (handle = UP and gear != RETRACTED and not onGround) or (handle = DOWN and gear != EXTENDED) then phase := MOVE_GEAR else phase := CLOSE_DOOR endif
 case CLOSE_DOOR:
  if (handle = UP and gear != RETRACTED and not onGround) or (handle = DOWN and gear != EXTENDED) then phase := OPEN_DOOR
  else if door = OPEN then if not doorBlocked then door := CLOSING endif else if door = CLOSING then if not doorBlocked then door := CLOSED endif else phase := STOP_GENERAL endif endif endif
 case STOP_GENERAL:
  if (handle = UP and gear != RETRACTED and not onGround) or (handle = DOWN and gear != EXTENDED) then phase := OPEN_DOOR else phase := IDLE endif
 endswitch
 main rule r_Main =
 par
  r_Controller[]
  prevOpen := openEV
  prevClose := closeEV
  prevExtend := extendEV
  prevRetract := retractEV
  if openEV and not prevOpen then startOpen := now endif
  if closeEV and not prevClose then startClose := now endif
  if extendEV and not prevExtend then startExtend := now endif
  if retractEV and not prevRetract then startRetract := now endif
  if (openEV and prevOpen and now - startOpen >= 7 and (doorClosedSensor(SENSORONE) or not doorOpenSensor(SENSORONE))) or
     (closeEV and prevClose and now - startClose >= 7 and (doorOpenSensor(SENSORONE) or not doorClosedSensor(SENSORONE))) or
     (retractEV and prevRetract and ((now - startRetract >= 7 and gearExtendedSensor(SENSORONE)) or (now - startRetract >= 10 and not gearRetractedSensor(SENSORONE)))) or
     (extendEV and prevExtend and ((now - startExtend >= 7 and gearRetractedSensor(SENSORONE)) or (now - startExtend >= 10 and not gearExtendedSensor(SENSORONE)))) then
   anomaly := true
  endif
 endpar
 default init s0:
 function door = CLOSED
 function gear = EXTENDED
 function phase = IDLE

 function anomaly = false
 function prevOpen = false
 function prevClose = false
 function prevExtend = false
 function prevRetract = false
 function startOpen = 0
 function startClose = 0
 function startExtend = 0
 function startRetract = 0
