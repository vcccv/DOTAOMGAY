function ManipulatItemDelayOnExpired takes nothing returns boolean
	local trigger trig 			  = GetTriggeringTrigger()
	local integer h 			  = GetHandleId(trig)
	local unit 	  whichUnit 	  = (LoadUnitHandle(HY, h, 26))
	local integer eventType 	  = (LoadInteger(HY, h, 97))
	local integer itemIndex 	  = (LoadInteger(HY, h, 93))
	// 至少代表拾取的物品在拾取事件里已经被删除
	local boolean itemRemoved 		  = (LoadBoolean(HY, h, 95))
	local item    whichItem
	local player  unitOwnerPlayer = GetOwningPlayer(whichUnit)
	local player  itemOwnerPlayer
	local integer charges
	local boolean charged = false
	local item    newItem
	local integer charges2
	local item    stackingItemTarget
	local real    x
	local real    y
	// 新创建的物品？
	local item 	  X3O
	local boolean X4O = false
	call DisableTrigger(C3V)
	if itemRemoved then
		set X3O 			= null
		set itemOwnerPlayer = (LoadPlayerHandle(HY, h, 54))
		set charges 		= (LoadInteger(HY, h, 76))
	else
		set whichItem 		= (LoadItemHandle(HY, h, 96))
		set X3O 	  		= whichItem
		set itemOwnerPlayer = GetItemPlayer(whichItem)
		set charges 		= GetItemCharges(whichItem)
	endif
	if not itemRemoved and whichItem == null then
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(trig)
		call EnableTrigger(C3V)
		set trig = null
		set whichUnit = null
		set unitOwnerPlayer = null
		return false
	endif
	if eventType == 1 then
		// 拾取者和物品所有者不一致，拾取者是能量圈
		if unitOwnerPlayer != itemOwnerPlayer and GetUnitTypeId(whichUnit) == 'ncop' then
			if IsItemPerishableByIndex(GetRealItemIndex(itemIndex)) or IsItemChargedByIndex(GetRealItemIndex(itemIndex)) then
				set charged = true
			endif
			if IsPlayerEnemy(unitOwnerPlayer, itemOwnerPlayer) then
				call DeferredCreateItem(ItemPowerUpId[itemIndex], CirclesX[GetPlayerId(unitOwnerPlayer)], CirclesY[GetPlayerId(unitOwnerPlayer)], itemOwnerPlayer, charged, charges)
			else
				call DeferredCreateItem(ItemPowerUpId[itemIndex], CirclesX[GetPlayerId(itemOwnerPlayer)], CirclesY[GetPlayerId(itemOwnerPlayer)], itemOwnerPlayer, charged, charges)
			endif
			call InterfaceErrorForPlayer(unitOwnerPlayer, GetObjectName('n0DR'))
			if not itemRemoved then
				set X4O = true
				call SilentRemoveItem(whichItem)
			endif
		elseif not Mode__PoolMode and not itemRemoved 			/*
			*/ and GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN /*
			*/ and GetDisabledItemRealId(whichItem) != 0 		/*
			*/ and (unitOwnerPlayer == itemOwnerPlayer or (GetPlayerSlotState(itemOwnerPlayer) == PLAYER_SLOT_STATE_LEFT)) then
			// 不是养人模式，拿的是实体物品，并且是禁用物品；并且自己就是物品所有者或物品所有者已离线
			
			// 继承遗产部分
			set charged = IsItemChargedByIndex(itemIndex)
			// 物品所有者已经离线，并且物品是神符类魔瓶时不重新创建
			if not (GetPlayerSlotState(itemOwnerPlayer) == PLAYER_SLOT_STATE_LEFT and IsItemRuneMagicalBottleByIndex(itemIndex)) then
				// 替换成可用版本给拾取者
				call SilentRemoveItem(whichItem)
				set X4O = true
				set newItem = UnitAddItemById(whichUnit, ItemRealId[itemIndex])
				set X3O = newItem
				call SetItemPlayer(newItem, itemOwnerPlayer, false)
				call SetItemUserData(newItem, 0)
				// 如果是充能并且是吃喝三件套则继承充能。
				if charged or itemIndex == Item_AncientTangoOfEssifation or itemIndex == Item_HealingSalve or itemIndex == Item_ClarityPotion then
					call SetItemCharges(newItem, charges)
				endif
			endif
		elseif not Mode__PoolMode and not itemRemoved 			  /*
			*/ and GetItemType(whichItem) == ITEM_TYPE_PERMANENT  /*
			*/ and unitOwnerPlayer != itemOwnerPlayer 			  /*
			*/ and ItemDisabledId[GetItemIndexEx(whichItem)] != 0 /*
			*/ and not (GetPlayerSlotState(itemOwnerPlayer) == PLAYER_SLOT_STATE_LEFT) then
			// 不是养人模式，拿的是实体物品，并且是可用物品；并且物品所有者还在线

			// 替换成禁用版本给拾取者
			set charged = IsItemChargedByIndex(itemIndex)
			call SilentRemoveItem(whichItem)
			set X4O = true
			set newItem = UnitAddItemById(whichUnit, ItemDisabledId[itemIndex])
			set X3O = newItem
			call SetItemPlayer(newItem, itemOwnerPlayer, false)
			call SetItemUserData(newItem, 0)
			if charged then
				call SetItemCharges(newItem, charges)
			endif
		elseif not itemRemoved and GetItemType(whichItem) == ITEM_TYPE_PERMANENT /*
			*/ and IsItemAghanimScepter(whichItem) and IsUnitType(whichUnit, UNIT_TYPE_HERO) then
			
			// 拿到实体物品，并且是可用物品，是神杖物品，拾取者是英雄
			if GetUnitScepterUpgradeSkillCount(whichUnit) > 0 then // 如果升级成功，则返回true，没有可升级的技能，单位就只会持有Item_AghanimScepterBasic
				// 拿的是基础神杖或有贪婪被动 并且不是贪婪神杖
				if ( itemIndex == Item_AghanimScepterBasic or (IsPlayerSkillPickedByIndex(itemOwnerPlayer,(39 -1)* 4 + 3) ) and itemIndex != Item_AghanimScepterGiftable) then
					call SilentRemoveItem(whichItem)
					// 拥有贪婪
					if IsPlayerSkillPickedByIndex(itemOwnerPlayer, SKILL_INDEX_GOBLIN_GREED) then
						set newItem = UnitAddItemById(whichUnit, ItemRealId[Item_AghanimScepterGiftable])
					else
						set newItem = UnitAddItemById(whichUnit, ItemRealId[Item_AghanimScepter])
					endif
					set X3O = newItem
					call SetItemPlayer(newItem, itemOwnerPlayer, false)
					call SetItemUserData(newItem, 1) // 合成时好像没触发丢弃
					set X4O = ECO(itemOwnerPlayer, whichUnit, 0)
				else
					call SetItemUserData(whichItem, 1)
					set X4O = ECO(itemOwnerPlayer, whichUnit, 0)
				endif
			else
				if itemIndex != Item_AghanimScepterBasic then
					call SilentRemoveItem(whichItem)
					set newItem = UnitAddItemById(whichUnit, ItemRealId[Item_AghanimScepterBasic])
					set X3O = newItem
					call SetItemPlayer(newItem, itemOwnerPlayer, false)
					call SetItemUserData(newItem, 1)
					set X4O = ECO(itemOwnerPlayer, whichUnit, 0)
				else
					call SetItemUserData(whichItem, 1)
					set X4O = ECO(itemOwnerPlayer, whichUnit, 0)
				endif
			endif
		elseif not itemRemoved and GetItemType(whichItem) == ITEM_TYPE_ARTIFACT then
			// 拿到实体物品，并且是可堆叠可用物品，
			if ( unitOwnerPlayer != itemOwnerPlayer and not IsPlayerOffline(itemOwnerPlayer) and /*
				*/ (itemIndex == Item_AncientTangoOfEssifation or itemIndex == Item_HealingSalve or itemIndex == Item_ClarityPotion)) then
				// 拾取者和物品所有者不一致，并且物品所有者已经不在线，物品类型是吃喝三件套。
				
				// 替换成禁用版本给拾取者
				call DisableUnitManipulatItemTrig()
				call SilentRemoveItem(whichItem)
				//set newItem = UnitAddItemById(whichUnit, ItemDisabledId[itemIndex])
				set newItem = CreateItem(ItemDisabledId[itemIndex], GetUnitX(whichUnit), GetUnitY(whichUnit))
				set X3O = newItem
				call SetItemPlayer(newItem, itemOwnerPlayer, false)
				call SetItemUserData(newItem, 1)
				call SetItemCharges(newItem, charges)
				call UnitAddItem(whichUnit, newItem)
				call EnableUnitManipulatItemTrig()
			else
				// 检查是否已有其他可堆叠物品，如果有则删除物品并给那个物品加上拾取物品的充能
				call DisableUnitManipulatItemTrig()
				set stackingItemTarget = GetStackingItemTarget(itemOwnerPlayer, whichUnit, itemIndex, whichItem)
				if stackingItemTarget != null then
					call SetItemCharges(stackingItemTarget, charges + GetItemCharges(stackingItemTarget))
					call SilentRemoveItem(whichItem)
					set X3O = null
				endif
				call EnableUnitManipulatItemTrig()
			endif
		elseif itemRemoved and IsItemPerishableByIndex(GetRealItemIndex(itemIndex)) then
			// 拾取了非实体，并且是消耗品
			if (unitOwnerPlayer == itemOwnerPlayer) then
				// 是自己的物品
				call DisableUnitManipulatItemTrig()
				// tp特殊操作一下下
				if GetRealItemIndex(itemIndex) == Item_TownPortalScroll and ( IsUnitType(whichUnit, UNIT_TYPE_HERO) or IsUnitSpiritBear(whichUnit) ) then
					call UnitAddTownPortalScrollCharges(whichUnit, charges)
				else
					if itemIndex == Item_ObserverWardStackable or itemIndex == Item_SentryWardStackable then
						// 没格子时
						if GetUnitEmptyInventorySlotCount(whichUnit) == 0 then
							set newItem = GetStackingItemTargetByStackableWard(whichUnit)
							set charges  = LoadInteger(HY, h, 'O')
							set charges2 = LoadInteger(HY, h, 'S')
							if newItem != null then
								// 叠加真假眼
								call AddObserverWardStack(newItem, charges, true)
								call AddSentryWardStack(newItem, charges2, true)
							else
								// 身上没可堆叠版本真假眼 但假如有独立包装真假眼 则叠加计算
								// 叠加不了就创建到地上，然后重新设置物品叠加次数
								set TempItem = GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_ObserverWard])
								if TempItem != null then
									set charges = charges + GetItemCharges(TempItem)
									call SilentRemoveItem(TempItem)
								endif
								set charges2 = LoadInteger(HY, h, 'S')
								set TempItem = GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_SentryWard])
								if TempItem != null then
									set charges2 = charges2 + GetItemCharges(TempItem)
									call SilentRemoveItem(TempItem)
								endif
								
								// 如果还有格子(独立包装物品已被删除)的话，则创建新的堆叠版本给予目标
								if GetUnitEmptyInventorySlotCount(whichUnit) != 0 then
									set newItem = CreateItem(ItemRealId[Item_ObserverWardStackable], GetUnitX(whichUnit), GetUnitY(whichUnit))
									call SetItemPlayer(newItem, itemOwnerPlayer, false)
									call SetItemUserData(newItem, 1)
									
									call AddObserverWardStack(newItem, charges, true)
									call AddSentryWardStack(newItem, charges2, true)
									call UnitAddItem(whichUnit, newItem)
								else
									call InterfaceErrorForPlayer(unitOwnerPlayer, GetObjectName('n02O'))
									set newItem = CreateItem(ItemPowerUpId[itemIndex], (((LoadReal(HY, h, 6)))* 1.),(((LoadReal(HY, h, 7)))* 1.))
									call SetItemPlayer(newItem, itemOwnerPlayer, false)
									call SetItemUserData(newItem, 1)
									
									call AddObserverWardStack(newItem, charges, true)
									call AddSentryWardStack(newItem, charges2, true)
								endif
							endif
						else
							// 有格子拿堆叠真假眼时
							call DisableUnitManipulatItemTrig()
							// 计算堆叠时顺带把身上的独立包装真假眼并入计算(如果有的话)
							set charges  = LoadInteger(HY, h, 'O')
							set TempItem = GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_ObserverWard])
							if TempItem != null then
								set charges = charges + GetItemCharges(TempItem)
								call SilentRemoveItem(TempItem)
							endif
							set charges2 = LoadInteger(HY, h, 'S')
							set TempItem = GetItemOfTypeFromUnit(whichUnit, ItemRealId[Item_SentryWard])
							if TempItem != null then
								set charges2 = charges2 + GetItemCharges(TempItem)
								call SilentRemoveItem(TempItem)
							endif

							set newItem = CreateItem(ItemRealId[itemIndex], GetUnitX(whichUnit), GetUnitY(whichUnit))
							call SetItemPlayer(newItem, itemOwnerPlayer, false)
							call SetItemUserData(newItem, 1)
							
							call AddObserverWardStack(newItem, charges, true)
							call AddSentryWardStack(newItem, charges2, true)
							call UnitAddItem(whichUnit, newItem)
							// call BJDebugMsg("我捡起来了handle:" + I2S(GetHandleId(newItem)) + "" + " charges" + I2S(charges) + " charges2:" + I2S(charges2))
							call EnableUnitManipulatItemTrig()
						endif
						// 满格子，并且没有可堆叠物品
					elseif GetUnitEmptyInventorySlotCount(whichUnit) == 0 and GetStackingItemTargetByIndex(itemOwnerPlayer, whichUnit, itemIndex) == null then
						if ( itemIndex == Item_ObserverWard or itemIndex == Item_SentryWard ) and GetStackingItemTargetByStackableWard(whichUnit) != null then
							// 捡取真假眼时，如果身上已有堆叠真假眼则增加充能
							set stackingItemTarget = GetStackingItemTargetByStackableWard(whichUnit)
							if itemIndex == Item_ObserverWard then
								call AddObserverWardStack(stackingItemTarget, charges, true)
							elseif itemIndex == Item_SentryWard then
								call AddSentryWardStack(stackingItemTarget, charges, true)
							endif
						else
							// 格子满了提示
							call InterfaceErrorForPlayer(unitOwnerPlayer, GetObjectName('n02O'))
							call DeferredCreateItem(ItemPowerUpId[(itemIndex)],(((LoadReal(HY, h, 6)))* 1.),(((LoadReal(HY, h, 7)))* 1.),(itemOwnerPlayer),(true),(charges))
						endif
					else
						// 获得可堆叠物品目标
						set stackingItemTarget = GetStackingItemTargetByIndex(itemOwnerPlayer, whichUnit, itemIndex)
						if stackingItemTarget == null then
							// 没有可以堆叠的物品，则直接创建可用物品
							//set newItem = UnitAddItemById(whichUnit, ItemRealId[itemIndex])
							set newItem = CreateItem(ItemRealId[itemIndex], GetUnitX(whichUnit), GetUnitY(whichUnit))
							set X3O = newItem
							call SetItemPlayer(newItem, itemOwnerPlayer, false)
							call SetItemUserData(newItem, 1)
							call SetItemCharges(newItem, charges)
							call UnitAddItem(whichUnit, newItem)
						else
							// 增加充能
							call SetItemCharges(stackingItemTarget, charges + GetItemCharges(stackingItemTarget))
						endif
					endif
				endif
				call EnableUnitManipulatItemTrig()
			else
				// 不是自己的物品
				// 如果有禁用版本则使用禁用物品Id，没有禁用版本使用可用物品Id
				if ItemDisabledId[itemIndex]> 0 then
					set Q2 = ItemDisabledId[itemIndex]
				else
					set Q2 = ItemRealId[itemIndex]
				endif
				call DisableUnitManipulatItemTrig()
				set stackingItemTarget = GetStackingItemTargetByIndex(itemOwnerPlayer, whichUnit, itemIndex)
				if stackingItemTarget == null and GetUnitEmptyInventorySlotCount(whichUnit) != 0 then
					// 没有可堆叠物品并且有剩余格子，则给对应版本的
					//set newItem = UnitAddItemById(whichUnit, Q2)
					set newItem = CreateItem(Q2, GetUnitX(whichUnit), GetUnitY(whichUnit))
					set X3O = newItem
					call SetItemPlayer(newItem, itemOwnerPlayer, false)
					call SetItemUserData(newItem, 1)
					call SetItemCharges(newItem, charges)
					call UnitAddItem(whichUnit, newItem)
				elseif stackingItemTarget == null and GetUnitEmptyInventorySlotCount(whichUnit) == 0 then
					// 没有可堆叠物品并且没剩余格子，格子满了提示
					call InterfaceErrorForPlayer(unitOwnerPlayer, GetObjectName('n02O'))
					call DeferredCreateItem(ItemPowerUpId[(itemIndex)],(((LoadReal(HY, h, 6)))* 1.),(((LoadReal(HY, h, 7)))* 1.),(itemOwnerPlayer),(true),(charges))
				else
					// 充能增加
					call SetItemCharges(stackingItemTarget, charges + GetItemCharges(stackingItemTarget))
				endif
				call EnableUnitManipulatItemTrig()
			endif
		elseif itemRemoved then
			// 拾取了非实体，应该是某种预先合成
			call EJO(itemOwnerPlayer, whichUnit, null, itemIndex, LoadReal(HY, h, 6), LoadReal(HY, h, 7), charges, 1)
		elseif not itemRemoved and /*
			*/ (GetItemType(whichItem) == ITEM_TYPE_PERMANENT or GetItemType(whichItem) == ITEM_TYPE_CAMPAIGN) then
			// 拾取了实体，可用物品或禁用物品
			call SetItemUserData(whichItem, 1)
			// 合成
			set X4O = ECO(itemOwnerPlayer, whichUnit, 0)
		endif
		// 没有更新物品(或合成失败)标志 但是新物品被设置了，并且新物品属于实体类物品
		
		if not X4O and X3O != null and not H8X(X3O) then
			//call BJDebugMsg("我想替换")
			// 替换信使版本
			set X4O = XYO(whichUnit, X3O)
		endif
		if not X4O and X3O != null and not H8X(X3O) then
			call XLO(whichUnit, X3O)
		endif
	else
		// drop
		if GetWidgetLife(whichItem)> 0 then
			set TempItem = whichItem
			if GetItemUserData(whichItem)==-500 then
				call RemoveItem(whichItem)
			elseif not IsItemOwned(whichItem) then
				if GetItemType(whichItem) == ITEM_TYPE_ARTIFACT or IsItemChargedByIndex(itemIndex) or itemIndex == Item_HealingSalve or itemIndex == Item_ClarityPotion or itemIndex == Item_AncientTangoOfEssifation or itemIndex == Item_TomeOfKnowledge then
					set charged = true
				endif

				if itemIndex == Item_ObserverWardStackable or itemIndex == Item_SentryWardStackable then
					set charges  = GetObserverWardStack(whichItem)
					set charges2 = GetSentryWardStack(whichItem)
					//call BJDebugMsg("丢地上之后：handle:" + I2S(GetHandleId(whichItem)) + "GetObserverWardStack" + I2S(GetObserverWardStack(whichItem)) + "GetSentryWardStack:" + I2S(GetSentryWardStack(whichItem)))
				endif
				call MHItem_SetCollisionType(whichItem, UNIT_COLLISION_TYPE_NONE, UNIT_COLLISION_TYPE_NONE)
				set x = GetItemX(whichItem)
				set y = GetItemY(whichItem)
				call SilentRemoveItem(whichItem)

				set newItem = CreatePickableItem(ItemPowerUpId[itemIndex], x, y, itemOwnerPlayer, charged, charges)
				if itemIndex == Item_ObserverWardStackable or itemIndex == Item_SentryWardStackable then
					call AddObserverWardStack(newItem, charges, true)
					call AddSentryWardStack(newItem, charges2, true)
					//call BJDebugMsg("添加了: handle:" + I2S(GetHandleId(newItem)) + " charges" + I2S(charges) + " charges2:" + I2S(charges2))
				endif

			endif
		endif
	endif
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(trig)
	call EnableTrigger(C3V)
	set trig = null
	set whichItem = null
	set whichUnit = null
	set unitOwnerPlayer = null
	set itemOwnerPlayer = null
	set newItem = null
	set stackingItemTarget = null
	set X3O = null
	return false
endfunction 
