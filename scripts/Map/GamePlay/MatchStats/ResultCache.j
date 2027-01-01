function GetPlayerChacheKey takes integer i returns string
	if i == 10 then
		return ":"
	elseif i == 11 then
		return ";"
	endif
	return I2S(i)
endfunction

function StorePlayerCacheData takes string missionKey, string key, integer value returns nothing
	call StoreInteger(PlayerCache, missionKey, key, value)
	call SyncStoredInteger(PlayerCache, missionKey, key)
endfunction
function StoreMetaCacheData takes string missionKey, string key, integer value returns nothing
	call StoreInteger(MetaCache, missionKey, key, value)
	call SyncStoredInteger(MetaCache, missionKey, key)
endfunction
function StoreMapIdCacheData takes string missionKey, string key, integer value returns nothing
	call StoreInteger(MapIdCache, missionKey, key, value)
	call SyncStoredInteger(MapIdCache, missionKey, key)
endfunction

function UXV takes nothing returns boolean
	local integer n = 0
	local integer i = 1
	local player p
	local boolean b = false
	loop
		set p = Player(i)
		if GetPlayerController(p) == MAP_CONTROL_USER and GetPlayerSlotState(p) == PLAYER_SLOT_STATE_PLAYING then
			set n = n + 1
		endif
		set i = i + 1
		if i == 6 then
			if (n == 0) then
				set b = true
			endif
			set i = 7
			set n = 0
		elseif i == 12 then
			if (n == 0) then
				set b = true
			endif
		endif
	exitwhen i > 11 or b
	endloop
	return b
endfunction
function GameEndStoreChacheData takes nothing returns nothing
	local integer i = 0
	local integer n = 1
	if IsStoreGameEndChacheData then
		return
	endif
	set IsStoreGameEndChacheData = true
	loop
		call StorePlayerCacheData("a", GetPlayerChacheKey(i), PlayerKillHerosCount[n])
		call StorePlayerCacheData("b", GetPlayerChacheKey(i), PlayerHeroDeathCount[n])
		call StorePlayerCacheData("c", GetPlayerChacheKey(i), PlayerAssistCount[n])
		call StorePlayerCacheData("d", GetPlayerChacheKey(i), PlayerCreepLastHitCount[n])
		call StorePlayerCacheData("e", GetPlayerChacheKey(i), PlayerCreepDenyCount[n])
		call StorePlayerCacheData("f", GetPlayerChacheKey(i), LoadInteger(HY,(400 + n), 79))
		set n = n + 1
		set i = i + 1
		if n == 6 then
			set n = 7
		endif
	exitwhen i == 10
	endloop
endfunction
function URV takes nothing returns nothing
	set FA[GetPlayerId(GetTriggerPlayer())] = true
	if UXV() then
		call GameEndStoreChacheData()
	endif
endfunction
function UIV takes nothing returns nothing
	local integer i = 1
	local trigger t = CreateTrigger()
	local player p
	loop
		set p = Player(i)
		if GetPlayerController(p) == MAP_CONTROL_USER and GetPlayerSlotState(p) == PLAYER_SLOT_STATE_PLAYING then
			call TriggerRegisterPlayerEventLeave(t, p)
		endif
		set i = i + 1
		if i == 6 then
			set i = 7
		endif
	exitwhen i == 12
	endloop
	call TriggerAddAction(t, function URV)
	set t = null
endfunction
