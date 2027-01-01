function T1X takes player T2X, integer T3X returns nothing
	local integer i = 1
	local integer LZX
	if IsPlayerSentinel(T2X) then
		set LZX = XKX(SentinelForce)
	else
		set LZX = XKX(ScourgeForce)
	endif
	if IsPlayerSentinel(T2X) then
		loop
		exitwhen i > 5
			if IsPlayerPlaying(SentinelPlayers[i]) then
				set PlayersReliableGold[GetPlayerId(SentinelPlayers[i])] = PlayersReliableGold[GetPlayerId(SentinelPlayers[i])] + T3X / LZX
				call B8X(SentinelPlayers[i], T3X / LZX, PlayerHeroes[GetPlayerId(SentinelPlayers[i])])
			endif
			set i = i + 1
		endloop
	else
		loop
		exitwhen i > 5
			if IsPlayerPlaying(ScourgePlayers[i]) then
				set PlayersReliableGold[GetPlayerId(ScourgePlayers[i])] = PlayersReliableGold[GetPlayerId(ScourgePlayers[i])] + T3X / LZX
				call B8X(ScourgePlayers[i], T3X / LZX, PlayerHeroes[GetPlayerId(ScourgePlayers[i])])
			endif
			set i = i + 1
		endloop
	endif
endfunction
function T4X takes unit SDX, integer T5X returns nothing
	local player T6X = GetOwningPlayer(SDX)
	call SetPlayerState(T6X, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(T6X, PLAYER_STATE_RESOURCE_GOLD)-T5X)
	set T6X = null
endfunction

function T9X takes unit SFX, player T6X, player T2X returns boolean
	return SFX == null or(IsPlayerSentinel(T6X) and IsPlayerSentinel(T2X)) or(IsPlayerScourge(T6X) and IsPlayerScourge(T2X))
endfunction
function UVX takes integer id returns integer
	local integer i = 1
	local integer xp = 0
	if id == 0 then
		loop
			if PlayerHeroes[GetPlayerId(SentinelPlayers[i])]!= null then
				set xp = xp + GetHeroXP(PlayerHeroes[GetPlayerId(SentinelPlayers[i])])
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
	else
		loop
			if PlayerHeroes[GetPlayerId(ScourgePlayers[i])]!= null then
				set xp = xp + GetHeroXP(PlayerHeroes[GetPlayerId(ScourgePlayers[i])])
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
	endif
	return xp
endfunction
function UEX takes integer id returns integer
	local integer i = 1
	local integer value = 0
	if id == 0 then
		loop
			set value = value + RI[GetPlayerId(SentinelPlayers[i])]
			set i = i + 1
		exitwhen i > 5
		endloop
	else
		loop
			set value = value + RI[GetPlayerId(ScourgePlayers[i])]
			set i = i + 1
		exitwhen i > 5
		endloop
	endif
	return value
endfunction
function UXX takes player p returns integer
	local integer i = 1
	local integer UOX = 1
	local integer pid = GetPlayerId(p)
	local integer nw = RI[pid]
	if IsPlayerSentinel(p) then
		loop
			if GetPlayerId(SentinelPlayers[i]) != pid then
				if RI[GetPlayerId(SentinelPlayers[i])]> nw then
					set UOX = UOX + 1
				endif
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
	else
		loop
			if GetPlayerId(ScourgePlayers[i]) != pid then
				if RI[GetPlayerId(ScourgePlayers[i])]> nw then
					set UOX = UOX + 1
				endif
			endif
			set i = i + 1
		exitwhen i > 5
		endloop
	endif
	return UOX
endfunction
function URX takes nothing returns nothing
	local integer i = 1
	local integer WXV = LoadInteger(OtherHashTable2,'Assi', 0)
	local real array r
	local player array p
	local integer k = 0
	if WXV == 2 then
		set r[0] = .75
		set r[1] = 1.25
	elseif WXV == 3 then
		set r[0] = .75
		set r[1] = 1.
		set r[2] = 1.25
	elseif WXV == 4 then
		set r[0] = .75
		set r[1] = .75
		set r[2] = 1.25
		set r[3] = 1.25
	elseif WXV >= 5 then
		set r[0] = .75
		set r[1] = .75
		set r[2] = 1.
		set r[3] = 1.25
		set r[4] = 1.25
	endif
	loop
		if HaveSavedHandle(OtherHashTable2,'Assi', i) then
			set p[k] = LoadPlayerHandle(OtherHashTable2,'Assi', i)
			set k = k + 1
		endif
		set i = i + 1
	exitwhen i > 5 or k > WXV -1
	endloop
	set i = 0
	loop
		call SaveReal(OtherHashTable2,'Assi', GetPlayerId(p[i]), r[i])
		set i = i + 1
	exitwhen i > k
	endloop
