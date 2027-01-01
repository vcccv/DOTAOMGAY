function CreepAttackToBase takes nothing returns boolean
	if GetOwningPlayer(GetTriggerUnit()) == SentinelPlayers[0] then
		call IssuePointOrderByIdLoc(GetTriggerUnit(), 851983, AttackToScourgeLocation)
	elseif GetOwningPlayer(GetTriggerUnit()) == ScourgePlayers[0] then
		call IssuePointOrderByIdLoc(GetTriggerUnit(), 851983, AttackToSentinelLocation)
	endif
	return false
endfunction
function GEO takes nothing returns nothing
	set SpawnRangedCreepNumber = SpawnRangedCreepNumber + 1
endfunction
function GXO takes nothing returns nothing
	set SpawnMeleeCreepNumber = SpawnMeleeCreepNumber + 1
endfunction
function SentinelAttackToMid takes nothing returns boolean
	if GetOwningPlayer(GetTriggerUnit()) == SentinelPlayers[0] then
		call IssuePointOrderByIdLoc(GetTriggerUnit(), 851983, AttackToMidLocation)
	endif
	return false
endfunction
function ScourgeAttackToMid takes nothing returns boolean
	if GetOwningPlayer(GetTriggerUnit()) == ScourgePlayers[0] then
		call IssuePointOrderByIdLoc(GetTriggerUnit(), 851983, AttackToMidLocation)
	endif
	return false
endfunction
function SentinelAttackToTop takes nothing returns boolean
	if GetOwningPlayer(GetTriggerUnit()) == SentinelPlayers[0] then
		call IssuePointOrderByIdLoc(GetTriggerUnit(), 851983, AttackToTopLocation)
	endif
	return false
endfunction
function ScourgeAttackToTop takes nothing returns boolean
	if GetOwningPlayer(GetTriggerUnit()) == ScourgePlayers[0] then
		call IssuePointOrderByIdLoc(GetTriggerUnit(), 851983, AttackToTopLocation)
	endif
	return false
endfunction
function SentinelAttackToBot takes nothing returns boolean
	if GetOwningPlayer(GetTriggerUnit()) == SentinelPlayers[0] then
		call IssuePointOrderByIdLoc(GetTriggerUnit(), 851983, AttackToBotLocation)
	endif
	return false
endfunction
function ScourgeAttackToBot takes nothing returns boolean
	if GetOwningPlayer(GetTriggerUnit()) == ScourgePlayers[0] then
		call IssuePointOrderByIdLoc(GetTriggerUnit(), 851983, AttackToBotLocation)
	endif
	return false
endfunction

function GKO takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	call SetUnitMoveSpeed(u, LoadReal(HY, h, 25))
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
	set u = null
endfunction
function SetGroupUnitsNotupgradedSpeed takes unit u, integer addSpeedType returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	local real m
	local real d = 10.
	if addSpeedType == 1 then
		set m = 1.25
	else
		set m = .75
	endif
	call SaveReal(HY, h, 25, GetUnitMoveSpeed(u))
	call SetUnitMoveSpeed(u, GetUnitMoveSpeed(u)* m)
	call TimerStart(t, d, false, function GKO)
	call SaveUnitHandle(HY, h, 0, u)
	set t = null
endfunction
function SetGroupUnitsNextWaypoint takes group g, integer nextWaypointIndex, integer addSpeedType returns nothing
	local unit firstUnit
	loop
		set firstUnit = FirstOfGroup(g)
	exitwhen( firstUnit == null)
		call GroupRemoveUnit(g, firstUnit)
		if IsNotUpgraded and addSpeedType != SPAWN_SPEED_TYPE_NONE then
			call SetGroupUnitsNotupgradedSpeed(firstUnit, addSpeedType)
		endif
		call SetUnitAbilityLevel(firstUnit, 'A06G', nextWaypointIndex)
		call IssuePointOrderByIdLoc(firstUnit, 851983, CreepNextWaypoint[nextWaypointIndex])
	endloop
	set firstUnit = null
endfunction
globals
	constant integer SPAWN_SPEED_TYPE_NONE   = 0
	constant integer SPAWN_SPEED_TYPE_ADD    = 1
	constant integer SPAWN_SPEED_TYPE_REDUCE = 2
endglobals

