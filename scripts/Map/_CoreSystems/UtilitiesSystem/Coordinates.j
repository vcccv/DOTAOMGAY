//========================================坐标修正
function CoordinateX50 takes real x returns real
	local real dx = GetRectMinX(bj_mapInitialPlayableArea) + 50
	if (x < dx) then
		return dx
	endif
	set dx = GetRectMaxX(bj_mapInitialPlayableArea)-50
	if (x > dx) then
		return dx
	endif
	return x
endfunction
function CoordinateX75 takes real x returns real
	local real dx = GetRectMinX(bj_mapInitialPlayableArea) + 75
	if (x < dx) then
		return dx
	endif
	set dx = GetRectMaxX(bj_mapInitialPlayableArea)-75
	if (x > dx) then
		return dx
	endif
	return x
endfunction
function CoordinateY50 takes real y returns real
	local real dy = GetRectMinY(bj_mapInitialPlayableArea) + 50
	if (y < dy) then
		return dy
	endif
	set dy = GetRectMaxY(bj_mapInitialPlayableArea)-50
	if (y > dy) then
		return dy
	endif
	return y
endfunction
function CoordinateY75 takes real y returns real
	local real dy = GetRectMinY(bj_mapInitialPlayableArea) + 75
	if (y < dy) then
		return dy
	endif
	set dy = GetRectMaxY(bj_mapInitialPlayableArea)-75
	if (y > dy) then
		return dy
	endif
	return y
endfunction

function AngleBetweenUnit takes unit a, unit b returns real
	return bj_RADTODEG * Atan2(GetUnitY(b)-GetUnitY(a), GetUnitX(b)-GetUnitX(a))
endfunction
function AngleBetweenXY takes real x1, real y1, real x2, real y2 returns real
	return bj_RADTODEG * Atan2(y2 -y1, x2 -x1)
endfunction
// 弧度
function RadianBetweenXY takes real x1, real y1, real x2, real y2 returns real
	return Atan2(y2 -y1, x2 -x1)
endfunction

function A4X takes real x, real y returns boolean
	return(not(IsTerrainPathable(x, y, PATHING_TYPE_WALKABILITY)))
endfunction
