function U6X takes nothing returns nothing
	set IS[LoadInteger(HY, GetHandleId(GetExpiredTimer()), 0)] = 0
endfunction
// 英雄阵亡
function U7X takes nothing returns nothing
	local boolean U8X = false
	local unit U9X = GetDyingUnit()
	local unit WVX = GetKillingUnit()
	local player WEX = GetOwningPlayer(WVX)
	local player WXX = GetOwningPlayer(U9X)
	local integer WOX
	local integer WRX
	local integer WIX = 0
	local integer WAX = 0
	local boolean WNX = false
	local string WBX = ""
	local string WCX = ""
	local string WDX = ""
	local integer WFX
	local string WGX
	local string WHX
	local string WJX
	local string WKX
	local boolean WLX = false
	local real WMX = 1
	local real WPX = 1
	local real WQX = 0
	local integer WSX = 0
	local trigger t
	local real WTX
	local integer WUX
	local integer unittypeId
	local integer WWX = GetPlayerState(WXX, PLAYER_STATE_RESOURCE_GOLD)
	local integer WYX = WWX -PlayersReliableGold[GetPlayerId(WXX)]
	local unit WZX
	local unit W_X
	local string W0X
	local boolean W1X = LoadInteger(HY, GetHandleId(U9X), 4418) == 1 or(LoadInteger(HY, GetHandleId(U9X), 4419) == 1)
	local item it
	if W1X then
		set UF[GetPlayerId(WXX)] = true
	endif
	if LoadInteger(HY, GetHandleId(U9X), 4333) == 1 or LoadInteger(HY, GetHandleId(U9X), 4334) == 1 then
		set WVX = PlayerHeroes[GetPlayerId(LoadPlayerHandle(HY, GetHandleId(U9X), 4333))]
		set WEX = GetOwningPlayer(WVX)
		set WSX = 30
	endif
	if WVX == null and LoadInteger(HY, GetHandleId(U9X), 4500) == 1 then
		set WVX = QEV
		set WEX = GetOwningPlayer(WVX)
	endif
	set WUX = SMX(U9X, WVX)
	if IsPlayerAlly(WEX, WXX) and((LoadInteger(HY, GetHandleId(WVX), 4328)) == 1) and PG != null then
		set WVX = PG
		set WEX = GetOwningPlayer(WVX)
	endif
	if T9X(WVX, WXX, WEX) == false and WUX == 1 and IsPlayerValid(WEX) == false and WEX != NeutralCreepPlayer then
		call SPX(U9X, WVX)
		set WEX = E1V[1]
		set WVX = PlayerHeroes[GetPlayerId(WEX)]
	endif
	set M2[GetPlayerId(GetOwningPlayer(U9X))] = true
	if WEX == null then
		set WEX = WXX
	endif
	if IsUnitDummy(WVX) then
		set WVX = PlayerHeroes[GetPlayerId(WEX)]
	endif
	if IsPlayerEnemy(WEX, WXX) and WEX != Player(12) then
		call UGX(WVX)
	endif
	if Mode__ItemDrop and GetUnitTypeId(U9X)!='H00J' then
		set it = UnitRemoveItemFromSlot(U9X, GetRandomInt(0, 5))
		if GetItemTypeId(it)=='I00K' then
			call CreateItem('I00G', GetItemX(it), GetItemY(it))
			call RemoveItem(it)
		endif
		set it = null
	endif
	set WOX = GetPlayerId(WEX)
	set WRX = GetPlayerId(WXX)
	if IsPlayerSentinel(WXX) then
		if IsPlayerSentinel(WEX) then
			set U8X = true
			if (WEX == WXX) then
				call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], PlayerColorHex[WRX] + PlayersName[WRX] + "|r " + GetObjectName('n03R'))
			else
				call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], GetKillHeroDisplayText(WXX, WEX))
			endif
		elseif IsPlayerScourge(WEX) then
			set WNX = true
			set PlayerHeroDeathCount[GetPlayerId(SentinelPlayers[0])] = PlayerHeroDeathCount[GetPlayerId(SentinelPlayers[0])] + 1
			set PlayerKillHerosCount[GetPlayerId(ScourgePlayers[0])] = PlayerKillHerosCount[GetPlayerId(ScourgePlayers[0])] + 1
			set FS[2] = FS[2] + 1
			set FS[1] = 0
			if WEX != ScourgePlayers[0] then
				set PlayerKillHerosCount[WOX] = PlayerKillHerosCount[WOX] + 1
				set XS[WOX] = XS[WOX] + 1
			endif
		endif
	elseif IsPlayerScourge(WXX) then
		if IsPlayerScourge(WEX) then
			set U8X = true
			if (WEX == WXX) then
				call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], PlayerColorHex[WRX] +(PlayersName[WRX]) + "|r " + GetObjectName('n03R'))
			else
				call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], GetKillHeroDisplayText(WXX, WEX))
			endif
		elseif IsPlayerSentinel(WEX) then
			set WNX = true
			set PlayerHeroDeathCount[GetPlayerId(ScourgePlayers[0])] = PlayerHeroDeathCount[GetPlayerId(ScourgePlayers[0])] + 1
			set PlayerKillHerosCount[GetPlayerId(SentinelPlayers[0])] = PlayerKillHerosCount[GetPlayerId(SentinelPlayers[0])] + 1
			set FS[1] = FS[1] + 1
			set FS[2] = 0
			if WEX != SentinelPlayers[0] then
				set PlayerKillHerosCount[WOX] = PlayerKillHerosCount[WOX] + 1
				set XS[WOX] = XS[WOX] + 1
			endif
		endif
	endif
	if WEX == NeutralCreepPlayer then
		set WNX = false
		if GetUnitTypeId(WVX)=='n00L' then
			call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], PlayerColorHex[WRX] + PlayersName[WRX] + "|r " + GetObjectName('n03T'))
		else
			call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], PlayerColorHex[WRX] + PlayersName[WRX] + "|r " + GetObjectName('n03U'))
		endif
		set U8X = true
	endif
	if X4 then
		call PlaySoundAtPosition(snd_RemoteMinesKill, GetUnitX(U9X), GetUnitY(U9X))
	endif
	call StoreDrCacheData("Hero" + I2S(WRX), WOX)
	if XS[WOX]> PlayerMaxSuccessionKillCount[WOX] then
		set PlayerMaxSuccessionKillCount[WOX] = XS[WOX]
	endif
	set WFX = XS[WRX]
	if WFX > 2 and U8X == false then
		if WFX == 3 then
			set WBX = "|c0000ff40" + GetObjectName('n04L') + "|r"
		elseif WFX == 4 then
			set WBX = "|c00400080" + GetObjectName('n04N') + "|r"
		elseif WFX == 5 then
			set WBX = "|c00ff0080" + GetObjectName('n04M') + "|r"
		elseif WFX == 6 then
			set WBX = "|c00ff8000" + GetObjectName('n04J') + "|r"
		elseif WFX == 7 then
			set WBX = "|c00808000" + GetObjectName('n04I') + "|r"
		elseif WFX == 8 then
			set WBX = "|c00ff80ff" + GetObjectName('n03V') + "|r"
		elseif WFX == 9 then
			set WBX = "|c00ff0000" + GetObjectName('n03W') + "|r"
		elseif WFX >= 10 then
			set WBX = "|c00ff8000" + GetObjectName('n03X') + "|r"
		endif
		set WIX =(IMinBJ(WFX, 10)-2)* 60
	endif
	set WFX = XS[WOX]
	set WZX = WVX
	if IsUnitType(WZX, UNIT_TYPE_HERO) == false then
		set WZX = PlayerHeroes[GetPlayerId(GetOwningPlayer(WZX))]
	endif
	set W_X = U9X
	if IsUnitType(W_X, UNIT_TYPE_HERO) == false then
		set W_X = PlayerHeroes[GetPlayerId(GetOwningPlayer(W_X))]
	endif
	if U8X == false and WNX then
	endif
	if WFX > 2 and U8X == false then
		if WFX == 3 then
			call BWX(snd_KillingSpree)
			set WCX = " " + GetObjectName('n04K') + " |c0000ff40" + GetObjectName('n04L') + "|r" + GetObjectName('n049')
		elseif WFX == 4 then
			call BWX(snd_Dominating)
			set WCX = " " + GetObjectName('n04H') + " |c00400080" + GetObjectName('n04N') + "|r" + GetObjectName('n049')
		elseif WFX == 5 then
			call BWX(snd_MegaKill)
			set WCX = " " + GetObjectName('n04G') + " |c00ff0080" + GetObjectName('n04M') + "|r" + GetObjectName('n049')
		elseif WFX == 6 then
			call BWX(snd_Unstoppable)
			set WCX = " " + GetObjectName('n04H') + " |c00ff8000" + GetObjectName('n04J') + "|r" + GetObjectName('n04A')
		elseif WFX == 7 then
			call BWX(snd_WickedSick)
			set WCX = " " + GetObjectName('n04H') + " |c00808000" + GetObjectName('n04I') + "|r" + GetObjectName('n04A')
		elseif WFX == 8 then
			call BWX(snd_MonsterKill)
			set WCX = " " + GetObjectName('n04G') + " |c00ff80ff" + GetObjectName('n03V') + "|r" + GetObjectName('n04A')
		elseif WFX == 9 then
			call BWX(snd_GodLike)
			set WCX = " " + GetObjectName('n04H') + " |c00ff0000" + GetObjectName('n03W') + "|r" + GetObjectName('n04B')
		elseif WFX >= 10 then
			call BWX(snd_HolyShit)
			set WCX = " " + GetObjectName('n04H') + " |c00ff8000" + GetObjectName('n03X') + "|r. " + GetObjectName('n04F') + GetObjectName('n04B')
		endif
	endif
	if U8X == false then
		set WIX = WIX + 100 + GetHeroLevel(U9X)* 9
		set WGX = PlayerColorHex[WRX] +(PlayersName[GetPlayerId((WXX))]) + "|r"
		set WHX = PlayerColorHex[WOX] +(PlayersName[GetPlayerId((WEX))]) + "|r"
		set WKX = "|c00FFDC00" + I2S(WIX)
		if LoadInteger(OtherHashTable2,'Assi', GetPlayerId(WEX))> 0 then
			set WKX = WKX + "(+" + I2S(LoadInteger(OtherHashTable2,'Assi', GetPlayerId(WEX))) + ")"
		endif
		set WKX = WKX + "|r"
		if WEX == SentinelPlayers[0]or WEX == ScourgePlayers[0] then
			if WUX == 0 then
				if WEX == SentinelPlayers[0] then
					set WJX = WHX + " " + GetObjectName('n042') + " " + WGX + GetObjectName('n043') + GetObjectName('n049') + " " + WKX + " " + GetObjectName('n044') + "."
					call T1X(WEX, WIX)
				elseif WEX == ScourgePlayers[0] then
					set WJX = WHX + " " + GetObjectName('n042') + " " + WGX + GetObjectName('n043') + GetObjectName('n049') + " " + WKX + " " + GetObjectName('n044') + "."
					call T1X(WEX, WIX)
				endif
			elseif WUX > 1 then
				set WJX = WHX + " " + GetObjectName('n042') + " " + WGX + GetObjectName('n043') + GetObjectName('n049') + " " + WKX + " " + GetObjectName('n044') + "."
				call SSX(U9X, WVX, WIX)
			endif
		elseif WBX == ""and WCX == ""then
			set WJX = WHX + " " + GetObjectName('n042') + " " + WGX + GetObjectName('n043') + " " + GetObjectName('n04C') + " " + WKX + " " + GetObjectName('n045') + GetObjectName('n049')
		elseif WBX == ""and WCX != ""then
			set WJX = WHX + " " + GetObjectName('n042') + " " + WGX + GetObjectName('n043') + " " + GetObjectName('n04C') + " " + WKX + " " + GetObjectName('n045') + GetObjectName('n049')
		elseif WBX != ""and WCX == ""then
			set WJX = WHX + " " + GetObjectName('n048') + " " + WGX + GetObjectName('n047') + " " + WBX + " " + GetObjectName('n046') + " " + WKX + " " + GetObjectName('n045') + GetObjectName('n049')
		elseif WBX != ""and WCX != ""then
			set WJX = WHX + " " + GetObjectName('n048') + " " + WGX + GetObjectName('n047') + " " + WBX + " " + GetObjectName('n046') + " " + WKX + " " + GetObjectName('n045') + GetObjectName('n049')
		endif
		if WNX then
			set WDX = SCX(U9X, WVX)
		endif
		call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], WJX + WDX)
		if WCX != ""then
			//call SetTopMessageText(WHX + WCX, 8.)
			call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], WHX + WCX)
		endif
		set PlayersReliableGold[WOX] = PlayersReliableGold[WOX] + WIX
		// 击杀钱奖励
		call B8X(WEX, WIX, U9X)
		set PlayerKillHeroBonus[WOX] = PlayerKillHeroBonus[WOX] + WIX
		if FS[1]> 4 then
			call TYX(0)
		endif
		if FS[2]> 4 then
			call TYX(1)
		endif
	endif
	if GetItemOfTypeFromUnit(U9X, ItemRealId[Item_Bloodstone]) != null then
		if GetItemCharges(GetItemOfTypeFromUnit(U9X, ItemRealId[Item_Bloodstone]))> 0 then
			set WQX =-1 *(3 * GetItemCharges(GetItemOfTypeFromUnit(U9X, ItemRealId[Item_Bloodstone])))
		endif
	endif
	// 死亡会掉英雄等级*30的钱 但不会掉超出可靠金钱的部分
	set WAX = GetHeroLevel(U9X)* 30
	if WAX > WYX then
		set WAX = WYX
	endif
	call TGX(U9X)
	if GetItemOfTypeFromUnit(WVX, ItemRealId[Item_Bloodstone]) != null and GetUnitDistanceEx(WVX, U9X)> 1600 then
		call SetItemCharges(GetItemOfTypeFromUnit(WVX, ItemRealId[Item_Bloodstone]), GetItemCharges(GetItemOfTypeFromUnit(WVX, ItemRealId[Item_Bloodstone])) + 1)
	endif
	call TSX(U9X)
	call TQX(U9X)
	set TempUnit = U9X
	set MissileHitTargetUnit = WVX
	call ExecuteFunc("FleshHeapOnHeroDeath")
	if WLX == false then
		set PlayerHeroDeathLossGold[WRX] = PlayerHeroDeathLossGold[WRX] + WAX
		call T4X(U9X, WAX)
	endif
	call SaveInteger(HY,(400 + WOX),(450 + WRX),((LoadInteger(HY,(400 + WOX),(450 + WRX))) + 1))
	call SaveInteger(HY,(400 + WRX),(500 + WOX),((LoadInteger(HY,(400 + WRX),(500 + WOX))) + 1))
	call TimerStart(MS[WOX], 18, false, function U6X)
	if U8X == false and WEX != SentinelPlayers[0]and WEX != ScourgePlayers[0]and WEX != NeutralCreepPlayer then
		set IS[WOX] = IS[WOX] + 1
		if IS[WOX]== 2 then
			set PlayerDoubleKillCount[WOX] = PlayerDoubleKillCount[WOX] + 1
			call SaveInteger(HY,'0SND','0PID', WOX)
			set W0X = GetObjectName('n04S')
			call T0X(PlayerColorHex[WOX] +(PlayersName[GetPlayerId((WEX))]) + "|r " + GetObjectName('n04D') + " |c000000ff" + W0X + "|r" + GetObjectName('n049'), 1)
		endif
		if IS[WOX]== 3 then
			set PlayerTripleKillCount[WOX] = PlayerTripleKillCount[WOX] + 1
			call SaveInteger(HY,'0SND','0PID', WOX)
			set W0X = GetObjectName('n04E')
			call T0X(PlayerColorHex[WOX] +(PlayersName[GetPlayerId((WEX))]) + "|r " + GetObjectName('n04D') + " |c0000ff40" + W0X + "|r" + GetObjectName('n04B'), 2)
		endif
		if IS[WOX]== 4 then
			set PlayerTripleKillCount[WOX] = PlayerTripleKillCount[WOX] + 1
			call SaveInteger(HY,'0SND','0PID', WOX)
			set W0X = GetObjectName('n0HJ')
			call T0X(PlayerColorHex[WOX] +(PlayersName[GetPlayerId((WEX))]) + "|r " + GetObjectName('n04D') + " |c0000FFFF" + W0X + "|r" + GetObjectName('n04B'), 3)
		endif
		if IS[WOX]> 4 then
			set PlayerTripleKillCount[WOX] = PlayerTripleKillCount[WOX] + 1
			call SaveInteger(HY,'0SND','0PID', WOX)
			set W0X = GetObjectName('n0HK')
			call T0X(PlayerColorHex[WOX] +(PlayersName[GetPlayerId((WEX))]) + "|r " + GetObjectName('n04K') + " |c0000AAFF" + W0X + "|r" + GetObjectName('n04B'), 4)
		endif
	endif
	if (U8X == false) then
		set XS[WRX] = 0
	endif
	set XS[0] = 0
	set XS[6] = 0
	set PlayerHeroDeathCount[WRX] = PlayerHeroDeathCount[WRX] + 1
	if WLX then
		set WMX = .4
	endif
	if U8X and(GetUnitAbilityLevel(U9X,'A06B') + GetUnitAbilityLevel(U9X,'A471')> 0) then
		if GetUnitAbilityLevel(U9X,'A06B')> 0 then
			set WPX = .5
		else
			set WPX = .3
		endif
	else
		if GetUnitAbilityLevel(U9X,'A471')> 0 then
			set WPX = .8
			set TempUnit = U9X
			call ExecuteFunc("SuicideSquadOnForcedDetonate")
		endif
	endif
	set WTX =((GetHeroLevel(U9X)* 3.8 + 5 + R2I(LoadReal(OtherHashTable, GetHandleId(U9X), 26)))* WPX + WSX) + R2I(WQX)
	if Mode__FastRespawn then
		set WTX = WTX * .5
	endif
	if M3 then
		set PlayerDeathTime[WRX] = 0
		call TimerStart(PS[WRX], 1., false, null)
	else
		set PlayerDeathTime[WRX] = PlayerDeathTime[WRX] + R2I(WTX)
		if GV then
			call StoreDrCacheData("LoD_DeadFor_" + R2S(WTX), GetPlayerId(WXX))
		endif
		call TimerStart(PS[WRX], WTX, false, null)
	endif
	call TriggerExecute(UpdateMainMultiboardPlayerKDATrig)
	if not Mode__DeathMatch then
		call CreateHeroReviveTimer(U9X, WTX)
	else
		// 死亡竞赛
		if IsPlayerSentinel(WXX) then
			set TeamHeroKillsCount[0] = TeamHeroKillsCount[0] + 1
		endif
		if IsPlayerScourge(WXX) then
			set TeamHeroKillsCount[1] = TeamHeroKillsCount[1] + 1
		endif
		// debug call SingleDebug( "记录单位 索引" + I2S( WRX ) + GetUnitName(U9X))
		set PlayerLastHero[WRX] = U9X
		if GetUnitTypeId(U9X)=='H00J' then
			// 如果是米波 找本体
			set PlayerLastHero[WRX]=(LoadUnitHandle(HY,(GetHandleId(GetOwningPlayer(U9X))), 699))
		endif
		if Mode__HolyShitLimit and WFX >= 10 then
			call SaveBoolean(HY, GetHandleId(U9X),'suic', true)
	
			if IsPlayerSentinel(WEX) then
				set TeamHeroKillsCount[1] = TeamHeroKillsCount[1] - 5
				set TeamHeroUseLivesCount[0] = TeamHeroUseLivesCount[0] - 5
			endif
			if IsPlayerScourge(WEX) then
				set TeamHeroKillsCount[0] = TeamHeroKillsCount[0] - 5
				set TeamHeroUseLivesCount[1] = TeamHeroUseLivesCount[1] - 5
			endif
			set XS[WOX] = 0
			if UnitAlive(WVX) then
				call KillUnit(WVX)
				call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], PlayerColorHex[WOX] +(PlayersName[GetPlayerId((WEX))]) + "|r 已经 |c00ff8000" + GetObjectName('n03X') + "|r 并自动死亡，其队伍额外增加5条生命值。")
			else
				call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], PlayerColorHex[WOX] +(PlayersName[GetPlayerId((WEX))]) + "|r 已经 |c00ff8000" + GetObjectName('n03X') + "|r ，其队伍额外增加5条生命值。")
			endif
		endif
		if TeamHeroKillsCount[0] == DeathMatch__MaxLives then
			call TriggerExecute(WorldTreeDeathTrig)
		endif
		if TeamHeroKillsCount[1] == DeathMatch__MaxLives then
			call TriggerExecute(FrozenThroneDeathTrig)
		endif
		if (GetUnitAbilityLevel(U9X,'Z234')> 0) then
			call ExecuteFunc("SpinWebOnCleanupAll")
		elseif GetUnitAbilityLevel(U9X,'Q231')> 0 then
			set VK = U9X
			call ExecuteFunc("W4X")
		elseif GetUnitAbilityLevel(U9X,'A0CY')> 0 then
			set VK = U9X
			call ExecuteFunc("GrowOnHeroCleanup")
		endif
	endif
	set U9X = null
	set WVX = null
	set WEX = null
	set WXX = null
	set t = null
	set WZX = null
	set W_X = null
endfunction
