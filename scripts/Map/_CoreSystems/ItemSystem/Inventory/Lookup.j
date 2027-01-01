function GetUnitItemSlot takes unit whichUnit, item whichItem returns integer
	local integer i = 0
	loop
	exitwhen i > 5
		if UnitItemInSlot(whichUnit, i) == whichItem then
			return i
		endif
		set i = i + 1
	endloop
	return - 1
endfunction

// 获取真正使用的ItemIndex，将边路商店的ItemIndex修正为实际使用的ItemIndex。
function GetRealItemIndex takes integer itemIndex returns integer
	if ItemSideLaneShopId[itemIndex] == 0 then
		return itemIndex
	else
		return ItemSideLaneShopId[itemIndex]
	endif
endfunction

function GWX takes integer itemIndex returns integer
	if itemIndex == Item_MagicalBottle_Illusion then
		return 'I007'
	elseif itemIndex == Item_MagicalBottle_Haste then
		return 'I006'
	elseif itemIndex == Item_MagicalBottle_DoubleDamage then
		return 'I00K'
	elseif itemIndex == Item_MagicalBottle_Regeneration then
		return 'I008'
	elseif itemIndex == Item_MagicalBottle_Invisibility then
		return 'I00J'
	elseif itemIndex == Item_MagicalBottle_Bounty then
		return 'I0QA'
	endif
	return - 1
endfunction
function GYX takes unit u, integer id returns boolean
	local integer i
	local item it
	set i = 0
	loop
	exitwhen i > 5
		set it = UnitItemInSlot(u, i)
		if it != null and GetItemTypeId(it) == id then
			set it = null
			return true
		endif
		set i = i + 1
	endloop
	set it = null
	return false
endfunction
function GZX takes unit u, integer id, item it returns item
	local integer i
	local item 	  whichItem
	set i = 0
	loop
	exitwhen i > 5
		set whichItem = UnitItemInSlot(u, i)
		if whichItem != null and whichItem != it and GetItemTypeId(whichItem) == id then
			set whichItem = null
			return UnitItemInSlot(u, i)
		endif
		set i = i + 1
	endloop
	set whichItem = null
	return null
endfunction
