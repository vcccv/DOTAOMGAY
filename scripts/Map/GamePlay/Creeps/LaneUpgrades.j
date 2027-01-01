function SentinelSuperCreepCheckAction takes nothing returns boolean
	if (not(IsScourgeTopMeleeRaxAlive or IsScourgeMidMeleeRaxAlive or IsScourgeBotMeleeRaxAlive or IsScourgeTopRangedRaxAlive or IsScourgeMidRangedRaxAlive or IsScourgeBotRangedRaxAlive)) then
		call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, DisplayTextDuration[LocalPlayerId]* 2, GetObjectName('n04O') + " " + GetObjectName('n0C7'))
		call SetPlayerTechResearchedSwap('R00D',(GetPlayerTechCountSimple('R00D', SentinelPlayers[0]) + 30), SentinelPlayers[0])
		call SetPlayerTechResearchedSwap('R00C',(GetPlayerTechCountSimple('R00C', SentinelPlayers[0]) + 30), SentinelPlayers[0])
		call DisableTrigger(SentinelSuperCreepCheckTrig)
	endif
	return false
endfunction
function ScourgeSuperCreepCheckAction takes nothing returns boolean
	if (not(IsSentinelTopMeleeRaxAlive or IsSentinelMidMeleeRaxAlive or IsSentinelBotMeleeRaxAlive or IsSentinelTopRangedRaxAlive or IsSentinelMidRangedRaxAlive or IsSentinelBotRangedRaxAlive)) then
		call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, DisplayTextDuration[LocalPlayerId]* 2, GetObjectName('n04X') + " " + GetObjectName('n0C9'))
		call SetPlayerTechResearchedSwap('R009',(GetPlayerTechCountSimple('R009', ScourgePlayers[0]) + 30), ScourgePlayers[0])
		call SetPlayerTechResearchedSwap('R00B',(GetPlayerTechCountSimple('R00B', ScourgePlayers[0]) + 30), ScourgePlayers[0])
		call DisableTrigger(ScourgeSuperCreepCheckTrig)
	endif
	return false
endfunction
function CreepUpgerAction takes nothing returns nothing
	call SetPlayerTechResearchedSwap('R007',(GetPlayerTechCountSimple('R007', SentinelPlayers[0]) + 1), SentinelPlayers[0])
	call SetPlayerTechResearchedSwap('R00C',(GetPlayerTechCountSimple('R00C', SentinelPlayers[0]) + 1), SentinelPlayers[0])
	call SetPlayerTechResearchedSwap('R008',(GetPlayerTechCountSimple('R008', SentinelPlayers[0]) + 1), SentinelPlayers[0])
	call SetPlayerTechResearchedSwap('R00D',(GetPlayerTechCountSimple('R00D', SentinelPlayers[0]) + 1), SentinelPlayers[0])
	call SetPlayerTechResearchedSwap('R009',(GetPlayerTechCountSimple('R009', ScourgePlayers[0] ) + 1), ScourgePlayers[0] )
	call SetPlayerTechResearchedSwap('R003',(GetPlayerTechCountSimple('R003', ScourgePlayers[0] ) + 1), ScourgePlayers[0] )
	call SetPlayerTechResearchedSwap('R00A',(GetPlayerTechCountSimple('R00A', ScourgePlayers[0] ) + 1), ScourgePlayers[0] )
	call SetPlayerTechResearchedSwap('R00B',(GetPlayerTechCountSimple('R00B', ScourgePlayers[0] ) + 1), ScourgePlayers[0] )
	set IsNotUpgraded = false
endfunction

function SpawnSuperCreepsAction takes nothing returns nothing
	local integer i = 0
	local group g
	local unit u = null
	local real x1
	local real y1
	local real x2
	local real y2
	local integer array JOO
	local integer JRO = GetRandomInt(0, 2)
	local integer F2O = 0
	local string s = ""
	local unit u2
	if Mode__NoMid and Mode__NotTop and Mode__NotBot then
		return
	endif
	set JOO[0]='n003'
	set JOO[1]='n00E'
	set JOO[2]='n00D'
	set F2O = JOO[JRO]
	set JRO = GetRandomInt(0, 2)
	if Mode__OnlyMid then
		set JRO = 0
	endif
	if (Mode__NoMid and JRO == 0) or(Mode__NotTop and JRO == 2) or(Mode__NotBot and JRO == 1) then
		loop
			set JRO = GetRandomInt(0, 2)
		exitwhen(Mode__NoMid and JRO != 0) or(Mode__NotTop and JRO != 2) or(Mode__NotBot and JRO != 1)
		endloop
	endif
	if JRO == 0 then
		set x1 = GetRectCenterX(gg_rct_SentinelMidSuperCreepsSpawn)
		set y1 = GetRectCenterY(gg_rct_SentinelMidSuperCreepsSpawn)
		set x2 = GetRectCenterX(gg_rct_ScourgeMidSuperCreepsSpawn)
		set y2 = GetRectCenterY(gg_rct_ScourgeMidSuperCreepsSpawn)
		set i = 2
		set s = "中路"
	elseif JRO == 1 then
		set x1 = GetRectCenterX(gg_rct_SentinelBotSuperCreepsSpawn)
		set y1 = GetRectCenterY(gg_rct_SentinelBotSuperCreepsSpawn)
		set x2 = GetRectCenterX(gg_rct_ScourgeBotSuperCreepsSpawn)
		set y2 = GetRectCenterY(gg_rct_ScourgeBotSuperCreepsSpawn)
		set i = 3
		set s = "下路"
	else
		set x1 = GetRectCenterX(gg_rct_SentinelTopSuperCreepsSpawn)
		set y1 = GetRectCenterY(gg_rct_SentinelTopSuperCreepsSpawn)
		set x2 = GetRectCenterX(gg_rct_ScourgeTopSuperCreepsSpawn)
		set y2 = GetRectCenterY(gg_rct_ScourgeTopSuperCreepsSpawn)
		set i = 4
		set s = "上路"
	endif
	if F2O > 0 then
		set g = AllocationGroup(44)
		set u = CreateUnit(SentinelPlayers[0], F2O, x1, y1, 90)
		call GroupAddUnit(g, u)
		set u2 = CreateUnit(ScourgePlayers[0], F2O, x2, y2, 90)
		call GroupAddUnit(g, u2)
		call SetGroupUnitsNextWaypoint(g, i, JRO)
		/*
		if IsNotUpgraded and JRO != 0 then
			call GroupClear(g)
			if JRO == 1 then
				set TempInt = 1
				call GroupAddUnit(g, u)
				call ForGroup(g, function SetGroupUnitsNotupgradedSpeed)
				call GroupClear(g)
				set TempInt = 2
				call GroupAddUnit(g, u2)
				call ForGroup(g, function SetGroupUnitsNotupgradedSpeed)
			else
				set TempInt = 1
				call GroupAddUnit(g, u2)
				call ForGroup(g, function SetGroupUnitsNotupgradedSpeed)
				call GroupClear(g)
				set TempInt = 2
				call GroupAddUnit(g, u)
				call ForGroup(g, function SetGroupUnitsNotupgradedSpeed)
			endif
		endif
		*/
		call DisplayTimedTextToAllPlayer(bj_FORCE_ALL_PLAYERS, DisplayTextDuration[LocalPlayerId], "|c000000ff" + GetObjectName(F2O) + "|r 已向双方阵营的 " + s + " 路出发")
		call DeallocateGroup(g)
	endif
	set g = null
	set u = null
	set u2 = null
endfunction
