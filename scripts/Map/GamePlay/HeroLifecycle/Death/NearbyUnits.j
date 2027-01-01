function TDX takes nothing returns boolean
	if (IsAliveNotStrucNotWard(GetFilterUnit())) and IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitIllusion(GetFilterUnit()) == false then
		if IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(E2V)) and GetItemOfTypeFromUnit(GetFilterUnit(), ItemRealId[Item_Bloodstone]) != null then
			call SetItemCharges(GetItemOfTypeFromUnit(GetFilterUnit(), ItemRealId[Item_Bloodstone]), GetItemCharges(GetItemOfTypeFromUnit(GetFilterUnit(), ItemRealId[Item_Bloodstone])) + 1)
		endif
	endif
	return false
endfunction
function TFX takes nothing returns boolean
	local item i
	local integer charges
	if E4V == 0 and(IsAliveNotStrucNotWard(GetFilterUnit())) and IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitIllusion(GetFilterUnit()) == false and IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(E3V)) then
		set i = GetItemOfTypeFromUnit(GetFilterUnit(), ItemRealId[Item_UrnOfShadows])
		if i != null then
			set E4V = E4V + 1
			set charges = GetItemCharges(i)
			if charges == 0 then
				set charges = 2
			else
				set charges = charges + 1
			endif
			call SetItemCharges(i, charges)
		endif
		set i = null
	endif
	set i = null
	return false
endfunction
function TGX takes unit u returns nothing
	local group g = AllocationGroup(12)
	set E2V = u
	call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 1625, Condition(function TDX))
	call DeallocateGroup(g)
	set g = null
endfunction

function TPX takes nothing returns boolean
	if (IsAliveNotStrucNotWard(GetFilterUnit())) and IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitIllusion(GetFilterUnit()) == false then
		if IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(E2V)) == false and GetItemOfTypeFromUnit(GetFilterUnit(), ItemRealId[Item_BladeOfTheReaper]) != null then
		endif
	endif
	return false
endfunction
function TQX takes unit u returns nothing
	local group g = AllocationGroup(13)
	set E2V = u
	call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 1625, Condition(function TPX))
	call DeallocateGroup(g)
	set g = null
endfunction
function TSX takes unit u returns nothing
	local group g = AllocationGroup(14)
	set E4V = 0
	set E3V = u
	call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 1425, Condition(function TFX))
	call DeallocateGroup(g)
	set E4V = 0
	set g = null
endfunction
