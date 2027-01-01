function UZV takes unit u, integer id returns boolean
	local item it
	local boolean U_V = false
	local boolean U0V = true
	set it = CreateItem(id, GetUnitX(u), GetUnitY(u))
	if GetUnitAbilityLevel(u,'AInv') == 0 then
		set U_V = true
		call UnitAddPermanentAbility(u,'AInv')
	endif
	if UnitAddItem(u, it) == false then
		set U0V = false
	elseif GetWidgetLife(it)> 0 then
		set U0V = false
	endif
	call RemoveItem(it)
	if U_V then
		call UnitRemoveAbility(u,'AInv')
	endif
	set it = null
	return U0V
endfunction
function U1V takes unit d, integer orderId, unit u returns boolean
	local boolean b = UnitRemoveAbility(u,'B0BI')
	local boolean U2V = IssueTargetOrderById(d, orderId, u)
	if b and U2V then
		call UZV(u,'I0HM')
	endif
	return U2V
endfunction
