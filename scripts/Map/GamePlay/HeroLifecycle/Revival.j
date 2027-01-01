function L7X takes unit u returns nothing
	local integer i
	if IsPlayerSentinel(GetOwningPlayer(u)) then
		call IssueTargetOrderById(u, 851986, SentinelFountainOfLifeUnit)
	else
		call IssueTargetOrderById(u, 851986, ScourgeFountainOfLifeUnit)
	endif
	call IssueImmediateOrderById(u, 851972)
	if GetUnitCurrentOrder(u)== 851986 then
		call TriggerExecute(KV)
		call RemoveUnit(u)
	endif
endfunction
// 复活英雄单位
function L8X takes unit u returns nothing
	local integer h = GetHandleId(u)
	call L7X(u)
	call SetPlayerAbilityAvailable(GetOwningPlayer(u),SPIRIT_FORM_BLINDING_LIGHT_ABILITY_ID, false)
	call SetPlayerAbilityAvailable(GetOwningPlayer(u),SPIRIT_FORM_RECALL_ABILITY_ID, false)
	call SetPlayerAbilityAvailable(GetOwningPlayer(u),'A344', false)
	if GetOwningPlayer(u) == LocalPlayer then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 1, " ")
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 1, "|c006699CC" + GetObjectName('n0GR'))
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 1, " ")
	endif
	if LoadBoolean(HY, h,'suic') then
		call RemoveSavedBoolean(HY, h,'suic')
	endif
	call BYX(snd_ReviveHuman, GetOwningPlayer(u))
	call SetUnitState(u, UNIT_STATE_MANA, 999999)

	// 复活时更新破损物品
	call UnitUpdateDamagedItems(u, false)

	call SetUnitInvulnerable(u, false)
	call SetUnitPathing(u, true)
	call PauseUnit(u, false)
	call SetUnitFlyHeight(u, GetUnitDefaultFlyHeight(u), 0)
	//call SetUnitScale(u, GetUnitModelScale(u), GetUnitModelScale(u), GetUnitModelScale(u))
	// 修正模型缩放
	call SetUnitCurrentScaleEx(u, GetUnitCurrentScale(u))
	call GBX(u)
	call UnitDispelBuffs(u, true)
	// if LoadInteger(ObjectHashTable, GetHandleId(u),'A32D')> 0 then
	// 	call SaveInteger(ObjectHashTable, GetHandleId(u),'A32D', 0)
	// 	call SaveBoolean(ObjectHashTable, GetHandleId(u),'A32D', false)
	// 	call SetPlayerAbilityAvailable(GetOwningPlayer(u),'A32D', false)
	// endif
	// 死亡驱散的一些Buff和技能
	call UnitRemoveAbility(u,'A3B2')
	call UnitRemoveAbility(u,'B3B2')
	call UnitRemoveAbility(u,'A40F')
	call UnitRemoveAbility(u,'A43N')
	call UnitRemoveAbility(u,'A43O')
	call UnitRemoveAbility(u,'A40E')
	call UnitRemoveAbility(u,'A349')
	call UnitRemoveAbility(u,'A348')
	call UnitRemoveAbility(u,'A347')
	call UnitRemoveAbility(u,'A32H')
	call UnitRemoveAbility(u,'A32I')
	call UnitRemoveAbility(u,'A32J')
	call UnitRemoveAbility(u,'A32K')
	call UnitRemoveAbility(u,'A32L')
	call UnitRemoveAbility(u,'A32M')
	call UnitRemoveAbility(u,'A32N')
	call UnitRemoveAbility(u,'A32O')
	call UnitRemoveAbility(u,'A32P')
	call UnitRemoveAbility(u,'A32Q')
	call UnitRemoveAbility(u,'A32R')
	call UnitRemoveAbility(u,'A32S')
	call UnitRemoveAbility(u,'A021')
	call UnitRemoveAbility(u,'QINV')
	call UnitRemoveAbility(u,'A313')
	call UnitRemoveAbility(u,'A314')
	call UnitRemoveAbility(u,'A315')
	call UnitRemoveAbility(u,'A0AZ')
	call UnitRemoveAbility(u,'A23F')
	call UnitRemoveAbility(u,'A21I')
	call UnitRemoveAbility(u,'A0PV')
	call UnitRemoveAbility(u,'A0RF')
	call UnitRemoveAbility(u, BKB_SPELL_IMMUNITY_BOOK_ID)
	call UnitRemoveAbility(u,'A0I5')
	call UnitRemoveAbility(u,'A0IH')
	call UnitRemoveAbility(u,'B08L')
	call UnitRemoveAbility(u,'A0SR')
	call UnitRemoveAbility(u,'A0WO')
	call UnitRemoveAbility(u,'A0WR')
	call UnitRemoveAbility(u,'A1CN')
	call UnitRemoveAbility(u,'A147')
	call UnitRemoveAbility(u,'A121')
	call UnitRemoveAbility(u,'A12D')
	call UnitRemoveAbility(u,'A179')
	call UnitRemoveAbility(u,'Aetl')
	call UnitRemoveAbility(u, O4[0])
	call UnitRemoveAbility(u, O4[1])
	call UnitRemoveAbility(u, O4[2])
	call UnitRemoveAbility(u, O4[3])
	call UnitRemoveAbility(u, O4[4])
	call UnitRemoveAbility(u, O4[5])
	call SaveBoolean(HY,(GetHandleId(u)), 80,(false))
	call UnitRemoveAbility(u,'A1CA')
	call UnitRemoveAbility(u,'A1C9')
	call UnitRemoveAbility(u,'A1CB')
	call UnitRemoveAbility(u,'A1CC')
	call UnitRemoveAbility(u,'A1GA')
	call UnitRemoveAbility(u,'A1UH')
	call UnitRemoveAbility(u,'A23O')
	call UnitRemoveAbility(u,'B0E9')
	call KRX(u, 0)
	if GetUnitTypeId(u) == 'N0MH' then
		call YDWEUnitTransform( u, LoadInteger(ExtraHT, GetHandleId(u), HTKEY_UNIT_ORIGIN_TYPEID ) )
	endif
	set TempUnit = u
	call ExecuteFunc("ElderDragonFormOnSyncTailLevel")
	if LoadBoolean(ObjectHashTable, GetHandleId(u), StringHash("morphedburn")) then
		call RAX(u, LoadInteger(ObjectHashTable, GetHandleId(u), StringHash("second")))
		call RAX(u, LoadInteger(ObjectHashTable, GetHandleId(u), StringHash("first")))
		call SaveBoolean(ObjectHashTable, GetHandleId(u), StringHash("morphedburn"), false)
	endif
