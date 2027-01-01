function E5R takes player p1 returns string
	local string s = GetObjectName('n0GB')
	set s = StringReplace(s, "$c1", "|c00ff0303")
	set s = StringReplace(s, "$p1", PlayerColorHex[GetPlayerId(p1)] +(PlayersName[GetPlayerId((p1))]) + "|r")
	return s
endfunction
function E6R takes nothing returns string
	local string s = GetObjectName('n0GA')
	set s = StringReplace(s, "$c1", "|c006699CC")
	set s = StringReplace(s, "$c2", "|c00ff0303")
	return s
endfunction
function E7R takes nothing returns nothing
	local integer i = 1
	local unit trigUnit
	if MK then
		loop
		exitwhen i > 5
			set trigUnit = PlayerHeroes[GetPlayerId(SentinelPlayers[i])]
			if trigUnit != null then
				if LK == 2 then
					call JKX(trigUnit)
				endif
				call UnitSetUsesAltIcon(trigUnit, false)
			endif
			set trigUnit = PlayerHeroes[GetPlayerId(ScourgePlayers[i])]
			if trigUnit != null then
				if LK == 2 then
					call JKX(trigUnit)
				endif
				call UnitSetUsesAltIcon(trigUnit, false)
			endif
			set i = i + 1
		endloop
		set trigUnit = null
	endif
endfunction
function E8R takes player p1, player p2 returns string
	local string s = GetObjectName('n0G2')
	set s = StringReplace(s, "$c1", "|c006699CC")
	set s = StringReplace(s, "$c1", "|c006699CC")
	set s = StringReplace(s, "$c1", "|c006699CC")
	set s = StringReplace(s, "$c1", "|c006699CC")
	set s = StringReplace(s, "$c2", "|c00ff0303")
	set s = StringReplace(s, "$c2", "|c00ff0303")
	set s = StringReplace(s, "$p1", PlayerColorHex[GetPlayerId(p1)] +(PlayersName[GetPlayerId((p1))]) + "|r")
	set s = StringReplace(s, "$p2", PlayerColorHex[GetPlayerId(p2)] +(PlayersName[GetPlayerId((p2))]) + "|r")
	return s
endfunction
function E9R takes string XVR, string XER returns string
	local string s = GetObjectName('n0FV')
	set s = StringReplace(s, "$c1", "|c006699CC")
	set s = StringReplace(s, "$c1", "|c006699CC")
	set s = StringReplace(s, "$c1", "|c006699CC")
	set s = StringReplace(s, "$c1", "|c006699CC")
	set s = StringReplace(s, "$p1", XVR)
	set s = StringReplace(s, "$p2", XER)
	return s
endfunction
function XXR takes player p2 returns string
	local string s = GetObjectName('n0FS')
	set s = StringReplace(s, "$p2", PlayerColorHex[GetPlayerId(p2)] +(PlayersName[GetPlayerId((p2))]) + "|r")
	set s = StringReplace(s, "$c1", "|c006699CC")
	return s
endfunction
function XOR takes player p returns nothing
	local integer loop_i
	local integer loop_max
	if (IsPlayerSentinel(p)) then
		set loop_i = 1
		set loop_max = 5
		loop
		exitwhen loop_i > loop_max
			if (SentinelPlayers[loop_i]!= p) then
				if (IsPlayerPlaying(SentinelPlayers[loop_i])) then
					call SetPlayerAllianceStateBJ(p, SentinelPlayers[loop_i], 4)
				endif
			endif
			set loop_i = loop_i + 1
		endloop
	else
		set loop_i = 1
		set loop_max = 5
		loop
		exitwhen loop_i > loop_max
			if (ScourgePlayers[loop_i]!= p) then
				if (IsPlayerPlaying(ScourgePlayers[loop_i])) then
					call SetPlayerAllianceStateBJ(p, ScourgePlayers[loop_i], 4)
				endif
			endif
			set loop_i = loop_i + 1
		endloop
	endif
endfunction
function XRR takes nothing returns nothing
	if GetOwningPlayer(GetEnumUnit()) == FM then
		call SetUnitOwner(GetEnumUnit(), GM, true)
	elseif GetOwningPlayer(GetEnumUnit()) == GM then
		call SetUnitOwner(GetEnumUnit(), FM, true)
	endif
