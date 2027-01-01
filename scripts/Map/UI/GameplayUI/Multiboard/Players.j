function JIO takes nothing returns nothing
	local integer k
	local integer j
	local integer n
	local integer m
	local integer i
	local player p
	local integer pid
	local string JAO
	local string JNO
	local string JBO
	set D3V = D3V + 1
	set SentinelUserCount = 0
	set ScourgeUserCount = 0
	set i = 0
	loop
	exitwhen i > 5
		set p = SentinelPlayers[i]
		if IsPlayerUser(p) then
			set SentinelUserCount = SentinelUserCount + 1
		endif
		set p = ScourgePlayers[i]
		if IsPlayerUser(p) then
			set ScourgeUserCount = ScourgeUserCount + 1
		endif
		set i = i + 1
	endloop
	if HaveAnyPlayersSwitchedTeams == false then
		set IM1 = SentinelUserCount
		set N1 = ScourgeUserCount
	endif
	set k = 1
	set j = 5
	set n = 1
	loop
	exitwhen k > j
		set p = SentinelPlayers[k]
		if IsPlayerUser(p) then
			set SentinelUsers[n] = p
			set n = n + 1
		endif
		set k = k + 1
	endloop
	set k = 1
	set j = 5
	set n = 1
	loop
	exitwhen k > j
		set p = ScourgePlayers[k]
		if IsPlayerUser(p) then
			set ScourgeUsers[n] = p
			set n = n + 1
		endif
		set k = k + 1
	endloop
	if D3V == 1 then
		set MainMultiboard = CreateMultiboardBJ(8 + 6, 3 + ScourgeUserCount + SentinelUserCount, " ")
		call MultiboardMinimize(MainMultiboard, true)
	endif
	if ExtraSkillsCount >= 2 then
		call SetMultiboardItemText(MainMultiboard, 2, 1, "CD1")
		call SetMultiboardItemText(MainMultiboard, 3, 1, "CD2")
	else
		call SetMultiboardItemText(MainMultiboard, 2, 1, "CD")
		call SetMultiboardItemText(MainMultiboard, 3, 1, " ")
	endif
	call SetMultiboardItemText(MainMultiboard, 4, 1, "|c00838B8BL|r")
	call SetMultiboardItemText(MainMultiboard, 5, 1, "|c00ff0303" + "K|r")
	call SetMultiboardItemText(MainMultiboard, 6, 1, "|c000042ff" + "D|r")
	call SetMultiboardItemText(MainMultiboard, 7, 1, "|c00646464" + "A|r")
	call SetMultiboardItemText(MainMultiboard, 1, 2, GetObjectName('n0DK'))
	call SetMultiboardItemText(MainMultiboard, 5, 2, "|c00ff0303" + "0|r")
	call SetMultiboardItemText(MainMultiboard, 6, 2, "|c000042ff" + "0|r")
	call SetMultiboardItemText(MainMultiboard, 1, 3 + SentinelUserCount, GetObjectName('n0DO'))
	call SetMultiboardItemText(MainMultiboard, 5, 3 + SentinelUserCount, "|c00ff0303" + "0|r")
	call SetMultiboardItemText(MainMultiboard, 6, 3 + SentinelUserCount, "|c000042ff" + "0|r")
	set pid = GetPlayerId(SentinelPlayers[0])
	call SetMultiboardItemValueColor(MainMultiboard, 1, 2, X6X(SubString(PlayerColorHex[pid], 4, 6))/ 255. * 100 , X6X(SubString(PlayerColorHex[pid], 6, 8))/ 255. * 100 , X6X(SubString(PlayerColorHex[pid], 8, 10))/ 255. * 100 , 0)
	set pid = GetPlayerId(ScourgePlayers[0])
	call SetMultiboardItemValueColor(MainMultiboard, 1, 3 + SentinelUserCount, X6X(SubString(PlayerColorHex[pid], 4, 6))/ 255. * 100 , X6X(SubString(PlayerColorHex[pid], 6, 8))/ 255. * 100 , X6X(SubString(PlayerColorHex[pid], 8, 10))/ 255. * 100 , 0)
	set k = 1
	set j = 3 + ScourgeUserCount + SentinelUserCount
	loop
	exitwhen k > j
		call SetMultiboardItemWidth(MainMultiboard, 1, k, 10.8)
		call SetMultiboardItemWidth(MainMultiboard, 2, k, 2)
		if ExtraSkillsCount >= 2 then
			call SetMultiboardItemWidth(MainMultiboard, 3, k, 2)
		else
			call SetMultiboardItemWidth(MainMultiboard, 3, k, .01)
		endif
		call SetMultiboardItemWidth(MainMultiboard, 4, k, 2)
		call SetMultiboardItemWidth(MainMultiboard, 5, k, 1.3)
		call SetMultiboardItemWidth(MainMultiboard, 6, k, 1.3)
		call SetMultiboardItemWidth(MainMultiboard, 7, k, 1.3)
		call SetMultiboardItemWidth(MainMultiboard, 8, k, 2.5)
		call SetMultiboardItemWidth(MainMultiboard, 9, k, .01)
		call SetMultiboardItemWidth(MainMultiboard, 10, k, .01)
		call SetMultiboardItemWidth(MainMultiboard, 11, k, .01)
		call SetMultiboardItemWidth(MainMultiboard, 12, k, .01)
		call SetMultiboardItemWidth(MainMultiboard, 13, k, .01)
		call SetMultiboardItemWidth(MainMultiboard, 14, k, .01)
		set k = k + 1
	endloop
	set k = 1
	set j = 8 + 6
	loop
	exitwhen k > j
		set n = 1
		set m = 3 + ScourgeUserCount + SentinelUserCount
		loop
		exitwhen n > m
			call SetMultiboardItemStyle(MainMultiboard, k, n, true, false)
			set n = n + 1
		endloop
		set k = k + 1
	endloop
	set k = 1
	set j = SentinelUserCount
	loop
	exitwhen k > j
		call SetMultiboardItemStyle(MainMultiboard, 1, k + 2, true, true)
		call SetMultiboardItemValueColor(MainMultiboard, 8, k + 2, 255, 204, 0, 0)
		set pid = GetPlayerId(SentinelUsers[k])
		set D1V[pid] = 1 -1
		set D2V[pid] = k + 2 -1
		call SetMultiboardItemText(MainMultiboard, 1, k + 2,(PlayersName[pid]))
		if IsPlayerPlaying(SentinelUsers[k]) then
			set JAO = SubString(PlayerColorHex[pid], 4, 6)
			set JNO = SubString(PlayerColorHex[pid], 6, 8)
			set JBO = SubString(PlayerColorHex[pid], 8, 10)
			call SetMultiboardItemValueColor(MainMultiboard, 1, k + 2, X6X(JAO)/ 255. * 100 , X6X(JNO)/ 255. * 100 , X6X(JBO)/ 255. * 100 , 0)
			call SetMultiboardItemValueColor(MainMultiboard, 2, k + 2, X6X(JAO)/ 255. * 100 , X6X(JNO)/ 255. * 100 , X6X(JBO)/ 255. * 100 , 0)
			call SetMultiboardItemValueColor(MainMultiboard, 3, k + 2, X6X(JAO)/ 255. * 100 , X6X(JNO)/ 255. * 100 , X6X(JBO)/ 255. * 100 , 0)
		else
			call SetMultiboardItemText(MainMultiboard, 1, k + 2, "|c00333333" +(PlayersName[pid]) + "|r")
		endif
		call SetMultiboardItemText(MainMultiboard, 5, k + 2, "|c00ff0303" + "0|r")
		call SetMultiboardItemText(MainMultiboard, 6, k + 2, "|c000042ff" + "0|r")
		call SetMultiboardItemText(MainMultiboard, 7, k + 2, "|c00646464" + "0|r")
		set k = k + 1
	endloop
	set k = 1
	set j = ScourgeUserCount
	loop
	exitwhen k > j
		call SetMultiboardItemStyle(MainMultiboard, 1, k + 3 + SentinelUserCount, true, true)
		call SetMultiboardItemValueColor(MainMultiboard, 8, k + 3 + SentinelUserCount, 255, 204, 0, 0)
		set pid = GetPlayerId(ScourgeUsers[k])
		set D1V[pid] = 1 -1
		set D2V[pid] = k + 3 + SentinelUserCount -1
		call SetMultiboardItemText(MainMultiboard, 1, k + 3 + SentinelUserCount,(PlayersName[pid]))
		if IsPlayerPlaying(ScourgeUsers[k]) then
			set JAO = SubString(PlayerColorHex[pid], 4, 6)
			set JNO = SubString(PlayerColorHex[pid], 6, 8)
			set JBO = SubString(PlayerColorHex[pid], 8, 10)
			call SetMultiboardItemValueColor(MainMultiboard, 1, k + 3 + SentinelUserCount, X6X(JAO)/ 255. * 100 , X6X(JNO)/ 255. * 100 , X6X(JBO)/ 255. * 100 , 0)
			call SetMultiboardItemValueColor(MainMultiboard, 2, k + 3 + SentinelUserCount, X6X(JAO)/ 255. * 100 , X6X(JNO)/ 255. * 100 , X6X(JBO)/ 255. * 100 , 0)
			call SetMultiboardItemValueColor(MainMultiboard, 3, k + 3 + SentinelUserCount, X6X(JAO)/ 255. * 100 , X6X(JNO)/ 255. * 100 , X6X(JBO)/ 255. * 100 , 0)
		else
			call SetMultiboardItemText(MainMultiboard, 1, k + 3 + SentinelUserCount, "|c00333333" +(PlayersName[pid]) + "|r")
		endif
		call SetMultiboardItemText(MainMultiboard, 5, k + 3 + SentinelUserCount, "|c00ff0303" + "0|r")
		call SetMultiboardItemText(MainMultiboard, 6, k + 3 + SentinelUserCount, "|c000042ff" + "0|r")
		call SetMultiboardItemText(MainMultiboard, 7, k + 3 + SentinelUserCount, "|c00646464" + "0|r")
		set k = k + 1
	endloop
	if GameHasObservers and(LocalPlayer== ObserverPlayer1 or LocalPlayer== ObserverPlayer2) and D3V == 1 then
		call MultiboardDisplay(MainMultiboard, false)
	endif
	call SetMultiboardItemStyle(MainMultiboard, 8, 1, false, true)
	call SetMultiboardItemIcon(MainMultiboard, 8, 1, "UI\\Feedback\\Resources\\ResourceGold.blp")
	if D3V > 1 then
		call TriggerExecute(UpdateMainMultiboardPlayerKDATrig)
	endif
	set p = null
