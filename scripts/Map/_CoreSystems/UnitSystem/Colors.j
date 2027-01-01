// 储存单位的RGB
function JDX takes integer unitTypeId, integer r, integer g, integer b returns nothing
	set J4 = J4 + 1
	set N4[J4] = r
	set B4[J4] = g
	set C4[J4] = b
	set H4[J4] = unitTypeId
endfunction
function SaveColorToUnitType takes integer whichTypeId, integer r, integer g, integer b returns nothing
	if r >-1 and r < 256 then
		call SaveInteger(UnitRGBHashTable, whichTypeId, 0, r)
	endif
	if g >-1 and g < 256 then
		call SaveInteger(UnitRGBHashTable, whichTypeId, 1, g)
	endif
	if b >-1 and b < 256 then
		call SaveInteger(UnitRGBHashTable, whichTypeId, 2, b)
	endif
endfunction
function JKX takes unit u returns nothing
	local integer id = GetUnitTypeId(u)
	local integer i = 1
	local integer a = 255
	local boolean b = false
	if id =='Ewar' then
		set a = R2I(2.55 *( 100 -18 + 20 * GetUnitAbilityLevel(u,'P239')))
	endif
	loop
	exitwhen i > J4 or b
		if H4[i]== id then
			set b = true
			call SetUnitVertexColor(u, N4[i], B4[i], C4[i], a)
		endif
		set i = i + 1
	endloop
	if b == false then
		call SetUnitVertexColor(u, 255, 255, 255, 255)
	endif
endfunction
