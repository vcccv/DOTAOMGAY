function AQO takes nothing returns boolean
	if GetIssuedOrderId()==851971 then
		if GetOrderTargetItem() != null then
			if ZNX(GetItemTypeId(GetOrderTargetItem())) then
				call EXStopUnit(GetTriggerUnit())
				call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), GetObjectName('n0LU'))
			elseif GetItemIndexEx(GetOrderTargetItem()) == Item_DivineRapier_Original or GetItemIndexEx(GetOrderTargetItem()) == Item_DivineRapier_Free then
				call EXStopUnit(GetTriggerUnit())
				call InterfaceErrorForPlayer(GetOwningPlayer(GetTriggerUnit()), "信使不能拾取圣剑")
			endif
		endif
	endif
	return false
endfunction
function ASO takes unit ATO returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterUnitEvent(t, ATO, EVENT_UNIT_ISSUED_TARGET_ORDER)
	call TriggerAddCondition(t, Condition(function AQO))
	set t = null
endfunction
function AUO takes player p returns integer
	local integer r = GetRandomInt(1, 7)
	if OLX(p) then
		return 'np00'
	endif
	if IsPlayerSentinel(p) then
		if r == 1 then
			return 'n00I'
		elseif r == 2 then
			return 'n022'
		elseif r == 3 then
			return 'n021'
		elseif r == 4 then
			return 'n0KY'
		elseif r == 5 then
			return 'n0KZ'
		elseif r == 7 then//彩蛋信使
			return 'np00'
		else//
			return 'n0LE'
		endif
	else
		if r == 1 then
			return 'n023'
		elseif r == 2 then
			return 'n024'
		elseif r == 3 then
			return 'n025'
		elseif r == 4 then
			return 'n0L0'
		elseif r == 5 then
			return 'n0L1'
		elseif r == 7 then//
			return 'np00'
		else//
			return 'n0M4'
		endif
	endif
	return 0
endfunction
function AWO takes player p returns integer
	if OLX(p) then
		return 'np01'
	endif
	if GetRandomInt(1, 3) == 1 then
		return 'e02R'
	elseif IsPlayerSentinel(p) then
		return 'e01H'
	else
		return 'e01Z'
	endif
	return 0
endfunction
