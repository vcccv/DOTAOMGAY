function XJX takes nothing returns nothing
	if (IsPlayerPlaying(GetEnumPlayer())) then
		set bj_forceCountPlayers = bj_forceCountPlayers + 1
	endif
endfunction
function XKX takes force f returns integer
	set bj_forceCountPlayers = 0
	call ForForce(f, function XJX)
	return bj_forceCountPlayers
endfunction
function XLX takes nothing returns nothing
	if GetPlayerSlotState(GetEnumPlayer()) == PLAYER_SLOT_STATE_PLAYING then
		if GetEnumPlayer() != Player( 13) and GetEnumPlayer() != Player( 14) then
			set bj_forceCountPlayers = bj_forceCountPlayers + 1
		endif
	endif
endfunction
function XMX takes force f returns integer
	set bj_forceCountPlayers = 0
	call ForForce(f, function XLX)
	return bj_forceCountPlayers
endfunction

function GetHostPlayer takes nothing returns nothing
	local integer i = 1
	set HostPlayer = SentinelPlayers[1]
	loop
	exitwhen IsPlayerPlaying(HostPlayer) or i > 5
		set i = i + 1
		set HostPlayer = SentinelPlayers[i]
	endloop
	if IsPlayerPlaying(HostPlayer) == false then
		set HostPlayer = ScourgePlayers[1]
		set i = 1
		loop
		exitwhen IsPlayerPlaying(HostPlayer) or i > 5
			set i = i + 1
			set HostPlayer = ScourgePlayers[i]
		endloop
	endif
endfunction
