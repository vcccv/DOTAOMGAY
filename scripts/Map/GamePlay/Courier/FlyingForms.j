function NGO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit NHO =(LoadUnitHandle(HY, h,'|'))
	local integer A_O =(LoadInteger(HY, h, 125))
	local integer NVO =(LoadInteger(HY, h,106))
	local integer NEO =(LoadInteger(HY, h, 107))
	local integer NXO =(LoadInteger(HY, h,108))
	local integer NOO =(LoadInteger(HY, h,109))
	local integer NRO =(LoadInteger(HY, h, 110))
	local integer NIO =(LoadInteger(HY, h,111))
	local player p0 =(LoadPlayerHandle(HY, h, 118))
	local player p1 =(LoadPlayerHandle(HY, h, 119))
	local player p2 =(LoadPlayerHandle(HY, h, 120))
	local player p3 =(LoadPlayerHandle(HY, h, 121))
	local player p4 =(LoadPlayerHandle(HY, h,'z'))
	local player p5 =(LoadPlayerHandle(HY, h,'{'))
	local integer NAO =(LoadInteger(HY, h,112))
	local integer NNO =(LoadInteger(HY, h,'q'))
	local integer NBO =(LoadInteger(HY, h, 114))
	local integer NCO =(LoadInteger(HY, h, 115))
	local integer NDO =(LoadInteger(HY, h, 116))
	local integer NFO =(LoadInteger(HY, h, 117))
	call DisableTrigger(UnitManipulatItemTrig)
	if GetTriggerEvalCount(t) == 1 then
		call UnitAddAbility(NHO, A_O)
		if W3[GetPlayerId(GetOwningPlayer(NHO))]== false then
			call UnitRemoveType(NHO, UNIT_TYPE_PEON)
		else
			call UnitAddType(NHO, UNIT_TYPE_PEON)
		endif
	else
		if NVO > 0 then
			set TempItem = CreateItem(NVO, GetUnitX(NHO), GetUnitY(NHO))
			call UnitAddItem(NHO, TempItem)
			call SetItemPlayer(TempItem, p0, false)
			call SetItemUserData(TempItem, 1)
		endif
		if NAO > 0 then
			call SetItemCharges(TempItem, NAO)
		endif
		if NEO > 0 then
			set TempItem = CreateItem(NEO, GetUnitX(NHO), GetUnitY(NHO))
			call UnitAddItem(NHO, TempItem)
			call SetItemPlayer(TempItem, p1, false)
			call SetItemUserData(TempItem, 1)
		endif
		if NNO > 0 then
			call SetItemCharges(TempItem, NNO)
		endif
		if NXO > 0 then
			set TempItem = CreateItem(NXO, GetUnitX(NHO), GetUnitY(NHO))
			call UnitAddItem(NHO, TempItem)
			call SetItemPlayer(TempItem, p2, false)
			call SetItemUserData(TempItem, 1)
		endif
		if NBO > 0 then
			call SetItemCharges(TempItem, NBO)
		endif
		if NOO > 0 then
			set TempItem = CreateItem(NOO, GetUnitX(NHO), GetUnitY(NHO))
			call UnitAddItem(NHO, TempItem)
			call SetItemPlayer(TempItem, p3, false)
			call SetItemUserData(TempItem, 1)
		endif
		if NCO > 0 then
			call SetItemCharges(TempItem, NCO)
		endif
		if NRO > 0 then
			set TempItem = CreateItem(NRO, GetUnitX(NHO), GetUnitY(NHO))
			call UnitAddItem(NHO, TempItem)
			call SetItemPlayer(TempItem, p4, false)
			call SetItemUserData(TempItem, 1)
		endif
		if NDO > 0 then
			call SetItemCharges(TempItem, NDO)
		endif
		if NIO > 0 then
			set TempItem = CreateItem(NIO, GetUnitX(NHO), GetUnitY(NHO))
			call UnitAddItem(NHO, TempItem)
			call SetItemPlayer(TempItem, p5, false)
			call SetItemUserData(TempItem, 1)
		endif
		if NFO > 0 then
			call SetItemCharges(TempItem, NFO)
		endif
		if W3[GetPlayerId(GetOwningPlayer(NHO))]== false then
			call UnitRemoveType(NHO, UNIT_TYPE_PEON)
		else
			call UnitAddType(NHO, UNIT_TYPE_PEON)
		endif
		call SetUnitFlyHeight(NHO, 240, 0)
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	endif
	call EnableTrigger(UnitManipulatItemTrig)
	set t = null
	set NHO = null
	set p0 = null
	set p1 = null
	set p2 = null
	set p3 = null
	set p4 = null
	set p5 = null
	return false
