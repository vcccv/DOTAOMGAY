function XPX takes integer XQX, player p returns nothing
	if IsNoHeroLimit then
		call SetPlayerTechMaxAllowed(p, XQX, 0)
		set YQ[GetUnitPointValueByType(XQX)] = true
	endif
endfunction
function XSX takes integer XQX returns nothing
	call XPX(XQX, SentinelPlayers[1])
	call XPX(XQX, SentinelPlayers[2])
	call XPX(XQX, SentinelPlayers[3])
	call XPX(XQX, SentinelPlayers[4])
	call XPX(XQX, SentinelPlayers[5])
	call XPX(XQX, ScourgePlayers[1])
	call XPX(XQX, ScourgePlayers[2])
	call XPX(XQX, ScourgePlayers[3])
	call XPX(XQX, ScourgePlayers[4])
	call XPX(XQX, ScourgePlayers[5])
endfunction
function XTX takes integer XQX returns nothing
	if IsNoHeroLimit then
		call SetPlayerTechMaxAllowed(SentinelPlayers[1], XQX, 0)
		call SetPlayerTechMaxAllowed(SentinelPlayers[2], XQX, 0)
		call SetPlayerTechMaxAllowed(SentinelPlayers[3], XQX, 0)
		call SetPlayerTechMaxAllowed(SentinelPlayers[4], XQX, 0)
		call SetPlayerTechMaxAllowed(SentinelPlayers[5], XQX, 0)
		call SetPlayerTechMaxAllowed(ScourgePlayers[1], XQX, 0)
		call SetPlayerTechMaxAllowed(ScourgePlayers[2], XQX, 0)
		call SetPlayerTechMaxAllowed(ScourgePlayers[3], XQX, 0)
		call SetPlayerTechMaxAllowed(ScourgePlayers[4], XQX, 0)
		call SetPlayerTechMaxAllowed(ScourgePlayers[5], XQX, 0)
	endif
endfunction
function XUX takes player p returns nothing
	local integer i = 1
	local integer k = VWV
	if IsNoHeroLimit then
		loop
		exitwhen i > k
			call SetPlayerTechMaxAllowed(p, HeroListTypeId[i], 0)
			set i = i + 1
		endloop
		set i = VYV
		set k = HeroTypeMaxCount
		loop
		exitwhen i > k
			call SetPlayerTechMaxAllowed(p, HeroListTypeId[i], 0)
			set i = i + 1
		endloop
	endif
endfunction
function XWX takes nothing returns nothing
	call XUX(SentinelPlayers[1])
	call XUX(SentinelPlayers[2])
	call XUX(SentinelPlayers[3])
	call XUX(SentinelPlayers[4])
	call XUX(SentinelPlayers[5])
	call XUX(ScourgePlayers[1])
	call XUX(ScourgePlayers[2])
	call XUX(ScourgePlayers[3])
	call XUX(ScourgePlayers[4])
	call XUX(ScourgePlayers[5])
endfunction
function XYX takes player p returns nothing
	local integer i = 1
	local integer k = VWV
	if IsNoHeroLimit then
		loop
		exitwhen i > k
			call SetPlayerTechMaxAllowed(p, HeroListTypeId[i], 999)
			set i = i + 1
		endloop
		set i = VYV
		set k = HeroTypeMaxCount
		loop
		exitwhen i > k
			call SetPlayerTechMaxAllowed(p, HeroListTypeId[i], 999)
			set i = i + 1
		endloop
	endif
endfunction
function XZX takes nothing returns nothing
	call XYX(SentinelPlayers[1])
	call XYX(SentinelPlayers[2])
	call XYX(SentinelPlayers[3])
	call XYX(SentinelPlayers[4])
	call XYX(SentinelPlayers[5])
	call XYX(ScourgePlayers[1])
	call XYX(ScourgePlayers[2])
	call XYX(ScourgePlayers[3])
	call XYX(ScourgePlayers[4])
	call XYX(ScourgePlayers[5])
endfunction
function X_X takes nothing returns nothing
	local integer i
	local integer k
	local integer a = 0
	set i = 1
	set k = VWV
	loop
	exitwhen i > k
		set a = a + 1
		set WO[a] = i
		set i = i + 1
	endloop
	set i = VYV
	set k = HeroTypeMaxCount
	loop
	exitwhen i > k
		set a = a + 1
		set WO[a] = i
		set i = i + 1
	endloop
	set VO = a
endfunction
function X0X takes nothing returns integer
	local integer X1X = GetRandomInt(1, VO)
	local integer X2X = WO[X1X]
	set X2X = WO[X1X]
	if (1 == VO) then
		set WO[X1X] = 0
		return X2X
	endif
	if (X1X == VO) then
		set VO = VO -1
		return X2X
	endif
	set WO[X1X] = WO[VO]
	set VO = VO -1
	return X2X
endfunction