endfunction
function XIR takes unit u, player p returns nothing
	local real x1
	local real y1
	local real x2
	local real y2
	local integer i
	local item whichItem
	if IsPlayerSentinel(p) then
		set x1 = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
		set y1 = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
		set x2 = GetRectCenterX(gg_rct_SentinelRevivalPoint)
		set y2 = GetRectCenterY(gg_rct_SentinelRevivalPoint)
	else
		set x1 = GetRectCenterX(gg_rct_SentinelRevivalPoint)
		set y1 = GetRectCenterY(gg_rct_SentinelRevivalPoint)
		set x2 = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
		set y2 = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
	endif
	call SetUnitX(u, x1)
	call SetUnitY(u, y1)
	if IsUnitCourier(u) then
		call IssueImmediateOrderById(u, 852246)
	endif
	if IsUnitType(u, UNIT_TYPE_HERO) then
		call SaveBoolean(HY,(GetHandleId(u)), 140,(true))
		call SaveInteger(HY,(GetHandleId((u))),(4259), 2)
		call UnitRemoveAbility(u,'A04R')
		call SetUnitInvulnerable(u, false)
		call PauseUnit(u, false)
		set i = 0
		loop
		exitwhen i > 5
			set whichItem = UnitItemInSlot(u, i)
			if GetUnitTypeId(u)!='H00J' and whichItem != null and(GetItemPlayer(whichItem) != GetOwningPlayer(u) and GetItemIndexEx(whichItem) != Item_DivineRapier_Original and GetItemIndexEx(whichItem) != Item_DivineRapier_Free) and GetItemTypeId(whichItem) != ItemRealId[Item_AegisOfTheImmortal] then
				call UnitRemoveItem(u, whichItem)
			endif
			set i = i + 1
		endloop
	endif
	call SetUnitX(u, x2)
	call SetUnitY(u, y2)
	call SetUnitColor(u, GetPlayerColor(p))
	set whichItem = null
endfunction
function XAR takes nothing returns boolean
	if IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) or IsUnitCourier(GetFilterUnit()) then
		call XIR(GetFilterUnit(), WM)
	elseif GetUnitTypeId(GetFilterUnit())=='ncop' then
		call IssueImmediateOrderById(GetFilterUnit(), 852246)
	elseif GetUnitTypeId(GetFilterUnit())=='u00B' then
		return true
	endif
	return false
endfunction
function XNR takes item i, player p returns nothing
	local real x
	local real y
	if IsPlayerSentinel(p) then
		set x = GetRectCenterX(gg_rct_SentinelRevivalPoint)
		set y = GetRectCenterY(gg_rct_SentinelRevivalPoint)
	else
		set x = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
		set y = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
	endif
	call SetItemPosition(i, x, y)
endfunction
function XBR takes nothing returns nothing
	if GetItemPlayer(GetEnumItem()) == WM then
		call XNR(GetEnumItem(), WM)
	endif
endfunction
function XCR takes player p1, player p2 returns nothing
	local group g1 = AllocationGroup(109)
	local group g2 = AllocationGroup(110)
	set WM = p1
	set TempPlayer = p2
	call GroupEnumUnitsOfPlayer(g1, p1, Condition(function XAR))
	set WM = p2
	set TempPlayer = p1
	call GroupEnumUnitsOfPlayer(g2, p2, Condition(function XAR))
	call ForGroup(g1, function XRR)
	call ForGroup(g2, function XRR)
	set WM = p1
	call EnumItemsInRect(GetWorldBounds(), null, function XBR)
	set WM = p2
	call EnumItemsInRect(GetWorldBounds(), null, function XBR)
	call DeallocateGroup(g1)
	call DeallocateGroup(g2)
	set g1 = null
	set g2 = null
