function AYO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h,'|')
	local integer i = 1
	local integer array AZO
	local integer array charges
	local integer A_O = LoadInteger(HY, h, 125)
	set AZO[1] = LoadInteger(HY, h,106)
	set AZO[2] = LoadInteger(HY, h, 107)
	set AZO[3] = LoadInteger(HY, h,108)
	set AZO[4] = LoadInteger(HY, h,109)
	set AZO[5] = LoadInteger(HY, h, 110)
	set AZO[6] = LoadInteger(HY, h,111)
	set charges[1] = LoadInteger(HY, h,112)
	set charges[2] = LoadInteger(HY, h,'q')
	set charges[3] = LoadInteger(HY, h, 114)
	set charges[4] = LoadInteger(HY, h, 115)
	set charges[5] = LoadInteger(HY, h, 116)
	set charges[6] = LoadInteger(HY, h, 117)
	call DisableTrigger(UnitManipulatItemTrig)
	if GetTriggerEvalCount(t) == 1 then
		call UnitAddAbility(u, A_O)
		if W3[GetPlayerId(GetOwningPlayer(u))]== false then
			call UnitRemoveType(u, UNIT_TYPE_PEON)
		else
			call UnitAddType(u, UNIT_TYPE_PEON)
		endif
	else
		loop
			if AZO[i]> 0 then
				set TempItem = CreateItem(AZO[i], GetUnitX(u), GetUnitY(u))
				call UnitAddItem(u, TempItem)
				call SetItemPlayer(TempItem, LoadPlayerHandle(HY, h, 117+ i), false)
				call SetItemUserData(TempItem, 1)
				if charges[i]> 0 then
					call SetItemCharges(TempItem, charges[i])
				endif
			endif
			set i = i + 1
		exitwhen i > 6
		endloop
		if W3[GetPlayerId(GetOwningPlayer(u))]== false then
			call UnitRemoveType(u, UNIT_TYPE_PEON)
		else
			call UnitAddType(u, UNIT_TYPE_PEON)
		endif
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	call EnableTrigger(UnitManipulatItemTrig)
	call UnitMakeAbilityPermanent(u, true,'A29M')
	call UnitMakeAbilityPermanent(u, true,'A413')
	set t = null
	set u = null
	return false
endfunction
function A0O takes integer id returns boolean
	return id == Item_AncientTangoOfEssifation or id == Item_HealingSalve or id == Item_ClarityPotion
