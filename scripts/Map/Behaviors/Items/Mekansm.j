function BLO takes nothing returns nothing
	if ((LoadInteger(HY,(GetHandleId((GetEnumUnit()))),(4258))) == 1) then
		call InterfaceErrorForPlayer(GetOwningPlayer(GetEnumUnit()), GetObjectName('n02M') + " " + GetUnitName(GetEnumUnit()) + " " + GetObjectName('n02S'))
	else
		if IsUnitType(GetEnumUnit(), UNIT_TYPE_HERO) then
			call StartTimedUnitFlag(GetEnumUnit(), 4258, 25)
		endif
		call SetWidgetLife(GetEnumUnit(), GetWidgetLife(GetEnumUnit()) + 250)
	endif
endfunction
function GZE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local group g = AllocationGroup(26)
	call GroupEnumUnitsInRange(g, GetUnitX(whichUnit), GetUnitY(whichUnit), 925, Condition(function D1X))
	call ForGroup(g, function BLO)
	call DeallocateGroup(g)
	set whichUnit = null
	set g = null
endfunction
