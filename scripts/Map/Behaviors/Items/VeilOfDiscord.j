function D0O takes nothing returns nothing
	call CNX(GetEnumUnit(),'A28E', 1, 20, 0)
	call CNX(GetEnumUnit(),'A28G', 1, 20,'B0EQ')
endfunction
function HWE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local group g = AllocationGroup(40)
	local real x = GetSpellTargetX()
	local real y = GetSpellTargetY()
	call SetAllPlayerAbilityUnavailable('A28E')
	call GroupEnumUnitsInRange(g, x, y, 625, Condition(function DDX))
	call ForGroup(g, function D0O)
	call DeallocateGroup(g)
	call DestroyEffect(AddSpecialEffect("war3mapImported\\DarkLightningNova.mdx", x, y))
	set whichUnit = null
	set g = null
endfunction
