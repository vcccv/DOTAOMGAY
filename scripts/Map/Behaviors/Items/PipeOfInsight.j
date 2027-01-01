function BMO takes nothing returns nothing
	if ((LoadInteger(HY,(GetHandleId((GetEnumUnit()))),(4278))) == 1) then
		call InterfaceErrorForPlayer(GetOwningPlayer(GetEnumUnit()), GetObjectName('n02M'))
	else
		if IsUnitType(GetEnumUnit(), UNIT_TYPE_HERO) then
			call StartTimedUnitFlag(GetEnumUnit(), 4278, 50)
		endif
		if GetUnitAbilityLevel(GetEnumUnit(),'B0BT') == 0 and GetUnitAbilityLevel(GetEnumUnit(),'B0BU') == 0 then
			call IssueTargetOrderById(DCV, 852186, GetEnumUnit())
		endif
	endif
endfunction
function BPO takes nothing returns boolean
	return IsUnitAlly(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit())
endfunction
function HFE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local group g = AllocationGroup(27)
	set DCV = CreateUnit(GetOwningPlayer(whichUnit),'e00E', GetUnitX(whichUnit), GetUnitY(whichUnit), 0)
	call UnitAddAbility(DCV,'A1EV')
	call GroupEnumUnitsInRange(g, GetUnitX(whichUnit), GetUnitY(whichUnit), 525, Condition(function BPO))
	call ForGroup(g, function BMO)
	call DeallocateGroup(g)
	set whichUnit = null
	set g = null
endfunction
