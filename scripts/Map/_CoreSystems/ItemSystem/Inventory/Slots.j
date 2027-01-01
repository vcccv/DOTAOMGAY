// 直接添加物品到单位
function AddItemToUnitSlot takes unit trigUnit, item whichItem, integer itemSlot returns nothing
	local real x = GetHeroRevivalPointX(trigUnit)
	local real y = GetHeroRevivalPointY(trigUnit)
	local integer i = 0
	local boolean array b
	local item dummyItem
	
	call DisableUnitManipulatItemTrig()
	loop
	exitwhen i >(UnitInventorySize(trigUnit)-1)
		if UnitItemInSlot(trigUnit, i) == null and i != itemSlot then
			set dummyItem = CreateItem('I02M', x, y)
			call UnitAddItem(trigUnit, dummyItem)
			set b[i] = true
		else
			set b[i] = false
		endif
		if i == itemSlot then
			call UnitAddItem(trigUnit, whichItem)
		endif
		set i = i + 1
	endloop
	set i = 0
	loop
	exitwhen i > 5
		if b[i] then
			call RemoveItem(UnitItemInSlot(trigUnit, i))
		endif
		set i = i + 1
	endloop
	call EnableUnitManipulatItemTrig()

	set TempItem  = whichItem
	set whichItem = null
	set dummyItem = null
endfunction

// 创建失败了也会掉到己方泉水
function CreateItemToUnitSlotByIndex takes unit trigUnit, integer itemId, integer itemSlot returns item
	local real x = GetHeroRevivalPointX(trigUnit)
	local real y = GetHeroRevivalPointY(trigUnit)
	local item whichItem = CreateItem(itemId, x, y)
	local integer i = 0
	local boolean array hasDummyItem
	local item dummyItem
	call DisableUnitManipulatItemTrig()

	// 如果目标已经死亡，并且是英雄/熊灵，则将物品给予临时马甲ItemHolder

	// 如果位置上没有物品 则用空物品挤占
	if itemId > 0 then
		loop
		exitwhen i >(UnitInventorySize(trigUnit)-1)
			if UnitItemInSlot(trigUnit, i) == null and i != itemSlot then
				set dummyItem = CreateItem('I02M', x, y)
				call UnitAddItem(trigUnit, dummyItem)
				set hasDummyItem[i] = true
			else
				set hasDummyItem[i] = false
			endif
			if i == itemSlot then
				call UnitAddItem(trigUnit, whichItem)
			endif
			set i = i + 1
		endloop
		set i = 0
		loop
		exitwhen i > 5
			if hasDummyItem[i] then
				call RemoveItem(UnitItemInSlot(trigUnit, i))
			endif
			set i = i + 1
		endloop
	endif
	call EnableUnitManipulatItemTrig()

	set TempItem = whichItem
	set whichItem = null
	set dummyItem = null
	return TempItem
endfunction

// 设置新物品所有者和自定义值并返回新物品
function UnitReplaceItemSimple takes unit whichUnit, item whichItem, integer itemSlot, integer newItemId returns item
	set TempPlayer = GetItemPlayer(whichItem)
	call RemoveItem(whichItem)
	set TempItem = CreateItemToUnitSlotByIndex(whichUnit, newItemId, itemSlot)
	call SetItemPlayer(TempItem, TempPlayer, false)
	call SetItemUserData(TempItem, 1)
	return TempItem
endfunction

function SyncHeroItems takes unit source, unit to returns nothing
	call UnitAddItem(to, UnitItemInSlot(source, 0))
	call UnitAddItem(to, UnitItemInSlot(source, 1))
	call UnitAddItem(to, UnitItemInSlot(source, 2))
	call UnitAddItem(to, UnitItemInSlot(source, 3))
	call UnitAddItem(to, UnitItemInSlot(source, 4))
	call UnitAddItem(to, UnitItemInSlot(source, 5))
endfunction
