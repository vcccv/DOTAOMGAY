function TDE takes unit u, integer id, player p, boolean b, integer i returns nothing
	local item it = UnitAddItemById(u, id)
	call SetItemPlayer(it, p, b)
	call SetItemUserData(it, i)
	set it = null
endfunction

function ACX takes unit whichUnit, integer itemId returns item
	local integer index = 0
	local item AFX
	loop
	exitwhen index == 6
		set AFX = UnitItemInSlot(whichUnit, index)
		if AFX != null and GetItemTypeId(AFX) == itemId then
			set TempItem = AFX
			set AFX = null
			return TempItem
		endif
		set index = index + 1
	endloop
	set AFX = null
	return null
endfunction
