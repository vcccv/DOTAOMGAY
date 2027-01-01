function K8O takes player p returns string
	return PlayerColorHex[GetPlayerId(p)] +(PlayersName[GetPlayerId((p))]) + "|r"
endfunction
function K9O takes player p returns string
	local integer k = PlayerLastHitTowerCount[GetPlayerId(p)]
	local integer d = PlayerDenyTowerCount[GetPlayerId(p)]
	if k < 1 then
		set k = 0
	endif
	if d < 1 then
		set d = 0
	endif
	return I2S(k) + "/" + I2S(d)
endfunction
function LVO takes player p returns string
	local integer KLO = PlayerDeathTime[GetPlayerId(p)]
	local string KGX
	local integer minute
	local integer second
	set minute =(KLO / 60)-(1 / 2)
	set second = ModuloInteger(KLO, 60)
	if (second < 10) then
		set KGX = I2S(minute) + ":0" + I2S(second)
	else
		set KGX = I2S(minute) + ":" + I2S(second)
	endif
	return KGX
endfunction
function LEO takes player whichUnit, player targetUnit returns string
	local integer k =(LoadInteger(HY,(400 + GetPlayerId(whichUnit)),(450 + GetPlayerId(targetUnit))))
	local integer d =(LoadInteger(HY,(400 + GetPlayerId(whichUnit)),(500 + GetPlayerId(targetUnit))))
	if k < 1 then
		set k = 0
	endif
	if d < 1 then
		set d = 0
	endif
	return I2S(k) + "/" + I2S(d)
endfunction
function LXO takes player whichPlayer returns string
	local string s
	if IsUnitDeath(PlayerHeroes[GetPlayerId(whichPlayer)]) then
		set s = I2S(R2I(TimerGetRemaining(PS[GetPlayerId(whichPlayer)])))
	else
		set s = " "
	endif
	return s
endfunction
function ob_tab0 takes nothing returns nothing
	call MultiboardMinimize(ObserverMultiboard, true)
endfunction
function ob_tab1 takes nothing returns nothing
	call MultiboardMinimize(ObserverMultiboard, false)
endfunction
function CreateObserverMultiboard takes integer row, integer column returns nothing		//Ob的Tab切换多面板
	set ObserverMultiboard = CreateMultiboard()
	call MultiboardSetItemsWidth(ObserverMultiboard, 0)
	call MultiboardSetRowCount(ObserverMultiboard, row)
	call MultiboardSetColumnCount(ObserverMultiboard, column)
	call MultiboardSetTitleText(ObserverMultiboard, GetObjectName('n0E3') + " " + " - " +(GameModeString))
	call MultiboardMinimize(ObserverMultiboard, true)
	call MultiboardSetItemsStyle(ObserverMultiboard, false, false)
	if (LocalPlayer == ObserverPlayer1 or LocalPlayer == ObserverPlayer2) then
		call MultiboardDisplay(ObserverMultiboard, true)
		call DzTriggerRegisterKeyEventByCode(null, 9, 0, false, function ob_tab0)
		call DzTriggerRegisterKeyEventByCode(null, 9, 1, false, function ob_tab1)
	endif
