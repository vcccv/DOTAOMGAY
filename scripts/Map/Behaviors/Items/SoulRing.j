function DNO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local real DBO =(LoadReal(HY, h, 529))
	local real DCO =(LoadReal(HY, h, 530))
	local real DDO = GetUnitState(whichUnit, UNIT_STATE_MANA)
	local real DFO = GetUnitState(whichUnit, UNIT_STATE_MAX_MANA)
	local real DGO =(LoadReal(HY, h, 668))
	local real DHO = GetUnitStatePercent(whichUnit, UNIT_STATE_MANA, UNIT_STATE_MAX_MANA)
	local real DJO =(DGO -DHO)/  100 
	if GetTriggerEventId() == EVENT_WIDGET_DEATH then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	elseif GetTriggerEvalCount(t) == 20 * 10 then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
		if DBO < 150 then
			call SetUnitState(whichUnit, UNIT_STATE_MANA, DDO -( 150-DBO -DCO))
		endif
	else
		if DJO > 0 then
			set DBO = DBO + DJO * DFO
			if DCO > 0 then
				if DJO * DFO > DCO then
					call SetUnitState(whichUnit, UNIT_STATE_MANA, DDO + DCO)
					set DCO = 0
				else
					if DCO >(DFO -DDO) then
						set DCO = DCO -(DFO -DDO)
						call SetUnitState(whichUnit, UNIT_STATE_MANA, DFO)
					else
						set DCO = DCO -DJO * DFO
						call SetUnitState(whichUnit, UNIT_STATE_MANA, DDO + DJO * DFO)
					endif
				endif
			endif
		endif
		set DGO = DHO
		call SaveReal(HY, h, 668,((DGO)* 1.))
		call SaveReal(HY, h, 529,((DBO)* 1.))
		call SaveReal(HY, h, 530,((DCO)* 1.))
	endif
	set t = null
	set whichUnit = null
	return false
endfunction
function HJE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local real DKO = GetWidgetLife(whichUnit)
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local real DDO = GetUnitState(whichUnit, UNIT_STATE_MANA)
	if DKO > 151 then
		call SetWidgetLife(whichUnit, DKO  -150)
	else
		call SetWidgetLife(whichUnit, 1)
	endif
	call AttachEffectUntilDeathOrTimeout("Abilities\\Spells\\Orc\\SpiritLink\\SpiritLinkZapTarget.mdl", whichUnit, "origin", 2)
	call SetUnitState(whichUnit, UNIT_STATE_MANA, DDO + 150)
	call TriggerRegisterTimerEvent(t, .05, true)
	call TriggerRegisterDeathEvent(t, whichUnit)
	call TriggerAddCondition(t, Condition(function DNO))
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	call SaveReal(HY, h, 242,((GetUnitState(whichUnit, UNIT_STATE_MANA))* 1.))
	call SaveReal(HY, h, 529,(0 * 1.))
	call SaveReal(HY, h, 668,((GetUnitStatePercent(whichUnit, UNIT_STATE_MANA, UNIT_STATE_MAX_MANA))* 1.))
	if (DDO + 150)> GetUnitState(whichUnit, UNIT_STATE_MAX_MANA) then
		call SaveReal(HY, h, 530,(((DDO + 150)-GetUnitState(whichUnit, UNIT_STATE_MAX_MANA))* 1.))
	endif
	set whichUnit = null
	set t = null
endfunction