endfunction
function UIX takes nothing returns nothing
	local group g = LoadGroupHandle(OtherHashTable2,'assi', 0)
	local group gg = AllocationGroup(16)
	local integer UOX
	local unit u2
	local integer i = 0
	call FlushChildHashtable(OtherHashTable2,'Assi')
	call GroupAddGroup(g, gg)
	loop
		set u2 = FirstOfGroup(gg)
	exitwhen u2 == null
		set i = i + 1
		set UOX = UXX(GetOwningPlayer(u2))
		if HaveSavedHandle(OtherHashTable2,'Assi', UOX) then
			loop
				set UOX = UOX + 1
			exitwhen HaveSavedHandle(OtherHashTable2,'Assi', UOX) == false
			endloop
		endif
		call SavePlayerHandle(OtherHashTable2,'Assi', UOX, GetOwningPlayer(u2))
		call SaveInteger(OtherHashTable2,'Assi', i, GetPlayerId(GetOwningPlayer(u2)))
		call SaveInteger(OtherHashTable2,'Assi', 0, LoadInteger(OtherHashTable2,'Assi', 0) + 1)
		call GroupRemoveUnit(gg, u2)
	endloop
	if i == 1 then
		call SaveReal(OtherHashTable2,'Assi', LoadInteger(OtherHashTable2,'Assi', 1), 1)
	else
		call URX()
	endif
	call DeallocateGroup(gg)
	call RemoveSavedHandle(OtherHashTable2,'assi', 0)
endfunction
function UAX takes unit u1, unit u2 returns real
	local real x1 = GetUnitX(u1)
	local real y1 = GetUnitY(u1)
	local real x2 = GetUnitX(u2)
	local real y2 = GetUnitY(u2)
	if u1 == null or u2 == null then
		return I2R( 1410065407)
	else
		return(x1 -x2)*(x1 -x2) +(y1 -y2)*(y1 -y2)
	endif
	return 1.
endfunction
function UNX takes nothing returns nothing
	if not IsUnitDummy(GetEnumUnit()) and UnitAlive(GetEnumUnit()) and IsUnitEnemy(GetEnumUnit(), GetOwningPlayer(SB)) and UAX(GetTriggerUnit(), GetEnumUnit())<= EXP_SHARE_RANGE * EXP_SHARE_RANGE then
		call GroupAddUnit(IV, GetEnumUnit())
	endif
endfunction
function UBX takes nothing returns nothing
	if not IsUnitDummy(GetEnumUnit()) and UnitAlive(GetEnumUnit()) and IsUnitAlly(GetEnumUnit(), GetOwningPlayer(SB)) and UAX(GetTriggerUnit(), GetEnumUnit())<= EXP_SHARE_RANGE * EXP_SHARE_RANGE then
		call GroupAddUnit(IV, GetEnumUnit())
	endif
endfunction
function UCX takes nothing returns nothing
	if not IsUnitDummy(GetEnumUnit()) and UnitAlive(GetEnumUnit()) and UAX(GetTriggerUnit(), GetEnumUnit())<= EXP_SHARE_RANGE * EXP_SHARE_RANGE then
		call GroupAddUnit(IV, GetEnumUnit())
	endif
endfunction
function UDX takes nothing returns nothing
	local unit u = GetTriggerUnit()
	call GroupClear(IV)
	// 中立
	if GetOwningPlayer(u) == NeutralCreepPlayer then
		if not IsUnitType(u, UNIT_TYPE_ANCIENT) then
			call ForGroup(OV, function UCX)
		else
			call ForGroup(OV, function UBX)
		endif
	else
		if IsUnitAlly(u, GetOwningPlayer(GetKillingUnit())) and YB == false then
			call ForGroup(OV, function UNX)
		else
			call ForGroup(OV, function UBX)
		endif
	endif
	set u = null
endfunction
function UFX takes nothing returns nothing
	call GroupClear(IV)
	call ForGroup(OV, function UBX)
