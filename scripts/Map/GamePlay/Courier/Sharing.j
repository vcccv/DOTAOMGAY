function MUGetMessengerOwner takes unit messenger returns player
	return LoadPlayerHandle(HY, GetHandleId(messenger), StringHash("信使所有者"))
endfunction

function MUIsMessenger takes unit messenger returns boolean
	return MUGetMessengerOwner(messenger) != null
endfunction

function MUIsMessengerShared takes unit messenger returns boolean
	return GetOwningPlayer(messenger) != MUGetMessengerOwner(messenger)
endfunction

function MUIsPlayerMessengerShared takes player target returns boolean
	return LoadBoolean(HY, GetHandleId(target), StringHash("信使共享"))
endfunction

function MUSetMessengerNotShare takes unit messenger returns nothing
	local player owner = MUGetMessengerOwner(messenger)
	local integer i
	if owner == null then
		return
	endif
	call SetUnitOwner(messenger, owner, false)
	if GetPlayerTeam(owner) == 0 then
		set i = 1
		loop
			if SentinelPlayers[i] != owner then
				call DisplayTimedTextToPlayer(SentinelPlayers[i], 0, 0, 10, "|cffffff11你不再能控制" + PlayerColorHex[GetPlayerId(owner)] + GetPlayerName(owner) + "|cffffff11的信使了|r")
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
	else
		set i = 1
		loop
			if ScourgePlayers[i] != owner then
				call DisplayTimedTextToPlayer(ScourgePlayers[i], 0, 0, 10, "|cffffff11你不再能控制" + PlayerColorHex[GetPlayerId(owner)] + GetPlayerName(owner) + "|cffffff11的信使了|r")
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
	endif
	set owner = null
