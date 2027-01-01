function ZIX takes integer id returns integer
	if id =='I006' then
		return 'I0QB'
	elseif id =='I007' then
		return 'I0QC'
	elseif id =='I00K' then
		return 'I0QD'
	elseif id =='I008' then
		return 'I0QE'
	elseif id =='I00J' then
		return 'I0QF'
	elseif id =='I0QA' then
		return 'I0QG'
	endif
	return 0
endfunction
function ZAX takes integer id returns integer
	if id =='I0QB' then
		return 'I006'
	elseif id =='I0QC' then
		return 'I007'
	elseif id =='I0QD' then
		return 'I00K'
	elseif id =='I0QE' then
		return 'I008'
	elseif id =='I0QF' then
		return 'I00J'
	elseif id =='I0QG' then
		return 'I0QA'
	endif
	return 0
endfunction
function ZNX takes integer i returns boolean	//各种神符
	return i =='I0QB' or i =='I0QC' or i =='I0QD' or i =='I0QE' or i =='I0QF' or i =='I0QG'
endfunction
function ZBX takes integer i returns boolean
	return i =='I006' or i =='I008' or i =='I00J' or i =='I00K' or i =='I007' or i =='I0QA'
endfunction
function ZCX takes nothing returns nothing
	if GetWidgetLife(GetEnumItem())> 0 and ZNX(GetItemTypeId(GetEnumItem())) then
		set TempItem = GetEnumItem()
	endif
endfunction
function ZDX takes nothing returns integer
	local integer i = GetRandomInt(1, 5)
	loop
	exitwhen i != CXV
		set i = GetRandomInt(1, 5)
	endloop
	set CXV = i
	return i
endfunction
function ZFX takes nothing returns nothing
	set NV = false
endfunction
function RuneRefresh__CallBack takes nothing returns boolean
	local boolean ZHX = false
	local boolean ZJX = false
	local real x
	local real y
	local real dx
	local real dy
	local real x1
	local real y1
	local real x2
	local real y2
	local integer ZKX
	set x1 = GetLocationX(LeftTopRuneLocatio)
	set y1 = GetLocationY(LeftTopRuneLocatio)
	set x2 = GetLocationX(RightBottomRuneLocatio)
	set y2 = GetLocationY(RightBottomRuneLocatio)
	set TempItem = null
	call EnumItemsInRect(gg_rct_LeftTopRune, null, function ZCX)
	set ZHX = true
	if TempItem != null then
		call RemoveItem(TempItem)
	endif
	set TempItem = null
	call EnumItemsInRect(gg_rct_RightBottomRune, null, function ZCX)
	set ZJX = true
	if TempItem != null then
		call RemoveItem(TempItem)
	endif
	set ZKX = ZDX()
	if GetRandomInt(1, 2) == 1 then
		set x = x1
		set y = y1
		set dx = x2
		set dy = y2
	else
		set x = x2
		set y = y2
		set dx = x1
		set dy = y1
	endif
	if FV then
		set FV = false
		call CreateItem(ZIX('I0QA'), dx, dy)
		call CreateItem(ZIX('I0QA'), x, y)
		call TimerStart(CreateTimer(), 120, false, function ZFX)
	else
		if ZKX == 1 then
			call CreateItem(ZIX('I007'), x, y)
		elseif ZKX == 2 then
			call CreateItem(ZIX('I006'), x, y)
		elseif ZKX == 3 then
			call CreateItem(ZIX('I00K'), x, y)
		elseif ZKX == 4 then
			call CreateItem(ZIX('I008'), x, y)
		elseif ZKX == 5 then
			call CreateItem(ZIX('I00J'), x, y)
		endif
		call CreateItem(ZIX('I0QA'), dx, dy)
	endif
	return false
endfunction