endfunction
function UGX takes unit killingUnit returns boolean
	local integer level
	local integer UHX = 0
	local integer UJX = 0
	local group g
	local integer UKX
	local integer ULX
	local real UMX
	local real UPX
	local integer xp
	local unit u = GetTriggerUnit()
	local integer UQX
	local integer USX
	local integer UTX
	local real UUX
	local real a
	local real UWX
	local integer UYX
	local integer UZX
	local integer heroPos
	local integer U_X
	local real U0X
	local real U1X
	local integer U2X
	local integer U3X
	local integer pid
	local real U4X
	local real U5X
	if IsUnitType(u, UNIT_TYPE_HERO) and not MOX(GetUnitTypeId(u)) then
		set level = GetHeroLevel(u)
		set xp = GetHeroXP(u)
		set SB = killingUnit
		call UFX()
		if IsUnitType(killingUnit, UNIT_TYPE_HERO) and not LoadBoolean(HY, GetHandleId(killingUnit), TempestHash) then
			if IsHeroDummy(killingUnit) then
				if UnitAlive(PlayerHeroes[GetPlayerId(GetOwningPlayer(killingUnit))]) then
					call GroupAddUnit(IV, PlayerHeroes[GetPlayerId(GetOwningPlayer(killingUnit))])
				endif
			else
				if UnitAlive(killingUnit) or LoadInteger(HY, GetHandleId(killingUnit),'A06B') == 1 then
					call GroupAddUnit(IV, killingUnit)
				endif
			endif
		else
			// 存在英雄 并且凶手单位存活 而且主人单位还是自爆的
			if PlayerHeroes[GetPlayerId(GetOwningPlayer(killingUnit))]!= null and ( UnitAlive(PlayerHeroes[GetPlayerId(GetOwningPlayer(killingUnit))]) or LoadInteger(HY, GetHandleId(PlayerHeroes[GetPlayerId(GetOwningPlayer(killingUnit))]),'A06B') == 1 ) then
				call GroupAddUnit(IV, PlayerHeroes[GetPlayerId(GetOwningPlayer(killingUnit))])
			endif
		endif
		set UYX = CountUnitsInGroup(IV)
		if UYX == 0 then
			set u = null
			set g = null
			return false
		endif
		if IsPlayerScourge(GetOwningPlayer(u)) then
			set UKX = UVX(0)
			set ULX = UVX(1)
			set UTX = UEX(0)
			set USX = UEX(1)
		else
			set UKX = UVX(1)
			set ULX = UVX(0)
			set UTX = UEX(1)
			set USX = UEX(0)
		endif
		set U4X = IMaxBJ(USX -UTX, 0)* 1.
		set UMX = RMaxBJ((ULX -UKX)* 1. /(1. * IMaxBJ(ULX + UKX, 1)), 0)
		set UPX = UMX * xp
		if UYX == 1 then
			set UHX = 20 * level + R2I(UPX * .23 * .6)
		elseif UYX == 2 then
			set UHX = 15* level + R2I(UPX * .23 * .6)
		elseif UYX == 3 then
			set UHX = 10* level + R2I(UPX * .2 * .6)
		elseif UYX == 4 then
			set UHX = 7 * level + R2I(UPX * .15 * .6)
		elseif UYX >= 5 then
			set UHX = 5 * level + R2I(UPX * .12 * .6)
		endif
		set UZX = UXX(GetOwningPlayer(u))
		set UQX = RI[GetPlayerId(GetOwningPlayer(u))]
		set a =(1. * USX)/((UTX + 1)* 1.)-1.
		set UUX = RMinBJ(RMaxBJ(a, 0), 1)
		set UWX = UUX
		if UYX == 1 then
			set U_X = 150
			set U0X = 8.
			set U1X = .0375
			set U2X = 100 
			set U5X = 100.
		elseif UYX == 2 then
			set U_X = 100 
			set U0X = 7.
			set U1X = .0375
			set U2X = 75
			set U5X = 75.
		elseif UYX == 3 then
			set U_X = 40
			set U0X = 6.
			set U1X = .0375
			set U2X = 40
			set U5X = 50.
		elseif UYX == 4 then
			set U_X = 25
			set U0X = 4.
			set U1X = .03
			set U2X = 25
			set U5X = 35.
		elseif UYX >= 5 then
			set U_X = 20
			set U0X = 4.
			set U1X = .0225
			set U2X = 20
			set U5X = 25.
		endif
		set U3X = R2I((U_X + U0X * level + U1X * UQX * UWX + U5X * RMinBJ(U4X / 4000., 1))*(1.2 -0.1 *(UZX -1)))
		call SaveGroupHandle(OtherHashTable2,'assi', 0, IV)
		call UIX()
		set level = R2I(RNX(u)/ UYX)
		loop
			set u = FirstOfGroup(IV)
		exitwhen u == null
			set pid = GetPlayerId(GetOwningPlayer(u))
			set UJX = R2I(U3X * LoadReal(OtherHashTable2,'Assi', pid))
			call SaveInteger(OtherHashTable2,'Assi', pid, UJX)
			if u != killingUnit or UnitAlive(u) or LoadInteger(HY, GetHandleId(killingUnit),'A06B') == 1 then
				call AddHeroXPSimple(u, UHX, true)
			endif
			if u == killingUnit and not IsUnitInRange(killingUnit, GetTriggerUnit(), EXP_SHARE_RANGE) then //GetUnitDistanceEx(killingUnit, GetTriggerUnit())> QB then
				if UnitAlive(u) or LoadInteger(HY, GetHandleId(killingUnit),'A06B') == 1 then
					call AddHeroXPSimple(u, level * UYX, true)
				endif
			else
				if UnitAlive(u) or LoadInteger(HY, GetHandleId(killingUnit),'A06B') == 1 then
					call AddHeroXPSimple(u, level, true)
				endif
			endif
			set PlayerExpBonus[pid] = PlayerExpBonus[pid] + UHX
			set PlayerGoldBonus[pid] = PlayerGoldBonus[pid] + UJX
			set PlayersReliableGold[pid] = PlayersReliableGold[pid] + UJX
			call B8X(GetOwningPlayer(u), UJX, u)
			call GroupRemoveUnit(IV, u)
		endloop
	endif
	set u = null
	set g = null
	return false
endfunction