endfunction
function UpdateMainMultiboardPlayerKDAAction takes nothing returns nothing
	local integer i
	local integer k
	call SetMultiboardItemText(MainMultiboard, 5, 2, "|c00ff0303" + I2S(PlayerKillHerosCount[GetPlayerId(SentinelPlayers[0])]) + "|r")
	call SetMultiboardItemText(MainMultiboard, 6, 2, "|c000042ff" + I2S(PlayerHeroDeathCount[GetPlayerId(SentinelPlayers[0])]) + "|r")
	call SetMultiboardItemText(MainMultiboard, 5, 3 + SentinelUserCount, "|c00ff0303" + I2S(PlayerKillHerosCount[GetPlayerId(ScourgePlayers[0])]) + "|r")
	call SetMultiboardItemText(MainMultiboard, 6, 3 + SentinelUserCount, "|c000042ff" + I2S(PlayerHeroDeathCount[GetPlayerId(ScourgePlayers[0])]) + "|r")
	set i = 1
	set k = SentinelUserCount
	loop
	exitwhen i > k
		call SetMultiboardItemText(MainMultiboard, 5,(i + 2), "|c00ff0303" + I2S(PlayerKillHerosCount[GetPlayerId(SentinelUsers[i])]) + "|r")
		call SetMultiboardItemText(MainMultiboard, 6,(i + 2), "|c000042ff" + I2S(PlayerHeroDeathCount[GetPlayerId(SentinelUsers[i])]) + "|r")
		call SetMultiboardItemText(MainMultiboard, 7,(i + 2), "|c00646464" + I2S(PlayerAssistCount[GetPlayerId(SentinelUsers[i])]) + "|r")
		set i = i + 1
	endloop
	set i = 1
	set k = ScourgeUserCount
	loop
	exitwhen i > k
		call SetMultiboardItemText(MainMultiboard, 5,(i + 3 + SentinelUserCount), "|c00ff0303" + I2S(PlayerKillHerosCount[GetPlayerId(ScourgeUsers[i])]) + "|r")
		call SetMultiboardItemText(MainMultiboard, 6,(i + 3 + SentinelUserCount), "|c000042ff" + I2S(PlayerHeroDeathCount[GetPlayerId(ScourgeUsers[i])]) + "|r")
		call SetMultiboardItemText(MainMultiboard, 7,(i + 3 + SentinelUserCount), "|c00646464" + I2S(PlayerAssistCount[GetPlayerId(ScourgeUsers[i])]) + "|r")
		set i = i + 1
	endloop
