function EFR takes player whichPlayer returns nothing
	local integer EGR
	local player EHR
	set EGR = 0
	loop
		set EHR = Player(EGR)
		if (PlayersAreCoAllied(whichPlayer, EHR) and whichPlayer != EHR) then
			call SetPlayerAlliance(whichPlayer, EHR, ALLIANCE_SHARED_VISION, true)
			call SetPlayerAlliance(whichPlayer, EHR, ALLIANCE_SHARED_CONTROL, true)
			call SetPlayerAlliance(EHR, whichPlayer, ALLIANCE_SHARED_CONTROL, true)
		endif
		set EGR = EGR + 1
	exitwhen EGR == 12
	endloop
	set EHR = null
endfunction
function Y3O takes nothing returns nothing
	local integer index = S2I(SubString(GetEventPlayerChatString(), 9, StringLength(GetEventPlayerChatString())))
	local integer i = 1
	local player p
	local string KGX
	if GOV then
		if (TS < 10) then
			set KGX = I2S(QS) + ":0" + I2S(TS)
		else
			set KGX = I2S(QS) + ":" + I2S(TS)
		endif
		if index < 1 or GRV[index]== false then
			loop
			exitwhen i > 5
				set p = SentinelPlayers[i]
				if IsPlayerPlaying(p) and((GetGameTime())-TQ[GetPlayerId(p)])> 300. and GRV[GetPlayerId(p)]== false and not IsPickingHero then
					set GRV[GetPlayerId(p)] = true
					call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., PlayerColorHex[GetPlayerId(p)] +(PlayersName[GetPlayerId((p))]) + "|r" + " " + GetObjectName('n05G') + " " + R2S(((GetGameTime())-TQ[GetPlayerId(p)])/ 60) + " " + GetObjectName('N05F'))
					call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., GetObjectName('n05O') + " |cff99ccff-kickafk " + I2S(GetPlayerId(p)) + " |r " + GetObjectName('n05P'))
					call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., " ")
				endif
				set p = ScourgePlayers[i]
				if IsPlayerPlaying(p) and((GetGameTime())-TQ[GetPlayerId(p)])> 300. and GRV[GetPlayerId(p)]== false and not IsPickingHero then
					set GRV[GetPlayerId(p)] = true
					call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., PlayerColorHex[GetPlayerId(p)] +(PlayersName[GetPlayerId((p))]) + "|r" + " " + GetObjectName('n05G') + " " + R2S(((GetGameTime())-TQ[GetPlayerId(p)])/ 60) + " " + GetObjectName('N05F'))
					call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., GetObjectName('n05O') + " |cff99ccff-kickafk " + I2S(GetPlayerId(p)) + " |r " + GetObjectName('n05P'))
					call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., " ")
				endif
				set i = i + 1
			endloop
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., " ")
		elseif IsPlayerPlaying(Player(index)) and IsPlayerAlly(GetTriggerPlayer(), Player(index)) then
			call DisplayTimedTextToPlayer(Player(index), 0, 0, 3600, "|c00ff0303" + GetObjectName('n05E') + "|r")
			call L1X(Player(index))
			set PlayerOnlineStateString[GetPlayerId(Player(index))] = "|c00555555" + KGX + "|r"
			call RemovePlayer(Player(index), PLAYER_GAME_RESULT_DEFEAT)
			call EFR(Player(index))
			if Mode__SwitchOn then
				call C0X(Player(index))
			endif
			set EJV[GetPlayerId(Player(index))] = true
			call L0X(Player(index))
			call DisplayTimedTextToAllPlayer(AllPlayerForce, 30., "|c00ff0303" +(PlayersName[GetPlayerId((Player(index)))]) + " " + GetObjectName('n05E') + "|r")
		endif
	endif
	set p = null
endfunction
function EJR takes nothing returns nothing
	local integer i = 1
	local player p
	local integer x = 0
	if GOV then
		loop
		exitwhen i > 5
			set p = SentinelPlayers[i]
			if IsPlayerPlaying(p) and((GetGameTime())-TQ[GetPlayerId(p)])/ 60 > .2 then
				set x = x + 1
				call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., PlayerColorHex[GetPlayerId(p)] +(PlayersName[GetPlayerId((p))]) + "|r" + " " + GetObjectName('n05D') + " " + R2S(((GetGameTime())-TQ[GetPlayerId(p)])/ 60) + " " + GetObjectName('N05F'))
			endif
			set p = ScourgePlayers[i]
			if IsPlayerPlaying(p) and((GetGameTime())-TQ[GetPlayerId(p)])/ 60 > .2 then
				set x = x + 1
				call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., PlayerColorHex[GetPlayerId(p)] +(PlayersName[GetPlayerId((p))]) + "|r" + " " + GetObjectName('n05D') + " " + R2S(((GetGameTime())-TQ[GetPlayerId(p)])/ 60) + " " + GetObjectName('N05F'))
			endif
			set i = i + 1
		endloop
		if x < 1 then
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., GetObjectName('N05Q'))
		else
			call DisplayTimedTextToPlayer(GetTriggerPlayer(), 0, 0, 15., " ")
		endif
	endif
	set p = null
endfunction
