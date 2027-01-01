function OLX takes player p returns boolean
	return LoadBoolean(V, 0, VPV[GetPlayerId(p)])
endfunction

function HJX takes player p returns unit
	local unit u
	local group g = AllocationGroup(6)
	local unit HKX = null
	local boolean HLX = false
	call GroupAddGroup(KX, g)
	loop
		set u = FirstOfGroup(g)
	exitwhen u == null
		if IsUnitGroundCourier(u) and UnitAlive(u) then
			if GetOwningPlayer(u) == p then
				set HKX = u
			exitwhen true
			elseif GetPlayerAlliance(GetOwningPlayer(u), p, ALLIANCE_SHARED_CONTROL) then
				if HKX == null or HLX then
					set HKX = u
				endif
			elseif IsUnitAlly(u, p) then
				if HKX == null then
					set HKX = u
					set HLX = true
				endif
			endif
		endif
		call GroupRemoveUnit(g, u)
	endloop
	set u = null
	call DeallocateGroup(g)
	set TempUnit = HKX
	set HKX = null
	return TempUnit
endfunction