endfunction
function MVX takes nothing returns boolean
	if GetPlayerAlliance(GetOwningPlayer(GetFilterUnit()), EMV, ALLIANCE_SHARED_CONTROL) and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false then
		set ELV = ELV + 1
	endif
	return false
endfunction
function MEX takes unit u, player p, real x, real y, boolean MXX returns nothing
	local group g = AllocationGroup(8)
	set ELV = 0
	set EMV = p
	call GroupEnumUnitsSelected(g, p, Condition(function MVX))
	if ELV == 0 and LocalPlayer== p then
		if MXX == false then
			call ClearSelection()
			call SelectUnit(u, true)
		endif
		call PanCameraToTimed(x, y, 0)
	endif
	set ELV = 0
	call DeallocateGroup(g)
	set g = null
endfunction
function MOX takes integer i returns boolean
	return i =='H00J' or i =='N0MM'
endfunction
function IsHeroDummy takes unit u returns boolean
	local integer i = GetUnitTypeId(u)
	return MOX(i) or i =='H07G' or i =='H00M' or i =='H0B8' or i =='H0DL' or i =='H00Y'
endfunction
function IsNotDummyHero takes unit u returns boolean
	local integer i = GetUnitTypeId(u)
	return i!='H00M' and i!='H07G' and i!='H00Y' and i!='H00J' and i!='H0B8'
endfunction
function MIX takes unit whichUnit returns nothing
	local integer charges
	if GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_Bloodstone]) != null and GetUnitTypeId(whichUnit)!='H00J' then
		set charges = R2I(GetItemCharges(GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_Bloodstone]))* .67)
		if GetItemCharges(GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_Bloodstone])) == 1 then
			set charges = 0
		endif
	endif
endfunction
function MBX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
		call TriggerRegisterTimerEvent(t, 0, false)
	else
		if GetWidgetLife(u) != GetUnitState(u, UNIT_STATE_MAX_LIFE) then
		else
			call RemoveUnit(u)
		endif
	endif
	set u = null
	set t = null
	return false
endfunction

// 英雄单位完成复活
function MCX takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local player p = GetOwningPlayer(u)
	local real x
	local real y
	local integer c
	local integer level
	set UF[GetPlayerId(GetOwningPlayer(u))] = false
	set M2[GetPlayerId(GetOwningPlayer(u))] = false
	if IsPlayerSentinel(GetOwningPlayer(u)) then
		set x = GetRectCenterX(gg_rct_SentinelRevivalPoint)
		set y = GetRectCenterY(gg_rct_SentinelRevivalPoint)
	else
		set x = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
		set y = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
	endif
	if GV then
		if TimerGetRemaining(PS[GetPlayerId(p)])> 2 then
			call StoreDrCacheData("LoD_HeroResp_" + I2S(GetPlayerId(p)), 1)
		else
			call StoreDrCacheData("LoD_HeroResp_" + I2S(GetPlayerId(p)), 0)
		endif
	endif
	call TimerStart(PS[GetPlayerId(p)], .0, false, null)
	call MEX(u, p, x, y, false)
	call SetUnitX(u, x)
	call SetUnitY(u, y)
	call L8X(u)
	if GetItemOfTypeFromUnit(u, ItemRealId[Item_Bloodstone]) != null and GetUnitTypeId(u)!='H00J' then
		set c = R2I(GetItemCharges(GetItemOfTypeFromUnit(u, ItemRealId[Item_Bloodstone]))* .67 * 1.)
		if GetItemCharges(GetItemOfTypeFromUnit(u, ItemRealId[Item_Bloodstone])) == 1 then
			set c = 0
		endif
		call SetItemCharges(GetItemOfTypeFromUnit(u, ItemRealId[Item_Bloodstone]), c)
	endif
	if GetUnitAbilityLevel(u,'A2AI')> 0 then
		call UnitRemoveAbility(u,'QF0O')
		call SetUnitAbilityLevel(u,'QB0G', GetUnitAbilityLevel(u,'A2AI'))
	endif
	
	call UnitUpdateData(u)

	set u = null
endfunction
