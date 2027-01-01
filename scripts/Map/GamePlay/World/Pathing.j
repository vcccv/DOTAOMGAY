function GetTerrainCliffFixLocation takes real x, real y returns location
	local real targetX
	local real targetY
	local integer i = 0
	loop
	exitwhen i > 40
		set targetX = x + i * 20
		set targetY = y + i * 20
		if IsPointInRegion(TerrainCliffRegion, targetX, targetY) == false then
			return Location(targetX, targetY)
		endif
		set targetX = x + i * 20
		set targetY = y -i * 20
		if IsPointInRegion(TerrainCliffRegion, targetX, targetY) == false then
			return Location(targetX, targetY)
		endif
		set targetX = x -i * 20
		set targetY = y + i * 20
		if IsPointInRegion(TerrainCliffRegion, targetX, targetY) == false then
			return Location(targetX, targetY)
		endif
		set targetX = x -i * 20
		set targetY = y -i * 20
		if IsPointInRegion(TerrainCliffRegion, targetX, targetY) == false then
			return Location(targetX, targetY)
		endif
		set i = i + 1
	endloop
	return Location(x, y)
endfunction

function YZX takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local real x =(LoadReal(HY, h, 6))
	local real y =(LoadReal(HY, h, 7))
	call SetTerrainPathable(x, y, PATHING_TYPE_WALKABILITY, false)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set t = null
	return false
endfunction
function Y_X takes unit whichUnit returns nothing
	local trigger t = CreateTrigger()
	local integer h = GetHandleId(t)
	local real x = GetUnitX(whichUnit)
	local real y = GetUnitY(whichUnit)
	call SetTerrainPathable(x, y, PATHING_TYPE_WALKABILITY, true)
	call TriggerRegisterTimerEvent(t, 0, false)
	call TriggerAddCondition(t, Condition(function YZX))
	call SaveReal(HY, h, 6,((x)* 1.))
	call SaveReal(HY, h, 7,((y)* 1.))
	set whichUnit = null
	set t = null
endfunction