endfunction
function SwitchPlayer takes player p1, player p2 returns nothing
	local integer x
	local integer y
	local integer i
	local integer i1
	local integer i2
	local real x1
	local real y1
	local real x2
	local real y2
	local player p
	local string XVR = PlayerColorHex[GetPlayerId(p1)] +(PlayersName[GetPlayerId((p1))]) + "|r"
	local string XER = PlayerColorHex[GetPlayerId(p2)] +(PlayersName[GetPlayerId((p2))]) + "|r"
	local integer ZZO
	local integer XFR
	local integer XGR
	set ZZO = PlayersReliableGold[GetPlayerId(p1)]
	set PlayersReliableGold[GetPlayerId(p1)] = PlayersReliableGold[GetPlayerId(p2)]
	set PlayersReliableGold[GetPlayerId(p2)] = ZZO
	call StoreDrCacheData("SWITCH_" + I2S(GetPlayerId(p1)) + "_" + I2S(GetPlayerId(p2)), 0)
	call StoreDrCacheData("SWITCH_" + I2S(GetPlayerId(p2)) + "_" + I2S(GetPlayerId(p1)), 0)
	if IsPlayerSentinel(p1) then
		set x1 = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
		set y1 = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
	else
		set x1 = GetRectCenterX(gg_rct_SentinelRevivalPoint)
		set y1 = GetRectCenterY(gg_rct_SentinelRevivalPoint)
	endif
	if IsPlayerSentinel(p2) then
		set x2 = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
		set y2 = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
	else
		set x2 = GetRectCenterX(gg_rct_SentinelRevivalPoint)
		set y2 = GetRectCenterY(gg_rct_SentinelRevivalPoint)
	endif
	set i = 1
	loop
	exitwhen i > 5
		if SentinelPlayers[i]== p1 or ScourgePlayers[i]== p1 then
			set i1 = i
		endif
		if SentinelPlayers[i]== p2 or ScourgePlayers[i]== p2 then
			set i2 = i
		endif
		set i = i + 1
	endloop
	if IsPlayerSentinel(p1) then
		set ScourgePlayers[i2] = p1
		set SentinelPlayers[i1] = p2
	else
		set SentinelPlayers[i2] = p1
		set ScourgePlayers[i1] = p2
	endif
	call SetPlayerTeam(SentinelPlayers[0], 0)
	call SetPlayerTeam(SentinelPlayers[1], 0)
	call SetPlayerTeam(SentinelPlayers[2], 0)
	call SetPlayerTeam(SentinelPlayers[3], 0)
	call SetPlayerTeam(SentinelPlayers[4], 0)
	call SetPlayerTeam(SentinelPlayers[5], 0)
	call SetPlayerTeam(ScourgePlayers[0], 1)
	call SetPlayerTeam(ScourgePlayers[1], 1)
	call SetPlayerTeam(ScourgePlayers[2], 1)
	call SetPlayerTeam(ScourgePlayers[3], 1)
	call SetPlayerTeam(ScourgePlayers[4], 1)
	call SetPlayerTeam(ScourgePlayers[5], 1)
	call K_X()
	set x = 0
	set y = 0
	loop
	exitwhen x > 5
		loop
		exitwhen y > 5
			call SetPlayerAllianceStateBJ(SentinelPlayers[x], SentinelPlayers[y], 3)
			call SetPlayerAllianceStateBJ(ScourgePlayers[x], ScourgePlayers[y], 3)
			call SetPlayerAllianceStateBJ(SentinelPlayers[x], ScourgePlayers[y], 0)
			call SetPlayerAllianceStateBJ(ScourgePlayers[x], SentinelPlayers[y], 0)
			set y = y + 1
		endloop
		set y = 0
		set x = x + 1
	endloop
	call ForceClear(SentinelForce)
	call ForceClear(ScourgeForce)
	call ForceAddPlayer(SentinelForce, SentinelPlayers[0])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[1])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[2])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[3])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[4])
	call ForceAddPlayer(SentinelForce, SentinelPlayers[5])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[0])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[1])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[2])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[3])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[4])
	call ForceAddPlayer(ScourgeForce, ScourgePlayers[5])
	call ExecuteFunc("K1X")
	call XCR(p1, p2)
	set HaveAnyPlayersSwitchedTeams = true
	if JP == null then
		call PanCameraToTimedForPlayer(p1, x1, y1, 0)
		call PanCameraToTimedForPlayer(p2, x2, y2, 0)
	endif
	call KZX()
	set BM = false
	if XM != null then
		call TriggerEvaluate(XM)
	endif
	if GetPlayerSlotState(p2) == PLAYER_SLOT_STATE_EMPTY then
		set PlayersName[GetPlayerId(p2)] = GetPlayerName(p2)
		set VPV[i] = StringHash(PlayersName[GetPlayerId(p2)])
	endif
	set i = 1
	loop
	exitwhen i > 5
		set p = SentinelPlayers[i]
		if IsPlayerOffline(p) then
			call XOR(p)
		endif
		set p = ScourgePlayers[i]
		if IsPlayerOffline(p) then
			call XOR(p)
		endif
		set i = i + 1
	endloop
	// 设置单位的RGB?
	call E7R()
	call JIO()
	call ClearTextMessages()
	call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 20, " ")
	call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 20, E9R(XVR, XER))
	call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 20, " ")
	call KQX(p1)
	call KQX(p2)
	set XFR = YUE(GetPlayerId(p1))
	set XGR = YUE(GetPlayerId(p2))
	set ZZO = ZL[XFR]
	set ZL[XFR] = ZL[XGR]
	set ZL[XGR] = ZZO
	set RM[GetPlayerId(p1)] = false
	set RM[GetPlayerId(p2)] = false
	if JP != null then
		call QAX()
	endif
	set p = null
