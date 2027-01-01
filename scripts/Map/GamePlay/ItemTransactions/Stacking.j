function Z2X takes hashtable h, integer pk, integer ck returns boolean
	call RemoveSavedInteger(h, pk, ck)
	return true
endfunction
function Z3X takes unit Y1X, unit KKX, boolean Z4X, integer Z5X returns nothing
	local integer i = 0
	local item it
	local integer k = 0
	local integer Z6X = 0
	local integer j
	local player p = GetOwningPlayer(KKX)
	local integer Z7X
	local integer Z8X
	local string s
	call FlushChildHashtable(HY,'ITEM')
	loop
		set it = UnitItemInSlot(Y1X, i)
		if it != null and(GetItemPlayer(it) == p or GetPlayerSlotState(GetItemPlayer(it)) == PLAYER_SLOT_STATE_LEFT) then
			call SaveItemHandle(HY,'ITEM', k, it)
			call SaveInteger(HY,'ITEM', k, GetItemIndexEx(it))
			set k = k + 1
		endif
		set it = UnitItemInSlot(KKX, i)
		if it != null and(GetItemPlayer(it) == p or GetPlayerSlotState(GetItemPlayer(it)) == PLAYER_SLOT_STATE_LEFT) then
			call SaveItemHandle(HY,'ITEM', k, it)
			call SaveInteger(HY,'ITEM', k, GetItemIndexEx(it))
			set k = k + 1
		endif
		set i = i + 1
	exitwhen i > 5
	endloop
	set it = null
	if Z4X == false and k <= 6 then
		return
	endif
	set Z6X = k
	set k = 1
	if Z4X then
		set k = Z5X
	endif
	loop
		call SaveInteger(HY,'ITEM', 51, CombineIndex1[k])
		call SaveInteger(HY,'ITEM', 52, CombineIndex2[k])
		call SaveInteger(HY,'ITEM', 53, CombineIndex3[k])
		call SaveInteger(HY,'ITEM', 54, CombineIndex4[k])
		call SaveInteger(HY,'ITEM', 55, CombineIndex5[k])
		set Z8X = 0
		set Z7X = 0
		set i = 0
		if CombineIndex1[k]!= 0 then
			set Z7X = Z7X + 1
		endif
		if CombineIndex2[k]!= 0 then
			set Z7X = Z7X + 1
		endif
		if CombineIndex3[k]!= 0 then
			set Z7X = Z7X + 1
		endif
		if CombineIndex4[k]!= 0 then
			set Z7X = Z7X + 1
		endif
		if CombineIndex5[k]!= 0 then
			set Z7X = Z7X + 1
		endif
		loop
			set j = LoadInteger(HY,'ITEM', i)
			if j > 0 and LoadBoolean(HY,'ITEM', i) != true then
				if (j == LoadInteger(HY,'ITEM', 51) and Z2X(HY,'ITEM', 51)) or(j == LoadInteger(HY,'ITEM', 52) and Z2X(HY,'ITEM', 52)) or(j == LoadInteger(HY,'ITEM', 53) and Z2X(HY,'ITEM', 53)) or(j == LoadInteger(HY,'ITEM', 54) and Z2X(HY,'ITEM', 54)) or(j == LoadInteger(HY,'ITEM', 55) and Z2X(HY,'ITEM', 55)) then
					call SaveItemHandle(HY,'ITEM', 100 + Z8X, LoadItemHandle(HY,'ITEM', i))
					call SaveBoolean(HY,'ITEM', i, true)
					call SaveInteger(HY,'ITEM', 200+ Z8X, i)
					set Z8X = Z8X + 1
				endif
			endif
			set i = i + 1
		exitwhen i >= Z6X
		endloop
		if Z8X > 0 then
			set i = 100 
			loop
				if Z8X == Z7X then
					set it = LoadItemHandle(HY,'ITEM', i)
					if CombinedIndex[k]== Item_Bloodstone then
						call SaveInteger(HY,'ITEM', 300, 8)
					elseif CombinedIndex[k]== Item_DiffusalBladeLevel1Charged then
						call SaveInteger(HY,'ITEM', 300, 12)
					elseif CombinedIndex[k]== Item_DiffusalBladeLevel2Charged then
						call SaveInteger(HY,'ITEM', 300, 12)
					elseif CombinedIndex[k]== Item_MagicWand then
						if GetItemIndexEx(it) == Item_MagicStick then
							call SaveInteger(HY,'ITEM', 300, GetItemCharges(it))
						endif
					endif
					call RemoveItem(it)
				else
					call RemoveSavedBoolean(HY,'ITEM', LoadInteger(HY,'ITEM', 100 + i))
				endif
				call RemoveSavedHandle(HY,'ITEM', i)
				set i = i + 1
			exitwhen HaveSavedHandle(HY,'ITEM', i) == false
			endloop
		endif
		if Z8X == Z7X then
			if Z4X == false then
				set it = UnitAddItemById(KKX, ItemRealId[CombinedIndex[k]])
				if CombinedIndex[k]== Item_Bloodstone or CombinedIndex[k]== Item_MagicWand or CombinedIndex[k]== Item_DiffusalBladeLevel1Charged or CombinedIndex[k]== Item_DiffusalBladeLevel2Charged then
					if HaveSavedInteger(HY,'ITEM', 300) then
						call SetItemCharges(it, LoadInteger(HY,'ITEM', 300))
						call RemoveSavedInteger(HY,'ITEM', 300)
					endif
				endif
				call SetItemPlayer(it, p, true)
				call SetItemUserData(it, 0)
				call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIem\\AIemTarget.mdl", KKX, "origin"))
				set it = null
			else
				set it = CreateItem(ItemPowerUpId[CombinedIndex[k]], GetUnitX(KKX), GetUnitY(KKX))
				if CombinedIndex[k]== Item_Bloodstone or CombinedIndex[k]== Item_MagicWand or CombinedIndex[k]== Item_DiffusalBladeLevel1Charged or CombinedIndex[k]== Item_DiffusalBladeLevel2Charged then
					if HaveSavedInteger(HY,'ITEM', 300) then
						call SetItemCharges(it, LoadInteger(HY,'ITEM', 300))
						call RemoveSavedInteger(HY,'ITEM', 300)
					endif
				endif
				call SetItemPlayer(it, p, true)
				call SetItemUserData(it, 0)
				call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIem\\AIemTarget.mdl", KKX, "origin"))
				call UnitAddItem(KKX, it)
				set it = null
			endif
		endif
	exitwhen k >= CombineMaxIndex
		set k = k + 1
	endloop
endfunction
