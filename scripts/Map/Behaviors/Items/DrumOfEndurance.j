function DSO takes nothing returns nothing
	call CNX(GetEnumUnit(),'A1ZY', 1, 6,'B0DX')
endfunction
function HTE takes nothing returns nothing
	local unit whichUnit = GetTriggerUnit()
	local integer i = 0
	local boolean b = false
	local boolean C3O = false
	local integer charges
	local group g = AllocationGroup(36)
	call GroupEnumUnitsInRange(g, GetUnitX(whichUnit), GetUnitY(whichUnit), 925, Condition(function D0X))
	call ForGroup(g, function DSO)
	call DeallocateGroup(g)
	set g = null
	set whichUnit = null
endfunction
