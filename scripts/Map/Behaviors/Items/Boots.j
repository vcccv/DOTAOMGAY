function I7O takes nothing returns boolean
	local unit 	  whichUnit = GetTriggerUnit()
	local integer level     = 1
	local integer id        ='EUL1'
	if GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_DisabledTranquilBoots]) != null then
		set level = 4
	endif
	if GZX(whichUnit, ItemRealId[Item_BootsOfSpeed], GetManipulatedItem()) != null then
		set level = 2
	endif
	if GZX(whichUnit, ItemRealId[Item_PhaseBoots], GetManipulatedItem()) != null then
		set level = 2
	endif
	if GZX(whichUnit, ItemRealId[Item_PowerTreadsAgility], GetManipulatedItem()) != null or GZX(whichUnit, ItemRealId[Item_PowerTreadsStrength], GetManipulatedItem()) != null or GZX(whichUnit, ItemRealId[Item_PowerTreadsIntelligence], GetManipulatedItem()) != null then
		set level = 2
	endif
	if GZX(whichUnit, ItemRealId[Item_ArcaneBoots], GetManipulatedItem()) != null then
		set level = 3
	endif
	if GZX(whichUnit, ItemRealId[Item_TranquilBoots], GetManipulatedItem()) != null then
		set id ='EUL2'
		set level = 1
	endif
	if GZX(whichUnit, ItemRealId[Item_BootsOfTravel], GetManipulatedItem()) != null then
		set id ='EUL2'
		set level = 2
	endif
	if GZX(whichUnit, ItemRealId[Item_EulScepterOfDivinity], GetManipulatedItem()) != null then
		call UnitAddPermanentAbility(whichUnit, id)
		call SetUnitAbilityLevel(whichUnit, id, level)
	else
		call UnitRemoveAbility(whichUnit,'EUL1')
		call UnitRemoveAbility(whichUnit,'EUL2')
	endif
	set whichUnit = null
	return false
endfunction
function I9O takes nothing returns boolean
	local unit whichUnit = GetTriggerUnit()
	local integer level = 1
	local integer id ='EUL1'
	if GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_DisabledTranquilBoots]) != null then
		set level = 4
	endif
	if GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_BootsOfSpeed]) != null then
		set level = 2
	endif
	if GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_PhaseBoots]) != null then
		set level = 2
	endif
	if GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_PowerTreadsAgility]) != null or GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_PowerTreadsStrength]) != null or GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_PowerTreadsIntelligence]) != null then
		set level = 2
	endif
	if GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_ArcaneBoots]) != null then
		set level = 3
	endif
	if GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_TranquilBoots]) != null then
		set level = 1
		set id ='EUL2'
	endif
	if GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_BootsOfTravel]) != null then
		set level = 2
		set id ='EUL2'
	endif
	if GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_EulScepterOfDivinity]) != null then
		call UnitAddPermanentAbility(whichUnit, id)
		call SetUnitAbilityLevel(whichUnit, id, level)
	endif
	set whichUnit = null
	return false
endfunction
