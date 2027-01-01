function IronwoodBranchExpire takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local destructable d = LoadDestructableHandle(HY, h, 0)
	call FlushChildHashtable(HY, GetHandleId(d))
	call RemoveDestructable(d)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
	set d = null
endfunction

function Item_SpellEffect_IronwoodBranch takes nothing returns nothing
	local real x = GetSpellTargetX()
	local real y = GetSpellTargetY()
	local destructable d = CreateDestructable('B005', x, y, 360.00, 1, 0)
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	local unit spellUnit = GetTriggerUnit()
	//local integer iOrder = GetUnitCurrentOrder( spellUnit )
	//local integer i = iOrder - 852008 
	call SaveDestructableHandle(HY, h, 0, d)
	call TimerStart(t, 20.00, false, function IronwoodBranchExpire)

	//call RemoveItem( UnitItemInSlot(spellUnit, i) )
	// debug call SingleDebug("Remove")
	set spellUnit = null
	set d = null
	set t = null
endfunction