endfunction
function JDO takes integer a returns integer
	local integer i = 0
	local integer x = 0
	local string s = I2S(a)
	loop
	exitwhen i > StringLength(s)
		if SubString(s, i, i + 1) == "1"then
			set x = x + 1
		endif
		set i = i + 1
	endloop
	return x
endfunction
function GetPlayerInfoIconBySlot takes player p, integer k returns string
	if IsPlayerAlly(LocalPlayer, p) then
		if IsPlayersEnableSkillInfo[LocalPlayerId] then
			if k <= 4 + ExtraSkillsCount then
				return HeroSkill_Icon[PlayerSkillIndices[GetPlayerId(p)* MAX_SKILL_SLOTS + k]]
			else
				return "UI\\Widgets\\Console\\Undead\\undead-inventory-slotfiller.blp"
			endif
		endif
		return GetItemIcon(UnitItemInSlot(PlayerHeroes[GetPlayerId(p)], k -1))
	else
		return "UI\\Widgets\\Console\\Undead\\undead-inventory-slotfiller.blp"
	endif
endfunction
function GetLocalChargesText takes nothing returns string
	local integer pid = LocalPlayerId
	local string str = ""
	if LoadBoolean(OtherHashTable, GetHandleId(LocalPlayer),'OptC') then
		return ""
	endif
	if GetUnitAbilityLevel(PlayerHeroes[pid],'A0K9')> 0 then
		set str = str + "|c0064a8e5"
		set str = str + I2S(LoadInteger(HY, GetHandleId(PlayerHeroes[pid]),'A0K9'))
		set str = str + " (" + I2S(R2I(LoadReal(HY, GetHandleId(LoadTriggerHandle(HY, GetHandleId(PlayerHeroes[pid]),'A0K9')), 0))) + ")"
		set str = str + "|r;"
	endif
	if GetUnitAbilityLevel(PlayerHeroes[pid],'A34J')> 0 then
		if str != "" then
			set str = str + " "
		endif
		set str = str + "|c009621c4"
		set str = str + I2S(LoadInteger(HY, GetHandleId(PlayerHeroes[pid]),'A34J'))
		set str = str + " (" + I2S(R2I(LoadReal(HY, GetHandleId(LoadTriggerHandle(HY, GetHandleId(PlayerHeroes[pid]),'A34J')), 0))) + ")"
		set str = str + "|r;"
	endif
	if GetUnitAbilityLevel(PlayerHeroes[pid],'A064')> 0 then
		if str != "" then
			set str = str + " "
		endif
		set str = str + "|c00dcf1f7"
		set str = str + I2S(LoadInteger(HY, GetHandleId(PlayerHeroes[pid]),'A064'))
		set str = str + " (" + I2S(R2I(LoadReal(HY, GetHandleId(LoadTriggerHandle(HY, GetHandleId(PlayerHeroes[pid]),'A064')), 0))) + ")"
		set str = str + "|r;"
	endif
	if str != "" then
		set str = "充能点数: " + str
	endif
	return str