endfunction
function XHR takes nothing returns nothing
	local integer i = 1
	local player p
	set JM = 0
	set KM = 0
	loop
	exitwhen i > 5
		set p = SentinelPlayers[i]
		if IsPlayerPlaying(p) then
			set KM = KM + 1
			if HM[GetPlayerId(p)] then
				set JM = JM + 1
			endif
		endif
		set p = ScourgePlayers[i]
		if IsPlayerPlaying(p) then
			set KM = KM + 1
			if HM[GetPlayerId(p)] then
				set JM = JM + 1
			endif
		endif
		set i = i + 1
	endloop
	set p = null
endfunction
function XJR takes nothing returns nothing
	set BM = false
	if XM != null then
		call TriggerEvaluate(XM)
	endif
	call ClearTextMessages()
	call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 20, E5R(GetTriggerPlayer()))
endfunction
function XKR takes nothing returns nothing
	local integer i = 1
	local player p
	local integer XLR = 0
	local integer XMR = 0
	local integer XPR = 0
	if HM[GetPlayerId(GetTriggerPlayer())]== false then
		set HM[GetPlayerId(GetTriggerPlayer())] = true
		call XHR()
		call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 20, PlayerColorHex[GetPlayerId(GetTriggerPlayer())] +(PlayersName[GetPlayerId((GetTriggerPlayer()))]) + "|r|c006699CC " + GetObjectName('n0FT') + "|r (" + I2S(JM) + "/" + I2S(KM) + ")")
	endif
	loop
	exitwhen i > 5
		set p = SentinelPlayers[i]
		if IsPlayerPlaying(p) and HM[GetPlayerId(p)]== false then
			set XLR = XLR + 1
			set XPR = XPR + 1
		endif
		if IsPlayerPlaying(p) and HM[GetPlayerId(p)] then
			set XMR = XMR + 1
			set XPR = XPR + 1
		endif
		set p = ScourgePlayers[i]
		if IsPlayerPlaying(p) and HM[GetPlayerId(p)]== false then
			set XLR = XLR + 1
			set XPR = XPR + 1
		endif
		if IsPlayerPlaying(p) and HM[GetPlayerId(p)] then
			set XMR = XMR + 1
			set XPR = XPR + 1
		endif
		set i = i + 1
	endloop
	if XLR < 2 and XMR >= R2I(XPR / 2) then
		if (XPR == 2 and XMR > 1) or XPR != 2 then
			call SwitchPlayer(FM, GM)
		endif
	endif
	set p = null