function SpawnTopCreep takes boolean spawnDemolisher returns nothing
	// 天灾
	if (IsSentinelTopMeleeRaxAlive) then
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'ugho', ScourgePlayers[0], ScourgeTopMeleeSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'u001', ScourgePlayers[0], ScourgeTopMeleeSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 2, SPAWN_SPEED_TYPE_ADD)
	if (IsSentinelTopRangedRaxAlive) then
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'unec', ScourgePlayers[0], ScourgeTopRangedSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'u002', ScourgePlayers[0], ScourgeTopRangedSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 2, SPAWN_SPEED_TYPE_ADD)

	// 近卫
	if (IsScourgeTopMeleeRaxAlive) then
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'esen', SentinelPlayers[0], SentinelTopMeleeSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'e00V', SentinelPlayers[0], SentinelTopMeleeSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 2, SPAWN_SPEED_TYPE_REDUCE)
	if (IsScourgeTopRangedRaxAlive) then
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'edry', SentinelPlayers[0], SentinelTopRangedSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'e00W', SentinelPlayers[0], SentinelTopRangedSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 2, SPAWN_SPEED_TYPE_REDUCE)

	// 车
	if spawnDemolisher then
		if (IsSentinelTopRangedRaxAlive) then
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'umtw', ScourgePlayers[0], ScourgeTopRangedSpawnLocatio, bj_UNIT_FACING)
		else
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'u00R', ScourgePlayers[0], ScourgeTopRangedSpawnLocatio, bj_UNIT_FACING)
		endif
		call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 2, SPAWN_SPEED_TYPE_ADD)
		if (IsScourgeTopRangedRaxAlive) then
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'ebal', SentinelPlayers[0], SentinelTopRangedSpawnLocatio, bj_UNIT_FACING)
		else
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'e026', SentinelPlayers[0], SentinelTopRangedSpawnLocatio, bj_UNIT_FACING)
		endif
		call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 2, SPAWN_SPEED_TYPE_REDUCE)
	endif
endfunction

function SpawnMidCreep takes boolean spawnDemolisher returns nothing
	// 天灾
	if (IsSentinelMidMeleeRaxAlive) then
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'ugho', ScourgePlayers[0], ScourgeMidMeleeSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'u001', ScourgePlayers[0], ScourgeMidMeleeSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 3, SPAWN_SPEED_TYPE_NONE)
	if (IsSentinelMidRangedRaxAlive) then
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'unec', ScourgePlayers[0], ScourgeMidRangedSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'u002', ScourgePlayers[0], ScourgeMidRangedSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 3, SPAWN_SPEED_TYPE_NONE)

	// 近卫
	if (IsScourgeMidMeleeRaxAlive) then
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'esen', SentinelPlayers[0], SentinelMidMeleeSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'e00V', SentinelPlayers[0], SentinelMidMeleeSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 3, SPAWN_SPEED_TYPE_NONE)
	if (IsScourgeMidRangedRaxAlive) then
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'edry', SentinelPlayers[0], SentinelMidRangedSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'e00W', SentinelPlayers[0], SentinelMidRangedSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 3, SPAWN_SPEED_TYPE_NONE)

	// 车
	if spawnDemolisher then
		if (IsSentinelMidRangedRaxAlive) then
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'umtw', ScourgePlayers[0], ScourgeMidRangedSpawnLocatio, bj_UNIT_FACING)
		else
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'u00R', ScourgePlayers[0], ScourgeMidRangedSpawnLocatio, bj_UNIT_FACING)
		endif
		call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 3, SPAWN_SPEED_TYPE_NONE)
		if (IsScourgeMidRangedRaxAlive) then
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'ebal', SentinelPlayers[0], SentinelMidRangedSpawnLocatio, bj_UNIT_FACING)
		else
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'e026', SentinelPlayers[0], SentinelMidRangedSpawnLocatio, bj_UNIT_FACING)
		endif
		call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 3, SPAWN_SPEED_TYPE_NONE)
	endif