endfunction
//共享信使
function MUInitDummyPlayer takes integer id1, integer id2 returns nothing
	local integer i
	if mu_has_init_dummy_player then
		return
	endif
	set mu_has_init_dummy_player = true
	// 颜色
	set PlayerColorHex[id1] = PlayerColorHex[0]
	set PlayerColorHex[id2] = PlayerColorHex[6]
	call SetPlayerColor(Player(id1), GetPlayerColor(SentinelPlayers[0]))
	call SetPlayerColor(Player(id2), GetPlayerColor(ScourgePlayers[0]))
	// 名字
	call SetPlayerName(Player(id1), GetPlayerName(SentinelPlayers[0]))
	call SetPlayerName(Player(id2), GetPlayerName(ScourgePlayers[0]))
	set PlayersName[id1] = GetPlayerName(Player(id1))
	set PlayersName[id2] = GetPlayerName(Player(id2))
	// 队伍
	call SetPlayerTeam(Player(id1), 0)
	call SetPlayerTeam(Player(id2), 1)
	// 结盟
	set i = 0
	loop
		call SetPlayerAlliance(Player(id1), SentinelPlayers[i], ALLIANCE_PASSIVE, true)
		call SetPlayerAlliance(Player(id1), SentinelPlayers[i], ALLIANCE_HELP_REQUEST, true)
		call SetPlayerAlliance(Player(id1), SentinelPlayers[i], ALLIANCE_HELP_RESPONSE, true)
		call SetPlayerAlliance(Player(id1), SentinelPlayers[i], ALLIANCE_SHARED_XP, true)
		call SetPlayerAlliance(Player(id1), SentinelPlayers[i], ALLIANCE_SHARED_SPELLS, true)
		call SetPlayerAlliance(SentinelPlayers[i], Player(id1), ALLIANCE_PASSIVE, true)
		call SetPlayerAlliance(SentinelPlayers[i], Player(id1), ALLIANCE_HELP_REQUEST, true)
		call SetPlayerAlliance(SentinelPlayers[i], Player(id1), ALLIANCE_HELP_RESPONSE, true)
		call SetPlayerAlliance(SentinelPlayers[i], Player(id1), ALLIANCE_SHARED_XP, true)
		call SetPlayerAlliance(SentinelPlayers[i], Player(id1), ALLIANCE_SHARED_SPELLS, true)
		call SetPlayerAlliance(Player(id1), ScourgePlayers[i], ALLIANCE_PASSIVE, false)
		call SetPlayerAlliance(Player(id1), ScourgePlayers[i], ALLIANCE_HELP_REQUEST, false)
		call SetPlayerAlliance(Player(id1), ScourgePlayers[i], ALLIANCE_HELP_RESPONSE, false)
		call SetPlayerAlliance(Player(id1), ScourgePlayers[i], ALLIANCE_SHARED_XP, false)
		call SetPlayerAlliance(Player(id1), ScourgePlayers[i], ALLIANCE_SHARED_SPELLS, false)
		call SetPlayerAlliance(ScourgePlayers[i], Player(id1), ALLIANCE_PASSIVE, false)
		call SetPlayerAlliance(ScourgePlayers[i], Player(id1), ALLIANCE_HELP_REQUEST, false)
		call SetPlayerAlliance(ScourgePlayers[i], Player(id1), ALLIANCE_HELP_RESPONSE, false)
		call SetPlayerAlliance(ScourgePlayers[i], Player(id1), ALLIANCE_SHARED_XP, false)
		call SetPlayerAlliance(ScourgePlayers[i], Player(id1), ALLIANCE_SHARED_SPELLS, false)
		set i = i + 1
	exitwhen i > 5
	endloop
	set i = 0
	loop
		call SetPlayerAlliance(Player(id2), ScourgePlayers[i], ALLIANCE_PASSIVE, true)
		call SetPlayerAlliance(Player(id2), ScourgePlayers[i], ALLIANCE_HELP_REQUEST, true)
		call SetPlayerAlliance(Player(id2), ScourgePlayers[i], ALLIANCE_HELP_RESPONSE, true)
		call SetPlayerAlliance(Player(id2), ScourgePlayers[i], ALLIANCE_SHARED_XP, true)
		call SetPlayerAlliance(Player(id2), ScourgePlayers[i], ALLIANCE_SHARED_SPELLS, true)
		call SetPlayerAlliance(ScourgePlayers[i], Player(id2), ALLIANCE_PASSIVE, true)
		call SetPlayerAlliance(ScourgePlayers[i], Player(id2), ALLIANCE_HELP_REQUEST, true)
		call SetPlayerAlliance(ScourgePlayers[i], Player(id2), ALLIANCE_HELP_RESPONSE, true)
		call SetPlayerAlliance(ScourgePlayers[i], Player(id2), ALLIANCE_SHARED_XP, true)
		call SetPlayerAlliance(ScourgePlayers[i], Player(id2), ALLIANCE_SHARED_SPELLS, true)
		call SetPlayerAlliance(Player(id2), SentinelPlayers[i], ALLIANCE_PASSIVE, false)
		call SetPlayerAlliance(Player(id2), SentinelPlayers[i], ALLIANCE_HELP_REQUEST, false)
		call SetPlayerAlliance(Player(id2), SentinelPlayers[i], ALLIANCE_HELP_RESPONSE, false)
		call SetPlayerAlliance(Player(id2), SentinelPlayers[i], ALLIANCE_SHARED_XP, false)
		call SetPlayerAlliance(Player(id2), SentinelPlayers[i], ALLIANCE_SHARED_SPELLS, false)
		call SetPlayerAlliance(SentinelPlayers[i], Player(id2), ALLIANCE_PASSIVE, false)
		call SetPlayerAlliance(SentinelPlayers[i], Player(id2), ALLIANCE_HELP_REQUEST, false)
		call SetPlayerAlliance(SentinelPlayers[i], Player(id2), ALLIANCE_HELP_RESPONSE, false)
		call SetPlayerAlliance(SentinelPlayers[i], Player(id2), ALLIANCE_SHARED_XP, false)
		call SetPlayerAlliance(SentinelPlayers[i], Player(id2), ALLIANCE_SHARED_SPELLS, false)
		set i = i + 1
	exitwhen i > 5
	endloop
	set i = 0
	loop
		call SetPlayerAlliance(Player(id1), Player(15), ConvertAllianceType(i), true)
		call SetPlayerAlliance(Player(15), Player(id1), ConvertAllianceType(i), true)
		call SetPlayerAlliance(Player(id2), Player(15), ConvertAllianceType(i), true)
		call SetPlayerAlliance(Player(15), Player(id2), ConvertAllianceType(i), true)
		set i = i + 1
	exitwhen i > 5
	endloop
endfunction