endfunction
function A1O takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit A2O =(LoadUnitHandle(HY, h, 2))
	local integer A3O = GetUnitTypeId(A2O)
	local real x = GetUnitX(A2O)
	local real y = GetUnitY(A2O)
	local item A4O
	local item A5O
	local item A6O
	local item A7O
	local item A8O
	local item A9O
	local player p0
	local player p1
	local player p2
	local player p3
	local player p4
	local player p5
	local integer NVO
	local integer NEO
	local integer NXO
	local integer NOO
	local integer NRO
	local integer NIO
	local integer NAO =-1
	local integer NNO =-1
	local integer NBO =-1
	local integer NCO =-1
	local integer NDO =-1
	local integer NFO =-1
	local integer A_O
	local item whichItem
	local integer i
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	if A2O == null or IsUnitDeath(A2O) then
		set t = null
		set A2O = null
		return false
	endif
	set t = CreateTrigger()
	set h = GetHandleId(t)
	set A4O = UnitItemInSlot(A2O, 0)
	set A5O = UnitItemInSlot(A2O, 1)
	set A6O = UnitItemInSlot(A2O, 2)
	set A7O = UnitItemInSlot(A2O, 3)
	set A8O = UnitItemInSlot(A2O, 4)
	set A9O = UnitItemInSlot(A2O, 5)
	set NVO = GetItemTypeId(A4O)
	set NEO = GetItemTypeId(A5O)
	set NXO = GetItemTypeId(A6O)
	set NOO = GetItemTypeId(A7O)
	set NRO = GetItemTypeId(A8O)
	set NIO = GetItemTypeId(A9O)
	set p0 = GetItemPlayer(A4O)
	set p1 = GetItemPlayer(A5O)
	set p2 = GetItemPlayer(A6O)
	set p3 = GetItemPlayer(A7O)
	set p4 = GetItemPlayer(A8O)
	set p5 = GetItemPlayer(A9O)
	set whichItem = A4O
	set i = GetItemIndexEx(whichItem)
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(i) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(i)) then
		set NAO = GetItemCharges(whichItem)
	endif
	set whichItem = A5O
	set i = GetItemIndexEx(whichItem)
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(i) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(i)) then
		set NNO = GetItemCharges(whichItem)
	endif
	set whichItem = A6O
	set i = GetItemIndexEx(whichItem)
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(i) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(i)) then
		set NBO = GetItemCharges(whichItem)
	endif
	set whichItem = A7O
	set i = GetItemIndexEx(whichItem)
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(i) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(i)) then
		set NCO = GetItemCharges(whichItem)
	endif
	set whichItem = A8O
	set i = GetItemIndexEx(whichItem)
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(i) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(i)) then
		set NDO = GetItemCharges(whichItem)
	endif
	set whichItem = A9O
	set i = GetItemIndexEx(whichItem)
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(i) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(i)) then
		set NFO = GetItemCharges(whichItem)
	endif
	call SilentRemoveItem(A4O)
	call SilentRemoveItem(A5O)
	call SilentRemoveItem(A6O)
	call SilentRemoveItem(A7O)
	call SilentRemoveItem(A8O)
	call SilentRemoveItem(A9O)
	//	if A3O =='np00'then
	//		set A_O ='S020'
	if A3O =='n00I' then
		set A_O ='S009'
	elseif A3O =='n022' then
		set A_O ='S00V'
	elseif A3O =='n021' then
		set A_O ='S00C'
	elseif A3O =='n023' then
		set A_O ='S00E'
	elseif A3O =='n024' then
		set A_O ='S00B'
	elseif A3O =='n025' then
		set A_O ='S00F'
	elseif A3O =='n0KY' then
		set A_O ='S00W'
	elseif A3O =='n0KZ' then
		set A_O ='S00Y'
	elseif A3O =='n0L0' then
		set A_O ='S00X'
	elseif A3O =='n0L1' then
		set A_O ='S00D'
	elseif A3O =='n0LE' then
		set A_O ='S01F'
	elseif A3O =='n0M4' then
		set A_O ='S015'
	elseif A3O =='np00' then
		set A_O ='S015'
	endif
	if GetRandomInt(1, 10) == 1 then
		set A_O ='S00G'
	endif
	if GetRandomInt(1, 10)< 3 then
		set A_O ='S016'
	endif
	if GetRandomInt(0, 50)< 3 then
		set A_O ='S0JH'
	endif
	if A3O =='n00M' then
		set A_O ='S00L'
	elseif A3O =='n0LS' then
		set A_O ='S00L'
	elseif A3O =='n0HV' then
		set A_O ='S00F'
	endif
	if A3O =='e01H' then
		set A_O ='S012'
	elseif A3O =='e01Z' then
		set A_O ='S010'
	elseif A3O =='e02R' then
		set A_O ='S014'
	elseif A3O =='e02T' then
		set A_O ='S011'
	elseif A3O =='e02S' then
		set A_O ='S017'
	elseif A3O =='e030' then
		set A_O ='S0SV'
	elseif A3O =='np01' then
		set A_O ='S013'
	endif
	call SavePlayerHandle(HY, h, 118,(p0))
	call SavePlayerHandle(HY, h, 119,(p1))
	call SavePlayerHandle(HY, h, 120,(p2))
	call SavePlayerHandle(HY, h, 121,(p3))
	call SavePlayerHandle(HY, h,'z',(p4))
	call SavePlayerHandle(HY, h,'{',(p5))
	call SaveInteger(HY, h,106,(NVO))
	call SaveInteger(HY, h, 107,(NEO))
	call SaveInteger(HY, h,108,(NXO))
	call SaveInteger(HY, h,109,(NOO))
	call SaveInteger(HY, h, 110,(NRO))
	call SaveInteger(HY, h,111,(NIO))
	call SaveInteger(HY, h,112,(NAO))
	call SaveInteger(HY, h,'q',(NNO))
	call SaveInteger(HY, h, 114,(NBO))
	call SaveInteger(HY, h, 115,(NCO))
	call SaveInteger(HY, h, 116,(NDO))
	call SaveInteger(HY, h, 117,(NFO))
	call SaveUnitHandle(HY, h,'|',(A2O))
	call SaveInteger(HY, h, 125,(A_O))
	call TriggerRegisterTimerEvent(t, .05, true)
	call TriggerAddCondition(t, Condition(function AYO))
	set t = null
	set A2O = null
	set A4O = null
	set A5O = null
	set A6O = null
	set A7O = null
	set A8O = null
	set A9O = null
	set p0 = null
	set p1 = null
	set p2 = null
	set p3 = null
	set p4 = null
	set p5 = null
	set whichItem = null
	return false
endfunction
function GQE takes nothing returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call TriggerRegisterTimerEvent(t, .05, false)
	call TriggerAddCondition(t, Condition(function A1O))
	call SaveUnitHandle(HY, h, 2,(GetTriggerUnit()))
	set t = null
endfunction
