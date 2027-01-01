function CAO takes nothing returns nothing
	local unit targetUnit = GetEnumUnit()
	local group CNO = DFV
	local unit whichUnit = DGV
	if IsUnitInGroup(targetUnit, CNO) == false then
		call GroupAddUnit(CNO, targetUnit)
		call IssueTargetOrderById(DHV, 852075, targetUnit)
		call UnitDamageTargetEx(whichUnit, targetUnit, 1, 200)
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\FrostNova\\FrostNovaTarget.mdl", targetUnit, "origin"))
	endif
	set targetUnit = null
	set CNO = null
	set whichUnit = null
endfunction
function CBO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local unit dummyCaster =(LoadUnitHandle(HY, h, 19))
	local group CNO =(LoadGroupHandle(HY, h, 133))
	local real d
	local real x
	local real x0 = GetUnitX(whichUnit)
	local real y
	local real y0 = GetUnitY(whichUnit)
	local group g = AllocationGroup(31)
	local integer count = GetTriggerEvalCount(t)
	local integer i
	call SetUnitX(dummyCaster, GetUnitX(whichUnit))
	call SetUnitY(dummyCaster, GetUnitY(whichUnit))
	set DFV = CNO
	set DGV = whichUnit
	set DHV =(LoadUnitHandle(HY, h, 132))
	if GetTriggerEvalCount(t)> 33 then
		call KillUnit(dummyCaster)
		call DeallocateGroup(CNO)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		set d = count * 21
		set i = 0
		loop
		exitwhen i > 36
			set x = x0 + d * Cos(360 * i / 36 * bj_DEGTORAD)
			set y = y0 + d * Sin(360 * i / 36 * bj_DEGTORAD)
			set TempUnit = whichUnit
			call GroupEnumUnitsInRange(g, x, y, 150, Condition(function DGX))
			call ForGroup(g, function CAO)
			set i = i + 1
		endloop
	endif
	call DeallocateGroup(g)
	set t = null
	set dummyCaster = null
	set CNO = null
	set whichUnit = null
	set g = null
	return false
endfunction

function G3E takes nothing returns nothing
	local unit trigUnit = GetTriggerUnit()
	local real x = GetUnitX(trigUnit)
	local real y = GetUnitY(trigUnit)
	local group CNO = AllocationGroup(32)
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local unit dummyCaster = CreateUnit(GetOwningPlayer(trigUnit),'h091', x, y, 0)
	local unit CFO = CreateUnit(GetOwningPlayer(trigUnit),'e00E', GetUnitX(trigUnit), GetUnitY(trigUnit), 0)
	call UnitAddAbility(CFO,'A0T0')
	call SaveGroupHandle(HY, h, 133,(CNO))
	call SaveUnitHandle(HY, h, 19,(dummyCaster))
	call SaveUnitHandle(HY, h, 132,(CFO))
	call SaveUnitHandle(HY, h, 2,(trigUnit))
	call TriggerRegisterTimerEvent(t, .06, true)
	call TriggerAddCondition(t, Condition(function CBO))
	call UnitRemoveBEimAbility(trigUnit)
	set t = null
	set CNO = null
	set dummyCaster = null
	set CFO = null
	set trigUnit = null
endfunction