function MUCreateDummyMessenger takes unit messenger, player owner, player origin_owner returns nothing
	local unit dummy = CreateUnit(owner, 'e00E', GetUnitX(messenger), GetUnitY(messenger), 0)
	local trigger trg = CreateTrigger()
	if owner != origin_owner then
		call UnitSetUsesAltIcon(dummy, true)
	endif
	call SetUnitFlyHeight(dummy, 10000, 0)
	call UnitAddAbility(dummy, 'Avul')
	call UnitAddAbility(dummy, 'AInv')
	call SaveUnitHandle(HY, GetHandleId(trg), 1, dummy)
	call SaveUnitHandle(HY, GetHandleId(trg), 2, messenger)
	call SavePlayerHandle(HY, GetHandleId(trg), 3, owner)
	call SavePlayerHandle(HY, GetHandleId(trg), 4, origin_owner)
	call SaveBoolean(HY, GetHandleId(trg), 5, true)
	call TriggerRegisterTimerEvent(trg, 0.1, true)
	call TriggerRegisterUnitEvent(trg, messenger, EVENT_UNIT_PICKUP_ITEM)
	call TriggerRegisterUnitEvent(trg, messenger, EVENT_UNIT_DROP_ITEM)
	call TriggerRegisterUnitEvent(trg, messenger, EVENT_UNIT_CHANGE_OWNER)
	call TriggerAddCondition(trg, mu_sync_dummy_messenger)
	set dummy = null
	set trg = null
endfunction

function MUSetMessengerShare takes unit messenger returns nothing
	local player owner = MUGetMessengerOwner(messenger)
	local integer team = GetPlayerTeam(owner)
	local player target_player = null
	local string name
	local integer i
	if team == 0 then
		if SentinelPlayers[0] == Player(0) then
			set target_player = Player(13)
			call MUInitDummyPlayer(13, 14)
		elseif SentinelPlayers[0] == Player(13) then
			set target_player = Player(0)
			call MUInitDummyPlayer(0, 6)
		endif
	elseif team == 1 then
		if ScourgePlayers[0] == Player(6) then
			set target_player = Player(14)
			call MUInitDummyPlayer(13, 14)
		elseif ScourgePlayers[0] == Player(14) then
			set target_player = Player(6)
			call MUInitDummyPlayer(0, 6)
		endif
	endif
	if target_player == null then
		
		return
	endif
	call SavePlayerHandle(HY, GetHandleId(owner), StringHash("信使共享玩家"), target_player)
	call UnitSetUsesAltIcon(messenger, true)
	call SetUnitOwner(messenger, target_player, false)
	set name = GetPlayerName(target_player)
	call SetPlayerName(target_player, PlayerColorHex[GetPlayerId(target_player)] + "动物信使|r")
	if team == 0 then
		set i = 1
		loop
			call SetPlayerAlliance(target_player, SentinelPlayers[i], ALLIANCE_SHARED_CONTROL, true)
			call UnitShareVision(messenger, SentinelPlayers[i], true)
			call MUCreateDummyMessenger(messenger, SentinelPlayers[i], owner)
			if SentinelPlayers[i] != owner then
				call DisplayTimedTextToPlayer(SentinelPlayers[i], 0, 0, 10, "|cffffff11你可以控制" + PlayerColorHex[GetPlayerId(owner)] + GetPlayerName(owner) + "|cffffff11的信使了|r")
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
	elseif team == 1 then
		set i = 1
		loop
			call SetPlayerAlliance(target_player, ScourgePlayers[i], ALLIANCE_SHARED_CONTROL, true)
			call UnitShareVision(messenger, ScourgePlayers[i], true)
			call MUCreateDummyMessenger(messenger, ScourgePlayers[i], owner)
			if ScourgePlayers[i] != owner then
				call DisplayTimedTextToPlayer(ScourgePlayers[i], 0, 0, 10, "|cffffff11你可以控制" + PlayerColorHex[GetPlayerId(owner)] + GetPlayerName(owner) + "|cffffff11的信使了|r")
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
	endif
	call SetPlayerName(target_player, name)
	set target_player = null
	set owner = null
endfunction

