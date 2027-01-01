function SIX takes integer whichUnit, integer targetUnit returns boolean
	local integer i = AssistListCurrentMaxNumber -1
	local real SAX = 0
	local real ECX =(GetGameTime())
	local integer count = 0
	loop
	exitwhen i == AssistListCurrentMaxNumber or SAX > ASSIST_DURATION or count > 200
		if i == 0 then
			set i = 8000 -1
		endif
		set count = count + 1
		set SAX = ECX -AssistListTime[i]
		if AssistListSourcePlayerId[i]== whichUnit and AssistListTargetPlayerId[i]== targetUnit and SAX < ASSIST_DURATION then
			set AssistListSourcePlayerId[i] = 0
			set AssistListTargetPlayerId[i] = 0
			return true
		endif
		set i = i -1
	endloop
	return false
endfunction
function SNX takes integer whichUnit, integer targetUnit returns boolean
	local integer i = AssistListCurrentMaxNumber -1
	local real SAX = 0
	local real ECX =(GetGameTime())
	local integer count = 0
	loop
	exitwhen i == AssistListCurrentMaxNumber or SAX > ASSIST_DURATION or count > 200
		if i == 0 then
			set i = 8000 -1
		endif
		set count = count + 1
		set SAX = ECX -AssistListTime[i]
		if AssistListSourcePlayerId[i]== whichUnit and AssistListTargetPlayerId[i]== targetUnit and SAX < ASSIST_DURATION then
			return true
		endif
		set i = i -1
	endloop
	return false
endfunction

function SCX takes unit SDX, unit SFX returns string
	local integer i = 1
	local integer SGX = GetPlayerId(GetOwningPlayer(SDX))
	local integer SHX = GetPlayerId(GetOwningPlayer(SFX))
	local integer BOX
	local string SJX = " " + GetObjectName('n0JY') + " "
	local boolean SKX = false
	loop
	exitwhen i > 5
		if IsPlayerSentinel(GetOwningPlayer(SFX)) then
			set BOX = GetPlayerId(SentinelPlayers[i])
		else
			set BOX = GetPlayerId(ScourgePlayers[i])
		endif
		if SHX != BOX and SIX(BOX, SGX) then
			set PlayerAssistCount[BOX] = PlayerAssistCount[BOX] + 1
			call StoreDrCacheData("Assist" + I2S(BOX), SGX)
			if SKX then
				set SJX = SJX + "/" + PlayerColorHex[BOX] +(PlayersName[GetPlayerId((Player(BOX)))]) + "|r"
			else
				set SJX = SJX + PlayerColorHex[BOX] +(PlayersName[GetPlayerId((Player(BOX)))]) + "|r"
			endif
			set SKX = true
		endif
		set i = i + 1
	endloop
	if SKX then
		return SJX
	endif
	return " "
endfunction
function SLX takes unit SDX, unit SFX returns string
	local integer i = 1
	local integer SGX = GetPlayerId(GetOwningPlayer(SDX))
	local integer SHX = GetPlayerId(GetOwningPlayer(SFX))
	local integer BOX
	local string SJX = ""
	local boolean SKX = false
	loop
	exitwhen i > 5
		if IsPlayerSentinel(GetOwningPlayer(SFX)) then
			set BOX = GetPlayerId(SentinelPlayers[i])
		else
			set BOX = GetPlayerId(ScourgePlayers[i])
		endif
		if SHX != BOX and SNX(BOX, SGX) then
			if SKX then
				set SJX = SJX + "/" + PlayerColorHex[BOX] +(PlayersName[GetPlayerId((Player(BOX)))]) + "|r"
			else
				set SJX = SJX + PlayerColorHex[BOX] +(PlayersName[GetPlayerId((Player(BOX)))]) + "|r"
			endif
			set SKX = true
		endif
		set i = i + 1
	endloop
	if SKX then
		return SJX
	endif
	return " "
endfunction
function SMX takes unit SDX, unit SFX returns integer
	local integer i = 1
	local integer SGX = GetPlayerId(GetOwningPlayer(SDX))
	local integer SHX = GetPlayerId(GetOwningPlayer(SFX))
	local integer BOX
	local integer count = 0
	loop
	exitwhen i > 5
		if IsPlayerSentinel(GetOwningPlayer(SFX)) then
			set BOX = GetPlayerId(SentinelPlayers[i])
		else
			set BOX = GetPlayerId(ScourgePlayers[i])
		endif
		if SHX != BOX and SNX(BOX, SGX) then
			set count = count + 1
		endif
		set i = i + 1
	endloop
	return count
endfunction
function SPX takes unit SDX, unit SFX returns boolean
	local integer i = 1
	local integer SGX = GetPlayerId(GetOwningPlayer(SDX))
	local integer SHX = GetPlayerId(GetOwningPlayer(SFX))
	local integer BOX
	local string SJX = " Assists: "
	local boolean SKX = false
	local integer x = 1
	set E1V[1] = null
	set E1V[2] = null
	set E1V[3] = null
	set E1V[4] = null
	set E1V[5] = null
	loop
	exitwhen i > 5
		if IsPlayerSentinel(GetOwningPlayer(SFX)) then
			set BOX = GetPlayerId(SentinelPlayers[i])
		else
			set BOX = GetPlayerId(ScourgePlayers[i])
		endif
		if SHX != BOX and SNX(BOX, SGX) then
			set E1V[x] = Player(BOX)
			set x = x + 1
			set SKX = true
		endif
		set i = i + 1
	endloop
	return SKX
endfunction
function SQX takes unit u returns unit
	if GetUnitAbilityLevel(u,'A1EL')> 0 then
		return CreateUnit(GetOwningPlayer(u),'e00E', GetUnitX(u), GetUnitY(u), 0)
	endif
	return u
endfunction
function SSX takes unit SDX, unit SFX, real L_X returns nothing
	local integer i = 1
	local integer count = 0
	call SPX(SDX, SFX)
	loop
	exitwhen i > 5
		if E1V[i]!= null then
			set count = count + 1
		endif
		set i = i + 1
	endloop
	set i = 1
	loop
	exitwhen i > 5
		if E1V[i]!= null then
			set PlayersReliableGold[GetPlayerId(E1V[i])] = PlayersReliableGold[GetPlayerId(E1V[i])] + R2I(L_X / count)
			call B8X(E1V[i], R2I(L_X / count), PlayerHeroes[GetPlayerId(E1V[i])])
		endif
		set i = i + 1
	endloop
endfunction
