function FZO takes unit u, integer id, integer itemData, item replacedItem returns nothing
	local item it
	local integer slot = GetUnitItemSlot(u, replacedItem)
	local player p = GetItemPlayer(replacedItem)
	call DisableTrigger(UnitManipulatItemTrig)
	call RemoveItem(replacedItem)
	set it = CreateItemToUnitSlotByIndex(u, ItemRealId[id], slot)
	call SetItemPlayer(it, p, false)
	call SetItemUserData(it, itemData)
	call EnableTrigger(UnitManipulatItemTrig)
	set it = null
endfunction
function F0O takes integer itemIndex returns nothing
	local unit 	 whichUnit 	   = GetTriggerUnit()
	local item 	 manipulatedItem = GetManipulatedItem()
	local player p
	if itemIndex == Item_RingOfBasiliusNormal then
		call FZO(whichUnit, Item_RingOfBasiliusHeroes, 1, manipulatedItem)
	elseif itemIndex == Item_RingOfBasiliusHeroes then
		call FZO(whichUnit, Item_RingOfBasiliusNormal, 1, manipulatedItem)
	elseif itemIndex == Item_RingOfAquilaNormal then
		call FZO(whichUnit, Item_RingOfAquilaHeroes, 1, manipulatedItem)
	elseif itemIndex == Item_RingOfAquilaHeroes then
		call FZO(whichUnit, Item_RingOfAquilaNormal, 1, manipulatedItem)
	elseif itemIndex == Item_MonkeyKingBarActivated then
		call FZO(whichUnit, Item_MonkeyKingBarDeactivated, 1, manipulatedItem)
	elseif itemIndex == Item_MonkeyKingBarDeactivated then
		call FZO(whichUnit, Item_MonkeyKingBarActivated, 1, manipulatedItem)
	endif
	if itemIndex == Item_RadianceActivated then
		call FZO(whichUnit, Item_RadianceDeactivated, 1, manipulatedItem)
	elseif itemIndex == Item_RadianceDeactivated then
		call FZO(whichUnit, Item_RadianceActivated, 1, manipulatedItem)
	endif
	if itemIndex == Item_PowerTreadsAgility then
		call FZO(whichUnit, Item_PowerTreadsStrength, 1, manipulatedItem)
	elseif itemIndex == Item_PowerTreadsStrength then
		call FZO(whichUnit, Item_PowerTreadsIntelligence, 1, manipulatedItem)
	elseif itemIndex == Item_PowerTreadsIntelligence then
		call FZO(whichUnit, Item_PowerTreadsAgility, 1, manipulatedItem)
	endif
	if itemIndex == Item_DiffusalBladeLevel1Charged and GetItemCharges(manipulatedItem) == 0 then
		call FZO(whichUnit, Item_DiffusalBladeLevel1Empty, 1, manipulatedItem)
	elseif itemIndex == Item_DiffusalBladeLevel2Charged and GetItemCharges(manipulatedItem) == 0 then
		call FZO(whichUnit, Item_DiffusalBladeLevel2Empty, 1, manipulatedItem)
	elseif itemIndex == Item_AncientJanggoOfEnduranceCharged and GetItemCharges(manipulatedItem) == 0 then
		call FZO(whichUnit, Item_AncientJanggoOfEnduranceEmpty, 1, manipulatedItem)
	endif
	set whichUnit 		= null
	set manipulatedItem = null
endfunction
function F1O takes integer itemIndex returns nothing
	local unit u = GetTriggerUnit()
	local item it = GetManipulatedItem()
	local player p = GetItemPlayer(it)
	local integer i = LoadInteger(OtherHashTable, GetHandleId(p),'0BKB')
	local integer F2O = 0
	if i == 0 then
		set F2O = Item_BlackKingBar9
	elseif i == 9 then
		set F2O = Item_BlackKingBar8
	elseif i == 8 then
		set F2O = Item_BlackKingBar7
	elseif i == 7 then
		set F2O = Item_BlackKingBar6
	elseif i == 6 then
		set F2O = Item_BlackKingBar5
	endif
	if itemIndex == Item_BlackKingBar5 then
		call SetItemCharges(it, 5)
	endif
	if itemIndex == Item_BlackKingBar10 or itemIndex == Item_BlackKingBar9 or itemIndex == Item_BlackKingBar8 or itemIndex == Item_BlackKingBar7 or itemIndex == Item_BlackKingBar6 then
		call FZO(u, F2O, 1, it)
		if i == 0 then
			call SaveInteger(OtherHashTable, GetHandleId(p),'0BKB', 9)
		else
			call SaveInteger(OtherHashTable, GetHandleId(p),'0BKB', IMaxBJ(i -1, 5))
		endif
	endif
	set u = null
	set it = null