endfunction
function NJO takes unit A2O returns nothing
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
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local integer A_O
	local item whichItem
	local integer i
	local item NKO
	set i = 0
	loop
	exitwhen i > 5
		set NKO = UnitItemInSlot(A2O, i)
		if GetItemIndexEx(NKO) == Item_GemOfTrueSight then
			call UnitRemoveItem(A2O, NKO)
		endif
		set i = i + 1
	endloop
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
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(GetItemIndexEx(whichItem)) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(GetItemIndexEx(whichItem))) then
		set NAO = GetItemCharges(whichItem)
	endif
	set whichItem = A5O
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(GetItemIndexEx(whichItem)) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(GetItemIndexEx(whichItem))) then
		set NNO = GetItemCharges(whichItem)
	endif
	set whichItem = A6O
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(GetItemIndexEx(whichItem)) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(GetItemIndexEx(whichItem))) then
		set NBO = GetItemCharges(whichItem)
	endif
	set whichItem = A7O
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(GetItemIndexEx(whichItem)) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(GetItemIndexEx(whichItem))) then
		set NCO = GetItemCharges(whichItem)
	endif
	set whichItem = A8O
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(GetItemIndexEx(whichItem)) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(GetItemIndexEx(whichItem))) then
		set NDO = GetItemCharges(whichItem)
	endif
	set whichItem = A9O
	if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(GetItemIndexEx(whichItem)) or(GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN and A0O(GetItemIndexEx(whichItem))) then
		set NFO = GetItemCharges(whichItem)
	endif
	call SilentRemoveItem(A4O)
	call SilentRemoveItem(A5O)
	call SilentRemoveItem(A6O)
	call SilentRemoveItem(A7O)
	call SilentRemoveItem(A8O)
	call SilentRemoveItem(A9O)
	if GetUnitTypeId(A2O)=='np00'then
		set A_O ='S020'
	else
		//	if IsPlayerSentinel(GetOwningPlayer(A2O)) then
		if GetPlayerTeam(GetOwningPlayer(A2O)) == 0 then
			set A_O ='S00I'
		else
			set A_O ='S00J'
		endif
		if GetRandomInt(1, 3) == 1 then
			set A_O ='S00Z'
		endif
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
	call TriggerAddCondition(t, Condition(function NGO))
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
	set NKO = null
endfunction
function NLO takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local item NMO = ACX(whichUnit, ItemRealId[Recipe_FlyingCourier])
	local boolean Q0X = LoadBoolean(HY, h, 0)
	if Q0X == false then
		if NMO == null then
			set NMO = ACX(whichUnit, ItemDisabledId[Recipe_FlyingCourier])
		endif
	endif
	if NMO != null or Q0X then
		if Q0X == false then
			call RemoveItem(NMO)
		endif
		call NJO(whichUnit)
	else
		call InterfaceErrorForPlayer(GetOwningPlayer(whichUnit), GetObjectName('n02Q'))
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	set whichUnit = null
	set NMO = null
	return false
endfunction
function NPO takes unit whichUnit, boolean Q0X returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call ASO(whichUnit)
	call TriggerRegisterTimerEvent(t, .05, false)
	call TriggerAddCondition(t, Condition(function NLO))
	call SaveUnitHandle(HY, h, 2,(whichUnit))
	call SaveBoolean(HY, h, 0, Q0X)
	set t = null
endfunction
function HPX takes nothing returns nothing
	call NPO(TempUnit, true)
endfunction
function HDE takes nothing returns boolean
	if GetSpellAbilityId()=='A0GD' then
		call NPO(GetTriggerUnit(), false)
	endif
	return false
endfunction

function G4E takes nothing returns nothing
	local unit B5O = GetTriggerUnit()
	local item NMO = ACX(B5O, ItemRealId[Recipe_FlyingCourier])
	if NMO == null then
		set NMO = ACX(B5O, ItemDisabledId[Recipe_FlyingCourier])
	endif
	if NMO != null then
		call SilentRemoveItem(NMO)
		call UnitRemoveAbility(B5O,'A0VR')
		call UnitAddAbility(B5O,'A0VU')
		call SetUnitState(B5O, UNIT_STATE_MANA, 400)
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIem\\AIemTarget.mdl", B5O, "origin"))
	else
		call InterfaceErrorForPlayer(GetOwningPlayer(B5O), GetObjectName('n02Q'))
	endif
	set B5O = null
	set NMO = null
endfunction
