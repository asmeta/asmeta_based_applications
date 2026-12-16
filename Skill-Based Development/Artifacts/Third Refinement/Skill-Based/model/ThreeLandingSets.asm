asm ThreeLandingSets
import ../../../STDL/StandardLibrary
signature:
 enum domain LandingSet = {FRONT | LEFT | RIGHT}
 enum domain Handle = {UP | DOWN}
 enum domain Door = {CLOSED | OPENING | OPEN | CLOSING}
 enum domain Gear = {EXTENDED | EXTENDING | RETRACTED | RETRACTING}
 enum domain Phase = {IDLE | START | OPEN_DOOR | MOVE_GEAR | STOP_GEAR | CLOSE_DOOR | STOP_GENERAL}
 monitored handle: Handle
 monitored onGround: LandingSet -> Boolean
 controlled door: LandingSet -> Door
 controlled gear: LandingSet -> Gear
 controlled phase: Phase
 derived generalEV: Boolean
 derived openEV: Boolean
 derived closeEV: Boolean
 derived extendEV: Boolean
 derived retractEV: Boolean
 derived doorCylinder: LandingSet -> Door
 derived gearCylinder: LandingSet -> Gear
 definitions:
 function generalEV = phase != IDLE
 function openEV = phase = OPEN_DOOR or phase = MOVE_GEAR or phase = STOP_GEAR
 function closeEV = phase = CLOSE_DOOR
 function extendEV = phase = MOVE_GEAR and handle = DOWN and (gear(FRONT) = RETRACTED or gear(FRONT) = EXTENDING or gear(FRONT) = RETRACTING)
 function retractEV = phase = MOVE_GEAR and handle = UP and (not onGround(FRONT) and not onGround(LEFT) and not onGround(RIGHT)) and (gear(FRONT) = EXTENDED or gear(FRONT) = RETRACTING or gear(FRONT) = EXTENDING)
 function doorCylinder($s in LandingSet) = door($s)
 function gearCylinder($s in LandingSet) = gear($s)
 main rule r_Main =
 switch phase
 case IDLE:
  if (handle = UP and gear(FRONT) = EXTENDED) or (handle = DOWN and gear(FRONT) = RETRACTED) then phase := START endif
 case START: phase := OPEN_DOOR
 case OPEN_DOOR:
  if door(FRONT) = CLOSED or door(FRONT) = CLOSING then forall $x0 in LandingSet do door($x0) := OPENING
  else if door(FRONT) = OPENING then forall $x1 in LandingSet do door($x1) := OPEN
  else if door(FRONT) = OPEN then
   if (handle = UP and gear(FRONT) != RETRACTED and (not onGround(FRONT) and not onGround(LEFT) and not onGround(RIGHT))) or (handle = DOWN and gear(FRONT) != EXTENDED) then phase := MOVE_GEAR
   else phase := STOP_GEAR endif
  endif endif endif
 case MOVE_GEAR:
  if handle = UP and (not onGround(FRONT) and not onGround(LEFT) and not onGround(RIGHT)) then
   if gear(FRONT) = RETRACTED then phase := STOP_GEAR
   else if gear(FRONT) = RETRACTING then forall $x2 in LandingSet do gear($x2) := RETRACTED else forall $x3 in LandingSet do gear($x3) := RETRACTING endif endif
  else if handle = DOWN then
   if gear(FRONT) = EXTENDED then phase := STOP_GEAR
   else if gear(FRONT) = EXTENDING then forall $x4 in LandingSet do gear($x4) := EXTENDED else forall $x5 in LandingSet do gear($x5) := EXTENDING endif endif
  else if gear(FRONT) = EXTENDED or gear(FRONT) = RETRACTED then phase := STOP_GEAR endif endif endif
 case STOP_GEAR:
  if (handle = UP and gear(FRONT) != RETRACTED and (not onGround(FRONT) and not onGround(LEFT) and not onGround(RIGHT))) or (handle = DOWN and gear(FRONT) != EXTENDED) then phase := MOVE_GEAR else phase := CLOSE_DOOR endif
 case CLOSE_DOOR:
  if (handle = UP and gear(FRONT) != RETRACTED and (not onGround(FRONT) and not onGround(LEFT) and not onGround(RIGHT))) or (handle = DOWN and gear(FRONT) != EXTENDED) then phase := OPEN_DOOR
  else if door(FRONT) = OPEN then forall $x6 in LandingSet do door($x6) := CLOSING else if door(FRONT) = CLOSING then forall $x7 in LandingSet do door($x7) := CLOSED else phase := STOP_GENERAL endif endif endif
 case STOP_GENERAL:
  if (handle = UP and gear(FRONT) != RETRACTED and (not onGround(FRONT) and not onGround(LEFT) and not onGround(RIGHT))) or (handle = DOWN and gear(FRONT) != EXTENDED) then phase := OPEN_DOOR else phase := IDLE endif
 endswitch
 default init s0:
 function door($s in LandingSet) = CLOSED
 function gear($s in LandingSet) = EXTENDED
 function phase = IDLE