endfunction
function F3O takes integer id returns boolean
	local real AXO
	local trigger t
	local real hp
	local unit u = GetTriggerUnit()
	local item it = GetManipulatedItem()
	if id == Item_ArmletOfMordiggianDeactivated then
		set AXO = GetUnitState(u, UNIT_STATE_MAX_LIFE)-GetWidgetLife(u)
		set hp = GetWidgetLife(u)
		call FZO(u, Item_ArmletOfMordiggianActivated, 1, it)
		call UnitRemoveBEimAbility(u)
		call StartTimedUnitFlag(u, 4298, .6)
	elseif id == Item_ArmletOfMordiggianActivated then
		set AXO = GetUnitState(u, UNIT_STATE_MAX_LIFE)-GetWidgetLife(u)
		call FZO(u, Item_ArmletOfMordiggianDeactivated, 1, it)
		call SaveBoolean(OtherHashTable, GetHandleId(u), 20, false)
		call SetHeroStr(u, IMaxBJ(GetHeroStr(u, false)-LoadInteger(OtherHashTable, GetHandleId(u),'ARML'), 1), true)
		call SaveInteger(OtherHashTable, GetHandleId(u),'ARML', 0)
		call UnitRemoveBEimAbility(u)
	endif
	set u = null
	set it = null
	return false
endfunction
function F4O takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local unit whichUnit =(LoadUnitHandle(HY, h, 2))
	local item it
	if ABO(whichUnit) then
		call DisableTrigger(UnitManipulatItemTrig)
		set it = CreateItem('I0HM', GetUnitX(whichUnit), GetUnitY(whichUnit))
		call UnitAddItem(whichUnit, it)
		if GetWidgetLife(it)> 0 then
			call RemoveItem(it)
		endif
		set it = null
		call EnableTrigger(UnitManipulatItemTrig)
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	call SaveBoolean(HY,(GetHandleId(whichUnit)), 129,(false))
	set t = null
	set whichUnit = null
	return false
endfunction
function F5O takes integer itemIndex returns nothing
	local unit whichUnit = GetTriggerUnit()
	local item UWV = GetManipulatedItem()
	local trigger t
	if (itemIndex == Item_MantaStyleMelee or itemIndex == Item_MantaStyleRanged) and(LoadBoolean(HY,(GetHandleId(whichUnit)), 129)) then
		set t = CreateTrigger()
		call TriggerRegisterTimerEvent(t, .41, false)
		call TriggerAddCondition(t, Condition(function F4O))
		call SaveUnitHandle(HY,(GetHandleId(t)), 2,(whichUnit))
		set t = null
	endif
	set whichUnit = null
	set UWV = null
endfunction

function F6O takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	call SetItemDroppable(LoadItemHandle(HY, h, 0), true)
	call FlushChildHashtable(HY, h)
	call DestroyTimer(t)
	set t = null
endfunction

function F7O takes nothing returns boolean
	local timer t = CreateTimer()
	local integer h = GetHandleId(t)
	call TimerStart(t, LoadInteger(ItemCooldownHashTable, GetItemTypeId(GetManipulatedItem()),'00CD'), false, function F6O)
	call SetItemDroppable(GetManipulatedItem(), false)
	call SaveItemHandle(HY, h, 0, GetManipulatedItem())
	set t = null
	return false
endfunction

// 实际上，物品换手是可以继承冷却，但如果丢在地上再被其他人捡起来，则物品不会进入cd，因为DOTA把丢在地上的物品删除新建了个可拾取版本的物品。
// 先禁止物品丢弃，更好的优化方法是将冷却时间结束的时间戳存在被丢弃的可拾取物品上，拿取时再进行判断和设置冷却时间。

function F9O takes nothing returns boolean
	local unit    whichUnit = GetTriggerUnit()
	local item    whichItem = GetManipulatedItem()
	local integer itemIndex = GetItemIndex(whichItem)
	local integer itemId 	= GetItemTypeId(whichItem)
	// 管熊灵物品换手的
	if GetUnitTypeId(whichUnit)!='e00E' and (GetUnitAbilityLevel(whichUnit,'A0A5')> 0 or IsUnitSpiritBear(whichUnit)) then
		call SpiritBearOnUseItem(whichUnit, whichItem)
	endif
	if itemIndex == Item_DagonLevel1 or itemIndex == Item_DagonLevel2 or itemIndex == Item_DagonLevel3 or itemIndex == Item_DagonLevel4 or itemIndex == Item_DagonLevel5 then
		call SetItemCharges(whichItem, GetItemCharges(whichItem) + 1)
	elseif itemId == ItemRealId[Item_EnchantedMango] or itemId == ItemRealId[Item_IronwoodBranch] or itemId == ItemRealId[Item_MoonShard] then
		// 使用芒果 树枝 银月 那就删了
		call RemoveItem(whichItem)
	endif
	if VE then
		call UnitOnFastCombine(whichUnit, GetCombinedIndexByItemIndex(GetItemIndexEx(whichItem), true), GetItemPlayer(whichItem))
		set VE = false
	endif
	call F0O(itemIndex)

	// 使用魔瓶时
	call AKO()
	call FYO()
	call F3O(itemIndex)
	call F1O(itemIndex)
	call F5O(itemIndex)
	set whichItem = null
	set whichUnit = null
	return false
endfunction