endfunction
function SpawnBotCreep takes boolean spawnDemolisher returns nothing
	// 天灾
	if (IsSentinelBotMeleeRaxAlive) then
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'ugho', ScourgePlayers[0], ScourgeBotMeleeSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'u001', ScourgePlayers[0], ScourgeBotMeleeSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 4, SPAWN_SPEED_TYPE_REDUCE)
	if (IsSentinelBotRangedRaxAlive) then
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'unec', ScourgePlayers[0], ScourgeBotRangedSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'u002', ScourgePlayers[0], ScourgeBotRangedSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 4, SPAWN_SPEED_TYPE_REDUCE)

	// 近卫
	if (IsScourgeBotMeleeRaxAlive) then
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'esen', SentinelPlayers[0], SentinelBotMeleeSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnMeleeCreepNumber,'e00V', SentinelPlayers[0], SentinelBotMeleeSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 4, SPAWN_SPEED_TYPE_ADD)
	if (IsScourgeBotRangedRaxAlive) then
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'edry', SentinelPlayers[0], SentinelBotRangedSpawnLocatio, bj_UNIT_FACING)
	else
		call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'e00W', SentinelPlayers[0], SentinelBotRangedSpawnLocatio, bj_UNIT_FACING)
	endif
	call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 4, SPAWN_SPEED_TYPE_ADD)

	// 车
	if spawnDemolisher then
		if (IsSentinelBotRangedRaxAlive) then
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'umtw', ScourgePlayers[0], ScourgeBotRangedSpawnLocatio, bj_UNIT_FACING)
		else
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'u00R', ScourgePlayers[0], ScourgeBotRangedSpawnLocatio, bj_UNIT_FACING)
		endif
		call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 4, SPAWN_SPEED_TYPE_REDUCE)
		if (IsScourgeBotRangedRaxAlive) then
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'ebal', SentinelPlayers[0], SentinelBotRangedSpawnLocatio, bj_UNIT_FACING)
		else
			call CreateNUnitsAtLoc(SpawnRangedCreepNumber,'e026', SentinelPlayers[0], SentinelBotRangedSpawnLocatio, bj_UNIT_FACING)
		endif
		call SetGroupUnitsNextWaypoint(bj_lastCreatedGroup, 4, SPAWN_SPEED_TYPE_ADD)
	endif
endfunction
function SpawnAttackCreepAction takes nothing returns nothing
	local boolean spawnDemolisher = ModuloInteger(GetTriggerExecCount(SpawnAttackCreepTrigger), 7) == 0
	if IsDisableSpawn then
		return
	endif
	call GDO(false)
	if spawnDemolisher then
		call GCO()
	endif
	if GetTriggerExecCount(SpawnAttackCreepTrigger) == 1 and Mode__OnlyMid == false then
		call UnitResetCooldownEx(CirclesUnit[1])
		call UnitResetCooldownEx(CirclesUnit[2])
		call UnitResetCooldownEx(CirclesUnit[3])
		call UnitResetCooldownEx(CirclesUnit[4])
		call UnitResetCooldownEx(CirclesUnit[5])
		call UnitResetCooldownEx(CirclesUnit[7])
		call UnitResetCooldownEx(CirclesUnit[8])
		call UnitResetCooldownEx(CirclesUnit[9])
		call UnitResetCooldownEx(CirclesUnit[10])
		call UnitResetCooldownEx(CirclesUnit[11])
		call UnitRemoveAbility(SentinleTopTowerLevel1,'Avul')
		call UnitRemoveAbility(SentinleMidTowerLevel1,'Avul')
		call UnitRemoveAbility(SentinleBotTowerLevel1,'Avul')
		call UnitRemoveAbility(ScourgeTopTowerLevel1,'Avul')
		call UnitRemoveAbility(ScourgeMidTowerLevel1,'Avul')
		call UnitRemoveAbility(ScourgeBotTowerLevel1,'Avul')
	elseif GetTriggerExecCount(SpawnAttackCreepTrigger) == 1 and Mode__OnlyMid then
		call UnitRemoveAbility(SentinleMidTowerLevel1,'Avul')
		call UnitRemoveAbility(ScourgeMidTowerLevel1,'Avul')
	endif
	if GetTriggerExecCount(SpawnAttackCreepTrigger) == 1 then
		call EnableTrigger(AddGoldForIntervalTrig)
	endif
	// 上路出兵
	if Mode__OnlyMid == false and Mode__NotTop == false then
		call SpawnTopCreep(spawnDemolisher)
	endif
	// 中路出兵
	if Mode__NoMid == false then
		call SpawnMidCreep(spawnDemolisher)
	endif
	// 下路出兵
	if Mode__OnlyMid == false and Mode__NotBot == false then
		call SpawnBotCreep(spawnDemolisher)
	endif
endfunction
