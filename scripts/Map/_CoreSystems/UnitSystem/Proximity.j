function GetHeroMoveSpeed takes unit u returns real
	return GetUnitMoveSpeed(u)
endfunction

function GetUnitDistanceEx takes unit whichUnit, unit targetUnit returns real
	local real sx = GetUnitX(whichUnit)
	local real sy = GetUnitY(whichUnit)
	local real tx = GetUnitX(targetUnit)
	local real ty = GetUnitY(targetUnit)
	if whichUnit == null or targetUnit == null then
		return I2R( 1410065407)
	else
		return SquareRoot((sx -tx)*(sx -tx) +(sy -ty)*(sy -ty))
	endif
	return 1.
endfunction

function GetDistanceBetween takes real x1, real y1, real x2, real y2 returns real
	return SquareRoot((x1 -x2) * (x1 -x2) + (y1 -y2) * (y1 -y2))
endfunction

// 获取单位组中的最近单位(安全，不会破坏单位组)
function GetClosestUnitInGroup takes group whichGroup, real x, real y returns unit
	local group temporaryGroup = AllocationGroup(1)
	local real  minDistance = 99999
	local unit  first
	local unit  closestUnit = null
	local real  distance = .0
	call GroupAddGroup(whichGroup, temporaryGroup)
	loop
		set first = FirstOfGroup(temporaryGroup)
	exitwhen first == null
		set distance = GetDistanceBetween(GetUnitX(first), GetUnitY(first), x, y)
		if distance < minDistance then
			set closestUnit = first
			set minDistance = distance
		endif
		call GroupRemoveUnit(temporaryGroup, first)
	endloop
	set TempUnit = closestUnit
	call DeallocateGroup(temporaryGroup)
	set closestUnit = null
	set temporaryGroup = null
	return TempUnit
endfunction

function I0X takes unit whichUnit, location targetUnit returns real
	local real sx = GetUnitX(whichUnit)
	local real sy = GetUnitY(whichUnit)
	local real tx = GetLocationX(targetUnit)
	local real ty = GetLocationY(targetUnit)
	if whichUnit == null then
		return I2R( 1410065407)
	else
		return SquareRoot((sx -tx)*(sx -tx) +(sy -ty)*(sy -ty))
	endif
	return 1.
endfunction