endfunction
function UpdateMainMultiboardLoopAction takes nothing returns nothing
	local integer loop_i
	local integer loop_max
	local string KGX
	local real time
	local string s1 = " "
	local integer r
	local integer i
	/*
	local integer array time_1a
	local string array color_1a
	local integer index_1a = 0
	local integer array time_1b
	local string array color_1b
	local integer index_1b = 0
	*/
	local integer x = 0
	local integer id

	local string killText
	local string deathText
	local string assistText
	local string lastHitText
	local string denyText

	local string s2 = " "
	local string s
	local string cooldown2Text
	local real cooldown1Value
	local real cooldown2Value
	local string spacer
	//local integer JWO = 0
	local string sentinelsReviveText = ""
	local string scourgesReviveText = ""
	local integer sentinelsReviveCount = 0
	local integer scourgesReviveCount = 0
	local string J1O = ""
	local integer pid
	local string chargesString = ""
	if MainMultiboard == null then
		return
	endif
	set chargesString = GetLocalChargesText()
	set i = 1
	loop
	exitwhen i > 5
		set pid = GetPlayerId(SentinelPlayers[i])
		set r = R2I(TimerGetRemaining(PS[pid]))
		if r > 0 then // 剩余复活时间？ 标题上显示的复活剩余复活时间 根据英雄颜色
			//set JWO = JWO + JDO(r)
			if sentinelsReviveCount == 0 then
				if r < 10 then
					set sentinelsReviveText = PlayerColorHex[pid] + "0" + I2S(r) + " |r"
				else
					set sentinelsReviveText = PlayerColorHex[pid] + I2S(r) + " |r"
				endif
			else
				if r < 10 then
					set sentinelsReviveText = sentinelsReviveText + "|c00ffffff" + "| |r" + PlayerColorHex[pid] + "0" + I2S(r) + " |r"
				else
					set sentinelsReviveText = sentinelsReviveText + "|c00ffffff" + "| |r" + PlayerColorHex[pid] + I2S(r) + " |r"
				endif
			endif
			set sentinelsReviveCount = sentinelsReviveCount + 1
		endif
		set i = i + 1
	endloop
	if sentinelsReviveCount > 0 then
		if IsPlayerAlly(LocalPlayer, SentinelPlayers[0]) then
			set sentinelsReviveText = "|c00ffffff" + "[" + GetObjectName('n0JS') + " |r" + sentinelsReviveText + "|c00ffffff" + "]|r"
		else
			set sentinelsReviveText = "|c00ff0303" + "[" + GetObjectName('n0JR') + " |r" + sentinelsReviveText + "|c00ff0303" + "]|r"
		endif
	endif
	set i = 1
	loop
	exitwhen i > 5
		set pid = GetPlayerId(ScourgePlayers[i])
		set r = R2I(TimerGetRemaining(PS[pid]))
		if r > 0 then
			//set JWO = JWO + JDO(r)
			if scourgesReviveCount == 0 then
				if r < 10 then
					set scourgesReviveText = PlayerColorHex[pid] + "0" + I2S(r) + " |r"
				else
					set scourgesReviveText = PlayerColorHex[pid] + I2S(r) + " |r"
				endif
			else
				if r < 10 then
					set scourgesReviveText = scourgesReviveText + "|c00ffffff" + "| |r" + PlayerColorHex[pid] + "0" + I2S(r) + " |r"
				else
					set scourgesReviveText = scourgesReviveText + "|c00ffffff" + "| |r" + PlayerColorHex[pid] + I2S(r) + " |r"
				endif
			endif
			set scourgesReviveCount = scourgesReviveCount + 1
		endif
		set i = i + 1
	endloop
	if scourgesReviveCount > 0 then
		if IsPlayerAlly(LocalPlayer, ScourgePlayers[0]) then
			set scourgesReviveText = "|c00ffffff" + "[" + GetObjectName('n0JS') + " |r" + scourgesReviveText + "|c00ffffff" + "]|r"
		else
			set scourgesReviveText = "|c00ff0303" + "[" + GetObjectName('n0JR') + " |r" + scourgesReviveText + "|c00ff0303" + "]|r"
		endif
	endif
	if MainMultiboard != null then
		// 本地战绩
		set id = LocalPlayerId
		if id >= 0 and id < 16 then
			if PlayerShowKDA[id] then
				set killText    = I2S(PlayerKillHerosCount[id])     // kill
				set deathText   = I2S(PlayerHeroDeathCount[id])     // death
				set assistText  = I2S(PlayerAssistCount[id]) 	    // assist
				set lastHitText = I2S(PlayerCreepLastHitCount[id]) // 正补last hit
				set denyText    = I2S(PlayerCreepDenyCount[id])    // 反补deny
				set s2 = " |c00838B8B(" + killText + "/" + deathText + "/" + assistText + " - " + lastHitText + "/" + denyText + " - |r|c00FFDC00" + I2S(PlayersReliableGold[id]) + "|r |c00838B8B)|r"
			endif
		endif
	endif
	if scourgesReviveCount == 0 and sentinelsReviveCount == 0 then
		call MultiboardSetTitleText(MainMultiboard, chargesString + s2)
	else
		if IsPlayerAlly(LocalPlayer, SentinelPlayers[0]) then
			call MultiboardSetTitleText(MainMultiboard, chargesString + scourgesReviveText + " " + sentinelsReviveText + " " + s2)
		else
			call MultiboardSetTitleText(MainMultiboard, chargesString + sentinelsReviveText + " " + scourgesReviveText + " " + s2)
		endif
	endif
	if not IsPickingHero then
		if (GameHasObservers and(LocalPlayer== ObserverPlayer1 or LocalPlayer== ObserverPlayer2)) == false then
			call MultiboardDisplay(MainMultiboard, true)
		endif
	endif
	// 什么天才 在多面板刷新动作中刷新水的颜色？
	if GBV[LocalPlayerId]== false then
		call SetWaterBaseColor(0, 0, 255, 255)
	endif
	set loop_i = 1
	set loop_max = SentinelUserCount
	// 近卫的循环
	loop
	exitwhen loop_i > loop_max
		set pid = GetPlayerId(SentinelUsers[loop_i])
		call SetMultiboardItemIcon(MainMultiboard, 1, loop_i + 2, GetHeroIconFilePath(PlayerHeroes[pid])) // 刷新头像？
		call SetMultiboardItemText(MainMultiboard, 4, loop_i + 2, "|c00838B8B" + I2S(GetHeroLevel(PlayerHeroes[pid])) + "|r") // 英雄等级
		if IsPlayersEnableItemInfo[LocalPlayerId] then // -ii? loop_i + 2 = 自己
			call SetMultiboardItemWidth(MainMultiboard, 8, 1, 3)
			call SetMultiboardItemWidth(MainMultiboard, 9, 1, 2.8)
			call SetMultiboardItemWidth(MainMultiboard, 10, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 11, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 12, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 13, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 14, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 8, loop_i + 2, 3)
			call SetMultiboardItemWidth(MainMultiboard, 9, loop_i + 2, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 10, loop_i + 2, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 11, loop_i + 2, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 12, loop_i + 2, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 13, loop_i + 2, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 14, loop_i + 2, .1)
			call SetMultiboardItemStyle(MainMultiboard, 9, loop_i + 2, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 10, loop_i + 2, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 11, loop_i + 2, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 12, loop_i + 2, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 13, loop_i + 2, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 14, loop_i + 2, false, true)
			call SetMultiboardItemText(MainMultiboard, 9, 1, "物品")
		elseif IsPlayersEnableSkillInfo[LocalPlayerId] then // -si
			call SetMultiboardItemWidth(MainMultiboard, 8, 1, 3)
			call SetMultiboardItemWidth(MainMultiboard, 9, 1, 2.8)
			call SetMultiboardItemWidth(MainMultiboard, 10, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 11, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 12, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 13, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 14, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 8, loop_i + 2, 3)
			call SetMultiboardItemWidth(MainMultiboard, 9, loop_i + 2, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 10, loop_i + 2, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 11, loop_i + 2, 1.1)
			if ExtraSkillsCount >= 1 then
				call SetMultiboardItemWidth(MainMultiboard, 12, loop_i + 2, 1.1)
			else
				call SetMultiboardItemWidth(MainMultiboard, 12, loop_i + 2, .1)
			endif
			if ExtraSkillsCount >= 2 then
				call SetMultiboardItemWidth(MainMultiboard, 13, loop_i + 2, 1.1)
			else
				call SetMultiboardItemWidth(MainMultiboard, 13, loop_i + 2, .1)
			endif
			call SetMultiboardItemWidth(MainMultiboard, 14, loop_i + 2, .1)
			call SetMultiboardItemStyle(MainMultiboard, 9, loop_i + 2, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 10, loop_i + 2, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 11, loop_i + 2, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 12, loop_i + 2, false, true)
			if ExtraSkillsCount >= 1 then
				call SetMultiboardItemStyle(MainMultiboard, 13, loop_i + 2, false, true)
			else
				call SetMultiboardItemStyle(MainMultiboard, 13, loop_i + 2, false, false)
			endif
			if ExtraSkillsCount >= 2 then
				call SetMultiboardItemStyle(MainMultiboard, 14, loop_i + 2, false, true)
			else
				call SetMultiboardItemStyle(MainMultiboard, 14, loop_i + 2, false, false)
			endif
			call SetMultiboardItemText(MainMultiboard, 9, 1, "技能")
		else
			call SetMultiboardItemWidth(MainMultiboard, 8, 1, 2)
			call SetMultiboardItemWidth(MainMultiboard, 9, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 10, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 11, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 12, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 13, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 14, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 8, loop_i + 2, 2.5)
			call SetMultiboardItemWidth(MainMultiboard, 9, loop_i + 2, .1)
			call SetMultiboardItemWidth(MainMultiboard, 10, loop_i + 2, .1)
			call SetMultiboardItemWidth(MainMultiboard, 11, loop_i + 2, .1)
			call SetMultiboardItemWidth(MainMultiboard, 12, loop_i + 2, .1)
			call SetMultiboardItemWidth(MainMultiboard, 13, loop_i + 2, .1)
			call SetMultiboardItemWidth(MainMultiboard, 14, loop_i + 2, .1)
			call SetMultiboardItemStyle(MainMultiboard, 9, loop_i + 2, false, false)
			call SetMultiboardItemStyle(MainMultiboard, 10, loop_i + 2, false, false)
			call SetMultiboardItemStyle(MainMultiboard, 11, loop_i + 2, false, false)
			call SetMultiboardItemStyle(MainMultiboard, 12, loop_i + 2, false, false)
			call SetMultiboardItemStyle(MainMultiboard, 13, loop_i + 2, false, false)
			call SetMultiboardItemStyle(MainMultiboard, 14, loop_i + 2, false, false)
			call SetMultiboardItemText(MainMultiboard, 9, 1, " ")
		endif
		call SetMultiboardItemIcon(MainMultiboard, 9,  loop_i + 2, GetPlayerInfoIconBySlot(SentinelUsers[loop_i], 1))
		call SetMultiboardItemIcon(MainMultiboard, 10, loop_i + 2, GetPlayerInfoIconBySlot(SentinelUsers[loop_i], 2))
		call SetMultiboardItemIcon(MainMultiboard, 11, loop_i + 2, GetPlayerInfoIconBySlot(SentinelUsers[loop_i], 3))
		call SetMultiboardItemIcon(MainMultiboard, 12, loop_i + 2, GetPlayerInfoIconBySlot(SentinelUsers[loop_i], 4))
		call SetMultiboardItemIcon(MainMultiboard, 13, loop_i + 2, GetPlayerInfoIconBySlot(SentinelUsers[loop_i], 5))
		call SetMultiboardItemIcon(MainMultiboard, 14, loop_i + 2, GetPlayerInfoIconBySlot(SentinelUsers[loop_i], 6))
		set pid = GetPlayerId(SentinelUsers[loop_i])
		if (E8X(PlayerHeroes[pid]) and PlayerHeroes[pid]!= null and TimerGetRemaining(PS[pid])> 0) then
			if IsPlayerAlly(LocalPlayer, SentinelUsers[loop_i]) then
				set J1O = "|c00ffffff" + " (" + I2S(R2I(TimerGetRemaining(PS[pid]))) + ")|r"
			else
				set J1O = "|c00ff0303" + " (" + I2S(R2I(TimerGetRemaining(PS[pid]))) + ")|r"
			endif
		else
			set J1O = "  "
		endif
		if EJV[pid] then
			call SetMultiboardItemText(MainMultiboard, 1, loop_i + 2, TM + "|c00333333" +(PlayersName[pid]) + "|r" + J1O)
		else
			call SetMultiboardItemText(MainMultiboard, 1, loop_i + 2, TM +(PlayersName[pid]) + J1O)
		endif
		set cooldown1Value = GetPlayerUltimate1Cooldown(SentinelUsers[loop_i]) // (TimerGetRemaining(PlayerUltimateAbility1Timer[pid]))
		if cooldown1Value > 0 then
			set s = I2S(R2I(cooldown1Value))
		else
			set s = " "
		endif
		set cooldown2Value = GetPlayerUltimate2Cooldown(SentinelUsers[loop_i]) // (TimerGetRemaining(PlayerUltimateAbility2Timer[pid]))
		if cooldown2Value > 0 then
			set cooldown2Text = I2S(R2I(cooldown2Value))
		else
			set cooldown2Text = " "
		endif
		// 追踪术可以看到他的钱和大招冷却？
		if IsPlayerEnemy(LocalPlayer, SentinelUsers[loop_i]) and GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(SentinelUsers[loop_i])],'B00L') == 0 then
			call SetMultiboardItemText(MainMultiboard, 8, loop_i + 2, " ")
			set s = " "
			set cooldown2Text = " "
		else
			call SetMultiboardItemText(MainMultiboard, 8, loop_i + 2, "|cffffcc00" + I2S(R2I(GetPlayerState(SentinelUsers[loop_i], PLAYER_STATE_RESOURCE_GOLD))) + "|r")
		endif
		call SetMultiboardItemText(MainMultiboard, 2, loop_i + 2, s)
		call SetMultiboardItemText(MainMultiboard, 3, loop_i + 2, cooldown2Text)
		set loop_i = loop_i + 1
	endloop
	// 天灾的循环
	set loop_i = 1
	set loop_max = ScourgeUserCount
	loop
	exitwhen loop_i > loop_max
		set pid = GetPlayerId(ScourgeUsers[loop_i])
		call SetMultiboardItemIcon(MainMultiboard, 1, loop_i + 3 + SentinelUserCount, GetHeroIconFilePath(PlayerHeroes[pid]))
		call SetMultiboardItemText(MainMultiboard, 4, loop_i + 3 + SentinelUserCount, "|c00838B8B" + I2S(GetHeroLevel(PlayerHeroes[pid])) + "|r")
		if IsPlayersEnableItemInfo[LocalPlayerId] then
			call SetMultiboardItemWidth(MainMultiboard, 8,  1, 3)
			call SetMultiboardItemWidth(MainMultiboard, 9,  1, 2.8)
			call SetMultiboardItemWidth(MainMultiboard, 10, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 11, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 12, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 13, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 14, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 8,  loop_i + 3 + SentinelUserCount, 3)
			call SetMultiboardItemWidth(MainMultiboard, 9,  loop_i + 3 + SentinelUserCount, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 10, loop_i + 3 + SentinelUserCount, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 11, loop_i + 3 + SentinelUserCount, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 12, loop_i + 3 + SentinelUserCount, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 13, loop_i + 3 + SentinelUserCount, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 14, loop_i + 3 + SentinelUserCount, .1)
			call SetMultiboardItemStyle(MainMultiboard, 9,  loop_i + 3 + SentinelUserCount, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 10, loop_i + 3 + SentinelUserCount, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 11, loop_i + 3 + SentinelUserCount, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 12, loop_i + 3 + SentinelUserCount, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 13, loop_i + 3 + SentinelUserCount, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 14, loop_i + 3 + SentinelUserCount, false, true)
			call SetMultiboardItemText(MainMultiboard, 9, 1, "物品")
		elseif IsPlayersEnableSkillInfo[LocalPlayerId] then
			call SetMultiboardItemWidth(MainMultiboard, 8,  1, 3)
			call SetMultiboardItemWidth(MainMultiboard, 9,  1, 2.8)
			call SetMultiboardItemWidth(MainMultiboard, 10, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 11, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 12, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 13, 1, .8)
			call SetMultiboardItemWidth(MainMultiboard, 14, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 8,  loop_i + 3 + SentinelUserCount, 3)
			call SetMultiboardItemWidth(MainMultiboard, 9,  loop_i + 3 + SentinelUserCount, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 10, loop_i + 3 + SentinelUserCount, 1.1)
			call SetMultiboardItemWidth(MainMultiboard, 11, loop_i + 3 + SentinelUserCount, 1.1)
			if ExtraSkillsCount >= 1 then
				call SetMultiboardItemWidth(MainMultiboard, 12, loop_i + 3 + SentinelUserCount, 1.1)
			else
				call SetMultiboardItemWidth(MainMultiboard, 12, loop_i + 3 + SentinelUserCount, .1)
			endif
			if ExtraSkillsCount >= 2 then
				call SetMultiboardItemWidth(MainMultiboard, 13, loop_i + 3 + SentinelUserCount, 1.1)
			else
				call SetMultiboardItemWidth(MainMultiboard, 13, loop_i + 3 + SentinelUserCount, .1)
			endif
			call SetMultiboardItemWidth(MainMultiboard, 14, loop_i + 3 + SentinelUserCount, .1)
			call SetMultiboardItemStyle(MainMultiboard, 9,  loop_i + 3 + SentinelUserCount, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 10, loop_i + 3 + SentinelUserCount, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 11, loop_i + 3 + SentinelUserCount, false, true)
			call SetMultiboardItemStyle(MainMultiboard, 12, loop_i + 3 + SentinelUserCount, false, true)
			if ExtraSkillsCount >= 1 then
				call SetMultiboardItemStyle(MainMultiboard, 13, loop_i + 3 + SentinelUserCount, false, true)
			else
				call SetMultiboardItemStyle(MainMultiboard, 13, loop_i + 3 + SentinelUserCount, false, false)
			endif
			if ExtraSkillsCount >= 2 then
				call SetMultiboardItemStyle(MainMultiboard, 14, loop_i + 3 + SentinelUserCount, false, true)
			else
				call SetMultiboardItemStyle(MainMultiboard, 14, loop_i + 3 + SentinelUserCount, false, false)
			endif
			call SetMultiboardItemText(MainMultiboard, 9, 1, "技能")
		else
			call SetMultiboardItemWidth(MainMultiboard, 8,  1, 2)
			call SetMultiboardItemWidth(MainMultiboard, 9,  1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 10, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 11, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 12, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 13, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 14, 1, .1)
			call SetMultiboardItemWidth(MainMultiboard, 8,  loop_i + 3 + SentinelUserCount, 2.5)
			call SetMultiboardItemWidth(MainMultiboard, 9,  loop_i + 3 + SentinelUserCount, .1)
			call SetMultiboardItemWidth(MainMultiboard, 10, loop_i + 3 + SentinelUserCount, .1)
			call SetMultiboardItemWidth(MainMultiboard, 11, loop_i + 3 + SentinelUserCount, .1)
			call SetMultiboardItemWidth(MainMultiboard, 12, loop_i + 3 + SentinelUserCount, .1)
			call SetMultiboardItemWidth(MainMultiboard, 13, loop_i + 3 + SentinelUserCount, .1)
			call SetMultiboardItemWidth(MainMultiboard, 14, loop_i + 3 + SentinelUserCount, .1)
			call SetMultiboardItemStyle(MainMultiboard, 9,  loop_i + 3 + SentinelUserCount, false, false)
			call SetMultiboardItemStyle(MainMultiboard, 10, loop_i + 3 + SentinelUserCount, false, false)
			call SetMultiboardItemStyle(MainMultiboard, 11, loop_i + 3 + SentinelUserCount, false, false)
			call SetMultiboardItemStyle(MainMultiboard, 12, loop_i + 3 + SentinelUserCount, false, false)
			call SetMultiboardItemStyle(MainMultiboard, 13, loop_i + 3 + SentinelUserCount, false, false)
			call SetMultiboardItemStyle(MainMultiboard, 14, loop_i + 3 + SentinelUserCount, false, false)
			call SetMultiboardItemText(MainMultiboard, 9, 1, " ")
		endif
		call SetMultiboardItemIcon(MainMultiboard, 9,  loop_i + 3 + SentinelUserCount, GetPlayerInfoIconBySlot(ScourgeUsers[loop_i], 1))
		call SetMultiboardItemIcon(MainMultiboard, 10, loop_i + 3 + SentinelUserCount, GetPlayerInfoIconBySlot(ScourgeUsers[loop_i], 2))
		call SetMultiboardItemIcon(MainMultiboard, 11, loop_i + 3 + SentinelUserCount, GetPlayerInfoIconBySlot(ScourgeUsers[loop_i], 3))
		call SetMultiboardItemIcon(MainMultiboard, 12, loop_i + 3 + SentinelUserCount, GetPlayerInfoIconBySlot(ScourgeUsers[loop_i], 4))
		call SetMultiboardItemIcon(MainMultiboard, 13, loop_i + 3 + SentinelUserCount, GetPlayerInfoIconBySlot(ScourgeUsers[loop_i], 5))
		call SetMultiboardItemIcon(MainMultiboard, 14, loop_i + 3 + SentinelUserCount, GetPlayerInfoIconBySlot(ScourgeUsers[loop_i], 6))
		set pid = GetPlayerId(ScourgeUsers[loop_i])
		if (E8X(PlayerHeroes[pid]) and PlayerHeroes[pid]!= null and TimerGetRemaining(PS[pid])> 0) then
			if IsPlayerAlly(LocalPlayer, ScourgeUsers[loop_i]) then
				set J1O = "|c00ffffff" + " (" + I2S(R2I(TimerGetRemaining(PS[pid]))) + ")|r"
			else
				set J1O = "|c00ff0303" + " (" + I2S(R2I(TimerGetRemaining(PS[pid]))) + ")|r"
			endif
		else
			set J1O = "  "
		endif
		if EJV[pid] then
			call SetMultiboardItemText(MainMultiboard, 1, loop_i + 3 + SentinelUserCount, TM + "|c00333333" +(PlayersName[pid]) + "|r" + J1O)
		else
			call SetMultiboardItemText(MainMultiboard, 1, loop_i + 3 + SentinelUserCount, TM +(PlayersName[pid]) + J1O)
		endif
		set cooldown1Value = GetPlayerUltimate1Cooldown(ScourgeUsers[loop_i]) // TimerGetRemaining(PlayerUltimateAbility1Timer[pid])
		if cooldown1Value > 0 then
			set s = I2S(R2I(cooldown1Value))
		else
			set s = " "
		endif
		set cooldown2Value = GetPlayerUltimate2Cooldown(ScourgeUsers[loop_i]) // TimerGetRemaining(PlayerUltimateAbility2Timer[pid])
		if cooldown2Value > 0 then
			set cooldown2Text = I2S(R2I(cooldown2Value))
		else
			set cooldown2Text = " "
		endif
		if IsPlayerEnemy(LocalPlayer, ScourgeUsers[loop_i]) and GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(ScourgeUsers[loop_i])],'B00L') == 0 then
			call SetMultiboardItemText(MainMultiboard, 8, loop_i + 3 + SentinelUserCount, " ")
			set s = " "
			set cooldown2Text = " "
		else
			call SetMultiboardItemText(MainMultiboard, 8, loop_i + 3 + SentinelUserCount, "|cffffcc00" + I2S(R2I(GetPlayerState(ScourgeUsers[loop_i], PLAYER_STATE_RESOURCE_GOLD))) + "|r")
		endif
		call SetMultiboardItemText(MainMultiboard, 2, loop_i + 3 + SentinelUserCount, s)
		call SetMultiboardItemText(MainMultiboard, 3, loop_i + 3 + SentinelUserCount, cooldown2Text)
		set loop_i = loop_i + 1
	endloop
endfunction