endfunction
function LBO takes nothing returns nothing
	local integer LCO = IM1
	local integer LDO = N1
	local player array K0O
	local player array K1O
	local integer K2O
	local integer K3O
	local integer row = 1 + 21 + IMaxBJ(LCO, LDO)
	local integer column  = 1 +(LCO + LDO)* 2
	local multiboarditem mbt
	local integer i
	local integer x
	local string e = "|r"
	local string c0 = "|cff99ccff"
	local integer K6O
	local integer K7O
	local integer LFO = 131
	local integer LGO = 139
	local integer LHO = 139
	local integer LJO = 255
	local integer JWO = 0
	local string sentinelsReviveText = ""
	local string scourgesReviveText = ""
	local integer sentinelsReviveCount = 0
	local integer scourgesReviveCount = 0
	local integer r
	if LCO > 0 and LDO > 0 then
		set row = row + 2
	endif
	if GetTriggerExecCount(GetTriggeringTrigger()) == 1 then
		call CreateObserverMultiboard(row, column )
	endif
	if GameHasObservers and(LocalPlayer== ObserverPlayer1 or LocalPlayer== ObserverPlayer2) then
		call MultiboardDisplay(ObserverMultiboard, true)
	endif
	set i = 1
	loop
	exitwhen i > 5
		set r = R2I(TimerGetRemaining(PS[GetPlayerId(SentinelPlayers[i])]))
		if r > 0 then
			set JWO = JWO + JDO(r)
			if sentinelsReviveCount == 0 then
				if r < 10 then
					set sentinelsReviveText = PlayerColorHex[GetPlayerId(SentinelPlayers[i])] + "0" + I2S(r) + " |r"
				else
					set sentinelsReviveText = PlayerColorHex[GetPlayerId(SentinelPlayers[i])] + I2S(r) + " |r"
				endif
			else
				if r < 10 then
					set sentinelsReviveText = sentinelsReviveText + "|c00ffffff" + "| |r" + PlayerColorHex[GetPlayerId(SentinelPlayers[i])] + "0" + I2S(r) + " |r"
				else
					set sentinelsReviveText = sentinelsReviveText + "|c00ffffff" + "| |r" + PlayerColorHex[GetPlayerId(SentinelPlayers[i])] + I2S(r) + " |r"
				endif
			endif
			set sentinelsReviveCount = sentinelsReviveCount + 1
		endif
		set i = i + 1
	endloop
	if sentinelsReviveCount > 0 then
		set sentinelsReviveText = "|c00ffffff" + "[AW: |r" + sentinelsReviveText + "|c00ffffff" + "]|r"
	endif
	set i = 1
	loop
	exitwhen i > 5
		set r = R2I(TimerGetRemaining(PS[GetPlayerId(ScourgePlayers[i])]))
		if r > 0 then
			set JWO = JWO + JDO(r)
			if scourgesReviveCount == 0 then
				if r < 10 then
					set scourgesReviveText = PlayerColorHex[GetPlayerId(ScourgePlayers[i])] + "0" + I2S(r) + " |r"
				else
					set scourgesReviveText = PlayerColorHex[GetPlayerId(ScourgePlayers[i])] + I2S(r) + " |r"
				endif
			else
				if r < 10 then
					set scourgesReviveText = scourgesReviveText + "|c00ffffff" + "| |r" + PlayerColorHex[GetPlayerId(ScourgePlayers[i])] + "0" + I2S(r) + " |r"
				else
					set scourgesReviveText = scourgesReviveText + "|c00ffffff" + "| |r" + PlayerColorHex[GetPlayerId(ScourgePlayers[i])] + I2S(r) + " |r"
				endif
			endif
			set scourgesReviveCount = scourgesReviveCount + 1
		endif
		set i = i + 1
	endloop
	if scourgesReviveCount > 0 then
		set scourgesReviveText = "|c00ffffff" + "[天灾: |r" + scourgesReviveText + "|c00ffffff" + "]|r"
	endif
	call MultiboardSetTitleText(ObserverMultiboard, sentinelsReviveText + " " + scourgesReviveText + " " + GetObjectName('n0E3') + "  - " + GameModeString + " - " +("|c00ff0303" + I2S(PlayerKillHerosCount[GetPlayerId(SentinelPlayers[0])]) + "|r/|c0020c000" + I2S(PlayerHeroDeathCount[GetPlayerId(SentinelPlayers[0])]) + "|r"))
	set x = 1
	set i = 1
	loop
	exitwhen i > 5
		if IsPlayerPlaying(SentinelPlayers[i]) or GetPlayerSlotState(SentinelPlayers[i]) == PLAYER_SLOT_STATE_LEFT then
			set K0O[x] = SentinelPlayers[i]
			set x = x + 1
		endif
		set i = i + 1
	endloop
	set x = 1
	set i = 1
	loop
	exitwhen i > 5
		if IsPlayerPlaying(ScourgePlayers[i]) or GetPlayerSlotState(ScourgePlayers[i]) == PLAYER_SLOT_STATE_LEFT then
			set K1O[x] = ScourgePlayers[i]
			set x = x + 1
		endif
		set i = i + 1
	endloop
	set i = 0
	set K3O = 0
	loop
	exitwhen i > row
		set mbt = MultiboardGetItem(ObserverMultiboard, i, K3O)
		call MultiboardSetItemWidth(mbt, .075)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K2O = 0
	set K3O = 0
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, " ")
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, false, false)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, K8O(K0O[i]))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, K8O(K1O[i]))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K2O = K2O + 1
	set K3O = 0
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, false, false)
	call MultiboardReleaseItem(mbt)
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, true)
		call MultiboardSetItemValue(mbt, "(" +(I2S(GetUnitLevel(PlayerHeroes[GetPlayerId((K0O[i]))]))) + ")")
		call MultiboardSetItemIcon(mbt,(GetHeroIconFilePath(PlayerHeroes[GetPlayerId((K0O[i]))])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, true)
		call MultiboardSetItemValue(mbt, "(" + I2S(GetUnitLevel(PlayerHeroes[GetPlayerId(K1O[i])])) + ")")
		call MultiboardSetItemIcon(mbt,(GetHeroIconFilePath(PlayerHeroes[GetPlayerId(K1O[i])])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K2O = K2O + 1
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0EB') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K0O[i])], 1 -1)))
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K0O[i])], 2 -1)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K1O[i])], 1 -1)))
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K1O[i])], 2 -1)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K2O = K2O + 1
	set K3O = 0
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + " " + e)
	call MultiboardReleaseItem(mbt)
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K0O[i])], 3 -1)))
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K0O[i])], 4 -1)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K1O[i])], 3 -1)))
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K1O[i])], 4 -1)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K2O = K2O + 1
	set K3O = 0
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + " " + e)
	call MultiboardReleaseItem(mbt)
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K0O[i])], 5 -1)))
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K0O[i])], 6 -1)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K1O[i])], 5 -1)))
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(K1O[i])], 6 -1)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0E2') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, I2S(GetPlayerState(K0O[i], PLAYER_STATE_RESOURCE_GOLD)))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(GetPlayerState(K1O[i], PLAYER_STATE_RESOURCE_GOLD))))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0LT') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemValueColor(mbt, LFO, LGO, LHO, LJO)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(BuyBackRequireGoldList[GetBuybackGoldCostByLevel(GetHeroLevel(PlayerHeroes[GetPlayerId((K0O[i]))]))])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemValueColor(mbt, LFO, LGO, LHO, LJO)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(BuyBackRequireGoldList[GetBuybackGoldCostByLevel(GetHeroLevel(PlayerHeroes[GetPlayerId(K1O[i])]))])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0DZ') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerCreepLastHitCount[GetPlayerId((K0O[i]))])) + "/" +(I2S(PlayerCreepDenyCount[GetPlayerId((K0O[i]))])) + "/" +(I2S((LoadInteger(HY,(400 + GetPlayerId((K0O[i]))), 79)))))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerCreepLastHitCount[GetPlayerId(K1O[i])])) + "/" +(I2S(PlayerCreepDenyCount[GetPlayerId(K1O[i])])) + "/" +(I2S((LoadInteger(HY,(400 + GetPlayerId(K1O[i])), 79)))))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0E1') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemValueColor(mbt, LFO, LGO, LHO, LJO)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerKillHerosCount[GetPlayerId((K0O[i]))])) + "/" +(I2S(PlayerHeroDeathCount[GetPlayerId((K0O[i]))])) + "/" +(I2S(PlayerAssistCount[GetPlayerId((K0O[i]))])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemValueColor(mbt, LFO, LGO, LHO, LJO)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerKillHerosCount[GetPlayerId(K1O[i])])) + "/" +(I2S(PlayerHeroDeathCount[GetPlayerId(K1O[i])])) + "/" +(I2S(PlayerAssistCount[GetPlayerId(K1O[i])])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0E0') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerWardCount[GetPlayerId((K0O[i]))])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerWardCount[GetPlayerId(K1O[i])])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0DT') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemValueColor(mbt, LFO, LGO, LHO, LJO)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, K9O(K0O[i]))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemValueColor(mbt, LFO, LGO, LHO, LJO)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, K9O(K1O[i]))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0DU') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerKillHeroBonus[GetPlayerId((K0O[i]))])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerKillHeroBonus[GetPlayerId(K1O[i])])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K2O = K2O + 1
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + "技能" + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K0O[i])* MAX_SKILL_SLOTS + 1]])
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId((K0O[i]))], 1)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K1O[i])* MAX_SKILL_SLOTS + 1]])
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId(K1O[i])], 1)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K2O = K2O + 1
	set K3O = 0
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + " " + e)
	call MultiboardReleaseItem(mbt)
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K0O[i])* MAX_SKILL_SLOTS + 2]])
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId((K0O[i]))], 2)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K1O[i])* MAX_SKILL_SLOTS + 2]])
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId(K1O[i])], 2)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K2O = K2O + 1
	set K3O = 0
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + " " + e)
	call MultiboardReleaseItem(mbt)
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K0O[i])* MAX_SKILL_SLOTS + 3]])
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId((K0O[i]))], 3)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K1O[i])* MAX_SKILL_SLOTS + 3]])
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId(K1O[i])], 3)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K2O = K2O + 1
	set K3O = 0
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + " " + e)
	call MultiboardReleaseItem(mbt)
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K0O[i])* MAX_SKILL_SLOTS + 4]])
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId((K0O[i]))], 4)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, false, true)
		call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K1O[i])* MAX_SKILL_SLOTS + 4]])
		call MultiboardSetItemWidth(mbt, .015)
		call MultiboardReleaseItem(mbt)
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId(K1O[i])], 4)))
		call MultiboardSetItemWidth(mbt, .054)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	if ExtraSkillsCount >= 1 then
		set K2O = K2O + 1
		set K3O = 0
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, c0 + " " + e)
		call MultiboardReleaseItem(mbt)
		set i = 1
		loop
		exitwhen i > LCO
			set K3O = K3O + 1
			set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
			call MultiboardSetItemStyle(mbt, false, true)
			call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K0O[i])* MAX_SKILL_SLOTS + 5]])
			call MultiboardSetItemWidth(mbt, .015)
			call MultiboardReleaseItem(mbt)
			set K3O = K3O + 1
			set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
			call MultiboardSetItemStyle(mbt, true, false)
			call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId((K0O[i]))], 5)))
			call MultiboardSetItemWidth(mbt, .054)
			call MultiboardReleaseItem(mbt)
			set i = i + 1
		endloop
		set i = 1
		loop
		exitwhen i > LDO
			set K3O = K3O + 1
			set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
			call MultiboardSetItemStyle(mbt, false, true)
			call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K1O[i])* MAX_SKILL_SLOTS + 5]])
			call MultiboardSetItemWidth(mbt, .015)
			call MultiboardReleaseItem(mbt)
			set K3O = K3O + 1
			set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
			call MultiboardSetItemStyle(mbt, true, false)
			call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId(K1O[i])], 5)))
			call MultiboardSetItemWidth(mbt, .054)
			call MultiboardReleaseItem(mbt)
			set i = i + 1
		endloop
	endif
	if ExtraSkillsCount >= 2 then
		set K2O = K2O + 1
		set K3O = 0
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, c0 + " " + e)
		call MultiboardReleaseItem(mbt)
		set i = 1
		loop
		exitwhen i > LCO
			set K3O = K3O + 1
			set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
			call MultiboardSetItemStyle(mbt, false, true)
			call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K0O[i])* MAX_SKILL_SLOTS + 6]])
			call MultiboardSetItemWidth(mbt, .015)
			call MultiboardReleaseItem(mbt)
			set K3O = K3O + 1
			set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
			call MultiboardSetItemStyle(mbt, true, false)
			call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId((K0O[i]))], 6)))
			call MultiboardSetItemWidth(mbt, .054)
			call MultiboardReleaseItem(mbt)
			set i = i + 1
		endloop
		set i = 1
		loop
		exitwhen i > LDO
			set K3O = K3O + 1
			set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
			call MultiboardSetItemStyle(mbt, false, true)
			call MultiboardSetItemIcon(mbt, HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(K1O[i])* MAX_SKILL_SLOTS + 6]])
			call MultiboardSetItemWidth(mbt, .015)
			call MultiboardReleaseItem(mbt)
			set K3O = K3O + 1
			set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
			call MultiboardSetItemStyle(mbt, true, false)
			call MultiboardSetItemValue(mbt, I2S(ZTE(PlayerHeroes[GetPlayerId(K1O[i])], 6)))
			call MultiboardSetItemWidth(mbt, .054)
			call MultiboardReleaseItem(mbt)
			set i = i + 1
		endloop
	endif
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0DV') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, LVO(K0O[i]))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, LVO(K1O[i]))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0DW') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemValueColor(mbt, LFO, LGO, LHO, LJO)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerHeroDeathLossGold[GetPlayerId((K0O[i]))])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemValueColor(mbt, LFO, LGO, LHO, LJO)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerHeroDeathLossGold[GetPlayerId(K1O[i])])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0DN') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerConsumablesCount[GetPlayerId((K0O[i]))])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt,(I2S(PlayerConsumablesCount[GetPlayerId(K1O[i])])))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	if LCO > 0 and LDO > 0 then
		set K3O = 0
		set K6O = K2O
		set K7O = K3O
		set K2O = K2O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemStyle(mbt, true, false)
		call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0DL') + e)
		call MultiboardReleaseItem(mbt)
		set K2O = K6O
		set x = 1
		loop
		exitwhen x > LCO
			set K3O = 0
			set K2O = K6O
			set i = 1
			loop
			exitwhen i > LDO
				set K3O = x +(x -1)
				set K2O = K2O + 1
				set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
				call MultiboardSetItemStyle(mbt, false, true)
				call MultiboardSetItemIcon(mbt,(GetHeroIconFilePath(PlayerHeroes[GetPlayerId((K0O[x]))])))
				call MultiboardSetItemWidth(mbt, .01)
				call MultiboardReleaseItem(mbt)
				set K3O = K3O + 1
				set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
				call MultiboardSetItemStyle(mbt, true, true)
				call MultiboardSetItemIcon(mbt,(GetHeroIconFilePath(PlayerHeroes[GetPlayerId(K1O[i])])))
				call MultiboardSetItemValue(mbt, " " + LEO(K0O[x], K1O[i]))
				call MultiboardSetItemWidth(mbt, .059)
				call MultiboardReleaseItem(mbt)
				set i = i + 1
			endloop
			set x = x + 1
		endloop
		set x = LCO + 1
		loop
		exitwhen x >(LDO + LCO)
			set K3O = 0
			set K2O = K6O
			set i = 1
			loop
			exitwhen i > LCO
				set K3O = x +(x -1)
				set K2O = K2O + 1
				set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
				call MultiboardSetItemStyle(mbt, false, true)
				call MultiboardSetItemIcon(mbt,(GetHeroIconFilePath(PlayerHeroes[GetPlayerId((K1O[x -LCO]))])))
				call MultiboardSetItemWidth(mbt, .01)
				call MultiboardReleaseItem(mbt)
				set K3O = K3O + 1
				set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
				call MultiboardSetItemStyle(mbt, true, true)
				call MultiboardSetItemIcon(mbt,(GetHeroIconFilePath(PlayerHeroes[GetPlayerId((K0O[i]))])))
				call MultiboardSetItemValue(mbt, " " + LEO(K1O[x -LCO], K0O[i]))
				call MultiboardSetItemWidth(mbt, .059)
				call MultiboardReleaseItem(mbt)
				set i = i + 1
			endloop
			set x = x + 1
		endloop
	endif
	set K2O = K2O + 1
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0HS') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemValueColor(mbt, LFO, LGO, LHO, LJO)
		if LXO(K0O[i]) == " "then
			call MultiboardSetItemStyle(mbt, true, false)
		else
			call MultiboardSetItemStyle(mbt, true, false)
			call MultiboardSetItemIcon(mbt,(GetHeroIconFilePath(PlayerHeroes[GetPlayerId((K0O[i]))])))
		endif
		call MultiboardSetItemValue(mbt, GetPlayerUltimate1CooldownText(K0O[i]))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		call MultiboardSetItemValueColor(mbt, LFO, LGO, LHO, LJO)
		if LXO(K1O[i]) == " "then
			call MultiboardSetItemStyle(mbt, true, false)
		else
			call MultiboardSetItemStyle(mbt, true, false)
			call MultiboardSetItemIcon(mbt,(GetHeroIconFilePath(PlayerHeroes[GetPlayerId(K1O[i])])))
		endif
		call MultiboardSetItemValue(mbt, GetPlayerUltimate1CooldownText(K1O[i]))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set K3O = 0
	set K2O = K2O + 1
	set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
	call MultiboardSetItemStyle(mbt, true, false)
	call MultiboardSetItemValue(mbt, c0 + GetObjectName('n0E4') + e)
	call MultiboardReleaseItem(mbt)
	set K3O = 0
	set i = 1
	loop
	exitwhen i > LCO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		if LXO(K0O[i]) == " "then
			call MultiboardSetItemStyle(mbt, true, false)
		else
			call MultiboardSetItemStyle(mbt, true, true)
			call MultiboardSetItemIcon(mbt,(GetHeroIconFilePath(PlayerHeroes[GetPlayerId((K0O[i]))])))
		endif
		call MultiboardSetItemValue(mbt, LXO(K0O[i]))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > LDO
		set K3O = K3O + 1
		set mbt = MultiboardGetItem(ObserverMultiboard, K2O, K3O)
		if LXO(K1O[i]) == " "then
			call MultiboardSetItemStyle(mbt, true, false)
		else
			call MultiboardSetItemStyle(mbt, true, true)
			call MultiboardSetItemIcon(mbt,(GetHeroIconFilePath(PlayerHeroes[GetPlayerId(K1O[i])])))
		endif
		call MultiboardSetItemValue(mbt, LXO(K1O[i]))
		call MultiboardSetItemWidth(mbt, .07)
		call MultiboardReleaseItem(mbt)
		set i = i + 1
	endloop
	set mbt = null
endfunction
function LKO takes nothing returns nothing
	local trigger t
	if GameHasObservers then
		set t = CreateTrigger()
		call TriggerRegisterTimerEvent(t, 1, true)
		call TriggerAddAction(t, function LBO)
		set FXV = t
	endif
	set t = null
endfunction