endfunction
function XQR takes nothing returns nothing
	local integer i = 1
	local player p = GetTriggerPlayer()
	local player XSR
	local string s
	local string s2
	loop
	exitwhen i > 5
		set s = ""
		set s2 = ""
		if IsPlayerSentinel(p) then
			set XSR = ScourgePlayers[i]
		else
			set XSR = SentinelPlayers[i]
		endif
		if GetPlayerSlotState(XSR) == PLAYER_SLOT_STATE_LEFT and GetPlayerController(XSR) == MAP_CONTROL_USER then
			set s = "|c00ff0303[" + GetObjectName('n0FY') + "]|r"
		endif
		if PlayerHeroes[GetPlayerId(XSR)]!= null then
			set s2 = " (" + GetUnitName(PlayerHeroes[GetPlayerId(XSR)]) + ")"
		endif
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15, GetObjectName('n083') + "|c006699CC " + "-switch " + I2S(i) + "|r " + GetObjectName('n0FQ') + " " + PlayerColorHex[GetPlayerId(XSR)] +(PlayersName[GetPlayerId((XSR))]) + s2 + "|r " + s)
		set i = i + 1
	endloop
	set p = null
endfunction
function XTR takes nothing returns boolean
	local integer i = 0
	if BM then
		call DisplayTimedTextToForce(bj_FORCE_ALL_PLAYERS, 20, "|c00ff0303" + GetObjectName('n0FU') + "|r")
	endif
	set F1V = true
	set BM = false
	set FM = null
	set GM = null
	loop
	exitwhen i > 16
		set HM[i] = false
		set i = i + 1
	endloop
	call DestroyTrigger(GetTriggeringTrigger())
	set XM = null
	return false
endfunction
function XUR takes player p1, player p2 returns nothing
	local trigger t = CreateTrigger()
	local integer i = 0
	local string s
	local string J1O
	local string msg2
	local string msg3
	local player p
	local string s2
	set F1V = false
	set BM = true
	set FM = p1
	set GM = p2
	loop
	exitwhen i > 16
		set HM[i] = false
		set i = i + 1
	endloop
	set HM[GetPlayerId(FM)] = true
	call TriggerRegisterTimerEvent(t, 60, false)
	call TriggerAddCondition(t, Condition(function XTR))
	set XM = t
	set s = E8R(p1, p2)
	set s2 = E6R()
	set i = 1
	loop
	exitwhen i > 5
		set p = SentinelPlayers[i]
		if p != p1 then
			call DisplayTimedTextToPlayer(p, 0, 0, 20, s)
			call DisplayTimedTextToPlayer(p, 0, 0, 20, s2)
		endif
		set p = ScourgePlayers[i]
		if p != p1 then
			call DisplayTimedTextToPlayer(p, 0, 0, 20, s)
			call DisplayTimedTextToPlayer(p, 0, 0, 20, s2)
		endif
		set i = i + 1
	endloop
	set s = XXR(p2)
	call DisplayTimedTextToPlayer(p1, 0, 0, 20, s)
	set t = null
	set p = null
endfunction
function Y8O takes nothing returns nothing
	if Mode__SwitchOn == false then
		call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n0GX'))
		return
	endif
	if GetEventPlayerChatString() == "-switch accept"or GetEventPlayerChatString() == "-ok"then
		if BM then
			call XKR()
		endif
	elseif GetEventPlayerChatString() == "-no"then
		if BM then
			call XJR()
		endif
	elseif GetEventPlayerChatString() == "-switch"then
		if BM == false then
			call XQR()
		endif
	elseif BM == false then
		set VM = S2I(SubString(GetEventPlayerChatString(), 8, StringLength(GetEventPlayerChatString())))
		if VM > 0 and VM < 6 then
			if IsPlayerSentinel(GetTriggerPlayer()) then
				if F0V[GetPlayerId(ScourgePlayers[VM])]== false then
					call XUR(GetTriggerPlayer(), ScourgePlayers[VM])
				else
					call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n0HY'))
				endif
			else
				if F0V[GetPlayerId(SentinelPlayers[VM])]== false then
					call XUR(GetTriggerPlayer(), SentinelPlayers[VM])
				else
					call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 10, GetObjectName('n0HY'))
				endif
			endif
		endif
	endif
endfunction
