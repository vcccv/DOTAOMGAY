function V3X takes integer i returns destructable
	if i > 16000 then
		return LY[i  -16000]
	elseif i > 8000 then
		return KY[i -8000]
	else
		return JY[i]
	endif
	return JY[i]
endfunction
function V4X takes integer i returns nothing
	if i > 16000 then
		set LY[i  -16000] = null
	elseif i > 8000 then
		set KY[i -8000] = null
	else
		set JY[i] = null
	endif
endfunction
function V5X takes destructable d returns integer
	set MY = MY + 1
	if MY > 24000 then
		set LY[MY  -16000] = d
	elseif MY > 8000 then
		set KY[MY -8000] = d
	else
		set JY[MY] = d
	endif
	return MY
endfunction

function IsTreeDestructable takes destructable d returns boolean
	return GetDestructableTypeId(d)=='CTtr' or GetDestructableTypeId(d)=='NTtc' or GetDestructableTypeId(d)=='NTtw' or GetDestructableTypeId(d)=='ATtr' or GetDestructableTypeId(d)=='B002' or GetDestructableTypeId(d)=='B003' or GetDestructableTypeId(d)=='B005' or GetDestructableTypeId(d)=='ITtw' or GetDestructableTypeId(d)=='CTtr'
endfunction

function A2X takes nothing returns nothing
	if IsTreeDestructable(GetEnumDestructable()) and IsDestructableAliveBJ(GetEnumDestructable()) then
		set P2 = P2 + 1
		call KillDestructable(GetEnumDestructable())
	endif
endfunction
function KillTreeByCircle takes real x, real y, real d returns integer
	local rect r = Rect(x -d, y -d, x + d, y + d)
	set P2 = 0
	call EnumDestructablesInRect(r, null, function A2X)
	call RemoveRect(r)
	set r = null
	return P2
endfunction

function BXX takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local integer BOX = LoadInteger(HY, h, 55)
	local destructable d = V3X(BOX)
	if d != null then
		call RemoveDestructable(d)
	endif
	call V4X(BOX)
	call FlushChildHashtable(HY, h)
	call PauseTimer(t)
	call DestroyTimer(t)
	set d = null
	set t = null
endfunction
function RemoveDestructableTimed takes destructable d, real timeout returns nothing
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, timeout, false, function BXX)
	call SaveInteger(HY, h, 55, V5X(d))
	set t = null
endfunction