function MUSyncDummyMessenger takes nothing returns nothing
	local trigger trg = GetTriggeringTrigger()
	local unit dummy = LoadUnitHandle(HY, GetHandleId(trg), 1)
	local unit messenger = LoadUnitHandle(HY, GetHandleId(trg), 2)
	local boolean need_sync_items = LoadBoolean(HY, GetHandleId(trg), 5)
	local integer i
	local item it
	if GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
		call UnitPauseTimedLife(dummy, true)
		if IsUnitType(messenger, UNIT_TYPE_DEAD) then
			call ShowUnit(dummy, false)
		else
			call ShowUnit(dummy, true)
			call SetUnitX(dummy, GetUnitX(messenger))
			call SetUnitY(dummy, GetUnitY(messenger))
		endif
		if IsUnitType(dummy, UNIT_TYPE_DEAD) then
			call MUCreateDummyMessenger(messenger, LoadPlayerHandle(HY, GetHandleId(trg), 3), LoadPlayerHandle(HY, GetHandleId(trg), 4))
			call DestroyTrigger(trg)
			call FlushChildHashtable(HY, GetHandleId(trg))
		endif
	elseif GetTriggerEventId() == EVENT_UNIT_CHANGE_OWNER then
		// 删除马甲身上的物品
		call DisableTrigger(UnitManipulatItemTrig)
		set i = 0
		loop
			set it = UnitItemInSlot(dummy, i)
			if it != null then
				call RemoveItem(it)
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
		set it = null
		call EnableTrigger(UnitManipulatItemTrig)
		// 删除马甲并清空
		call RemoveUnit(dummy)
		call DestroyTrigger(trg)
		call FlushChildHashtable(HY, GetHandleId(trg))
	else
		call SaveBoolean(HY, GetHandleId(trg), 5, true)
	endif
	if need_sync_items and GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
		call SaveBoolean(HY, GetHandleId(trg), 5, false)
		// 同步马甲身上的物品
		call DisableTrigger(UnitManipulatItemTrig)
		// 先删掉马甲身上的物品
		set i = 0
		loop
			set it = UnitItemInSlot(dummy, i)
			if it != null then
				call RemoveItem(it)
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
		// 然后同步物品
		set i = 0
		loop
			set it = UnitItemInSlot(messenger, i)
			if it == null or(GetTriggerEventId() == EVENT_UNIT_DROP_ITEM and it == GetManipulatedItem()) then
				// 创建占位物品
				set it = CreateItem('I02M', 0, 0)
			else
				set it = CreateItem(GetItemTypeId(it), 0, 0)
			endif
			if not UnitAddItem(dummy, it) then
				call RemoveItem(it)
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
		// 最后删掉占位物品
		set i = 0
		loop
			set it = UnitItemInSlot(dummy, i)
			if GetItemTypeId(it) == 'I02M' then
				call RemoveItem(it)
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
		set it = null
		call EnableTrigger(UnitManipulatItemTrig)
	endif
	set trg = null
	set dummy = null
	set messenger = null
endfunction
function MUChangeMessengerShare takes player target returns nothing
	local boolean flag = not MUIsPlayerMessengerShared(target)
	local group temp_group = CreateGroup()
	local unit enum_unit
	if flag then
		call GroupEnumUnitsOfPlayer(temp_group, target, null)
	else
		call GroupEnumUnitsOfPlayer(temp_group, LoadPlayerHandle(HY, GetHandleId(target), StringHash("信使共享玩家")), null)
	endif
	if target == LocalPlayer then
		call GetSetupText("信使共享", flag)
	endif
	call SaveBoolean(HY, GetHandleId(target), StringHash("信使共享"), flag)
	
	loop
		set enum_unit = FirstOfGroup(temp_group)
	exitwhen enum_unit == null
		call GroupRemoveUnit(temp_group, enum_unit)
		if MUIsMessenger(enum_unit) then
			if flag then
				if not MUIsMessengerShared(enum_unit) then
					call MUSetMessengerShare(enum_unit)
				endif
			else
				if MUIsMessengerShared(enum_unit) then
					call MUSetMessengerNotShare(enum_unit)
				endif
			endif
		endif
	endloop
	call DestroyGroup(temp_group)
	set temp_group = null
endfunction

function MUInitMessenger takes unit messenger returns nothing
	call SavePlayerHandle(HY, GetHandleId(messenger), StringHash("信使所有者"), GetOwningPlayer(messenger))
	if MUIsPlayerMessengerShared(GetOwningPlayer(messenger)) then
		call MUSetMessengerShare(messenger)
	endif
	if (LocalPlayer== GetOwningPlayer(messenger)) then
		call DisplayTimedTextToPlayer(LocalPlayer, 0, 0, 10, "你可以在能量圈单独共享你的信使")
	endif
endfunction

function MUSpellEffect takes nothing returns nothing
	call MUChangeMessengerShare(GetTriggerPlayer())
	//call Click_CheckBox_Nothing( GetTriggerPlayer(), 10)
endfunction
