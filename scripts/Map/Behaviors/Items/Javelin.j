function ILO takes unit DKD returns boolean
	return false
endfunction
function IMO takes nothing returns nothing
	local unit IPO = GetAttacker()
	local integer IQO = UnitInventorySize(IPO)
	local integer x = 0
	local item i
	loop
	exitwhen x > IQO
		set i = UnitItemInSlot(IPO, x)
		if GetItemIndex(i) == Item_Javelin and GetUnitPseudoRandom(IPO,'JAVL', 20) and IsUnitCloaked(IPO) == false then
			if IsUnitSpiritBear(IPO) then
				if ILO(IPO) == false then
					if not IsUnitWard(GetTriggerUnit()) then
						call UnitDamageTargetEx(IPO, GetTriggerUnit(), 2, 40)
					endif
				endif
			else
				if not IsUnitWard(GetTriggerUnit()) then
					call UnitDamageTargetEx(IPO, GetTriggerUnit(), 2, 40)
				endif
			endif
		endif
		set x = x + 1
	endloop
	set i = null
	set IPO = null
endfunction
