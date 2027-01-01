function RWO takes nothing returns boolean
	return(IsUnitAlly(GetFilterUnit(), GetOwningPlayer(GetTriggerUnit())) and IsAliveNotStrucNotWard(GetFilterUnit())) != null
endfunction
function RYO takes unit u returns nothing
	local group g = AllocationGroup(20)
	local unit u2
	local real r = 500 + 30 * GetItemCharges(GetItemOfTypeFromUnit(u, ItemRealId[Item_Bloodstone]))
	call GroupEnumUnitsInRange(g, GetUnitX(u), GetUnitY(u), 1700, Condition(function RWO))
	loop
		set u2 = FirstOfGroup(g)
	exitwhen u2 == null
		call SetWidgetLife(u2, GetWidgetLife(u2) + r)
		call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\BloodstoneHealTarget.mdx", u2, "origin"))
		call GroupRemoveUnit(g, u2)
	endloop
	call DeallocateGroup(g)
	set g = null
	set u2 = null
endfunction
function RZO takes unit trigUnit returns nothing
	call RYO(trigUnit)
endfunction
function R_O takes nothing returns nothing
	if GetItemOfTypeFromUnit(GetTriggerUnit(), ItemRealId[Item_Bloodstone]) != null then
		call RZO(GetTriggerUnit())
	endif
endfunction
function R0O takes unit u returns nothing
	local integer c = GetItemCharges(GetItemOfTypeFromUnit(u, ItemRealId[Item_Bloodstone]))
	if c > 0 then
		call SetUnitState(u, UNIT_STATE_MANA, GetUnitState(u, UNIT_STATE_MANA) + c)
	endif
endfunction
function R1O takes nothing returns boolean
	local integer i = 1
	local unit trigUnit
	local integer id
	if CZV > 0 then
		loop
		exitwhen i > 5
			set id = GetPlayerId(SentinelPlayers[i])
			set trigUnit = PlayerHeroes[id]
			if CGV[id]> 0 and trigUnit != null and IsUnitDeath(trigUnit) == false then
				call R0O(trigUnit)
			endif
			set id = GetPlayerId(ScourgePlayers[i])
			set trigUnit = PlayerHeroes[id]
			if CGV[id]> 0 and trigUnit != null and IsUnitDeath(trigUnit) == false then
				call R0O(trigUnit)
			endif
			set i = i + 1
		endloop
	endif
	set trigUnit = null
	return false
endfunction

function D6O takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u =(LoadUnitHandle(HY, h, 2))
	call SetItemCharges(GetItemOfTypeFromUnit(u, ItemRealId[Item_Bloodstone]), GetItemCharges(GetItemOfTypeFromUnit(u, ItemRealId[Item_Bloodstone])) + 1)
	call FlushChildHashtable(HY, h)
	call SaveBoolean(HY, GetHandleId(u),'suic', true)
	call DestroyTrigger(t)
	call KillUnit(u)
	set u = null
	set t = null
	return false
endfunction
function H7E takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	call SaveUnitHandle(HY, h, 2,(u))
	call TriggerAddCondition(t, Condition(function D6O))
	call TriggerRegisterTimerEvent(t, .01, false)
	set t = null
	set u = null
endfunction
