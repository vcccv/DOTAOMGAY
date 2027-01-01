function W6X takes unit killingUnit, unit triggerUnit returns nothing
	local player p = GetOwningPlayer(killingUnit)
	local string s
	local integer W7X = SMX(triggerUnit, killingUnit)
	local integer i = 1
	local integer pid
	local integer goldBonus = 150
	if p == SentinelPlayers[0]or p == ScourgePlayers[0] then
		call SSX(triggerUnit, killingUnit, goldBonus)
		set s = SLX(triggerUnit, killingUnit) + " " + GetObjectName('n04W') + " |c00ff0303" + GetObjectName('n04Y') + GetObjectName('n049') + "|r "
		call SetTopMessageText(s, 8.)
		if W7X > 1 then
			set s = s + "(+" + I2S(goldBonus) + " " + GetObjectName('n044') + ")"
		else
			set s = s + "(+" + I2S(goldBonus) + " " + GetObjectName('n045') + ")"
		endif
		loop
		exitwhen i > 5
			if IsPlayerSentinel(GetOwningPlayer(killingUnit)) then
				set pid = GetPlayerId(SentinelPlayers[i])
			else
				set pid = GetPlayerId(ScourgePlayers[i])
			endif
			set i = i + 1
		endloop
	else
		set pid = GetPlayerId(p)
		set s = PlayerColorHex[pid] +(PlayersName[pid]) + "|r " + GetObjectName('n04W') + " |c00ff0303" + GetObjectName('n04Y') + GetObjectName('n049') + "|r "
		call SetTopMessageText(s, 8.)
		set s = s + "(+" + I2S(goldBonus) + " " + GetObjectName('n045') + ")"
		call B8X(p, goldBonus, PlayerHeroes[pid])
		set PlayersReliableGold[pid] = PlayersReliableGold[pid] + goldBonus
	endif
	call DisplayTimedTextToAllPlayer(AllPlayerForce, DisplayTextDuration[LocalPlayerId], s)
	call BWX(snd_FirstBlood)
	set PR = true
	set p = null
endfunction
function W8X takes nothing returns nothing
	local unit killingUnit = GetKillingUnit()
	local unit triggerUnit = GetTriggerUnit()
	local player pk = GetOwningPlayer(killingUnit)
	if PR == false then
		if pk != NeutralCreepPlayer and killingUnit != null and IsPlayerEnemy(GetOwningPlayer(triggerUnit), pk) then
			if pk == SentinelPlayers[0]or pk == ScourgePlayers[0] then
				if SMX(triggerUnit, killingUnit)> 0 then
					call W6X(killingUnit, triggerUnit)
				endif
			else
				call W6X(killingUnit, triggerUnit)
			endif
		endif
	endif
	set killingUnit = null
	set triggerUnit = null
endfunction
