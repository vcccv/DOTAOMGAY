function XHO takes integer XJO returns boolean
	return XJO == Item_EyeOfSkadiRanged or XJO == Item_EyeOfSkadiMelee or XJO == Item_QuellingBladeRanged or XJO == Item_QuellingBladeMelee or XJO == Item_StoutShieldRanged or XJO == Item_StoutShieldMelee or XJO == Item_PoorManShieldRanged or XJO == Item_PoorManShieldMelee or XJO == Item_VanguardRanged or XJO == Item_VanguardMelee or XJO == Item_OrbOfVenomRanged or XJO == Item_OrbOfVenomMelee or XJO == Item_MantaStyleRanged or XJO == Item_MantaStyleMelee
endfunction
function XKO takes unit u, item it returns nothing
	local integer unitTypeId = GetUnitTypeId(u)
	local integer TZE = GetItemIndex(it)
	local player p
	if XHO(TZE) == false then
		return
	endif
	if IsUnitType(u, UNIT_TYPE_MELEE_ATTACKER) or IsUnitType(u, UNIT_TYPE_HERO) == false then
		if TZE == Item_EyeOfSkadiRanged then
			set p = GetItemPlayer(it)
			call SilentRemoveItem(it)
			call TDE(u, ItemRealId[Item_EyeOfSkadiMelee], p, false, 1)
		elseif TZE == Item_StoutShieldRanged then
			set p = GetItemPlayer(it)
			call SilentRemoveItem(it)
			call TDE(u, ItemRealId[Item_StoutShieldMelee], p, false, 1)
		elseif TZE == Item_PoorManShieldRanged then
			set p = GetItemPlayer(it)
			call SilentRemoveItem(it)
			call TDE(u, ItemRealId[Item_PoorManShieldMelee], p, false, 1)
		elseif TZE == Item_VanguardRanged then
			set p = GetItemPlayer(it)
			call SilentRemoveItem(it)
			call TDE(u, ItemRealId[Item_VanguardMelee], p, false, 1)
		elseif TZE == Item_OrbOfVenomRanged then
			set p = GetItemPlayer(it)
			call SilentRemoveItem(it)
			call TDE(u, ItemRealId[Item_OrbOfVenomMelee], p, false, 1)
		endif
	else
		if TZE == Item_EyeOfSkadiMelee then
			set p = GetItemPlayer(it)
			call SilentRemoveItem(it)
			call TDE(u, ItemRealId[Item_EyeOfSkadiRanged], p, false, 1)
		elseif TZE == Item_StoutShieldMelee then
			set p = GetItemPlayer(it)
			call SilentRemoveItem(it)
			call TDE(u, ItemRealId[Item_StoutShieldRanged], p, false, 1)
		elseif TZE == Item_PoorManShieldMelee then
			set p = GetItemPlayer(it)
			call SilentRemoveItem(it)
			call TDE(u, ItemRealId[Item_PoorManShieldRanged], p, false, 1)
		elseif TZE == Item_VanguardMelee then
			set p = GetItemPlayer(it)
			call SilentRemoveItem(it)
			call TDE(u, ItemRealId[Item_VanguardRanged], p, false, 1)
		elseif TZE == Item_OrbOfVenomMelee then
			set p = GetItemPlayer(it)
			call SilentRemoveItem(it)
			call TDE(u, ItemRealId[Item_OrbOfVenomRanged], p, false, 1)
		endif
	endif
endfunction
function XLO takes unit whichUnit, item whichItem returns boolean
	local unit 	  tempUnit 	= whichUnit
	local integer itemIndex = GetItemIndexEx(whichItem)
	local real	  x
	local real	  y
	local integer i
	local boolean XMO = true
	set x = GetUnitX(tempUnit)
	set y = GetUnitY(tempUnit)
	if itemIndex == Item_EmptyBottleStore then
		call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ReplenishMana\\SpiritTouchTarget.mdl", tempUnit, "overhead"))
		call IRX(GetOwningPlayer(tempUnit), "Abilities\\Spells\\Human\\Heal\\HealTarget.wav")
		set TempPlayer = GetItemPlayer(whichItem)
		call SilentRemoveItem(whichItem)
		call TDE(whichUnit, ItemRealId[Item_MagicalBottleCharges3], TempPlayer, false, 1)
		call UnitRemoveAbility(tempUnit,'B0GI')
	endif
	// 散失充能 没充了就换空的
	if (itemIndex) == Item_DiffusalBladeLevel1Charged and GetItemCharges(whichItem) == 0 then
		set TempPlayer = GetItemPlayer(whichItem)
		call SilentRemoveItem(whichItem)
		call TDE(whichUnit, ItemRealId[Item_DiffusalBladeLevel1Empty], TempPlayer, false, 1)
	endif
	// 战鼓充能 没充能了就换
	if itemIndex == Item_AncientJanggoOfEnduranceCharged and GetItemCharges(whichItem) == 0 then
		set TempPlayer = GetItemPlayer(whichItem)
		call SilentRemoveItem(whichItem)
		call TDE(whichUnit, ItemRealId[Item_AncientJanggoOfEnduranceEmpty], TempPlayer, false, 1)
	endif
	call DisableTrigger(UnitManipulatItemTrig)
	// 动力鞋
	if (itemIndex == Item_PowerTreadsStrength or itemIndex == Item_PowerTreadsAgility or itemIndex == Item_PowerTreadsIntelligence) and(GZX(tempUnit, ItemRealId[Item_PowerTreadsStrength], whichItem) != null or GZX(tempUnit, ItemRealId[Item_PowerTreadsAgility], whichItem) != null or GZX(tempUnit, ItemRealId[Item_PowerTreadsIntelligence], whichItem) != null) then
		call InterfaceErrorForPlayer(GetOwningPlayer(tempUnit), GetObjectName('n02L'))
		set TempPlayer = GetItemPlayer(whichItem)
		call RemoveItem(whichItem)
		set TempItem = CreateItem(ItemPowerUpId[itemIndex], x, y)
		call SetItemPlayer(TempItem, TempPlayer, false)
		call SetItemUserData(TempItem, 1)
	endif
	// 臂章
	if (itemIndex == Item_ArmletOfMordiggianDeactivated /*
		*/ or itemIndex == Item_ArmletOfMordiggianActivated /*
		*/ or itemIndex == Item_ArmletOfMordiggianDeactivated_CourierEdition /*
		*/ or itemIndex == Item_ArmletOfMordiggianActivated_CourierEdition) /*
		*/ and (GZX(tempUnit, ItemRealId[Item_ArmletOfMordiggianDeactivated], whichItem) != null /*
		*/ or GZX(tempUnit, ItemRealId[Item_ArmletOfMordiggianActivated], whichItem) != null /*
		*/ or GZX(tempUnit, ItemRealId[Item_ArmletOfMordiggianDeactivated_CourierEdition], whichItem) != null /*
		*/ or GZX(tempUnit, ItemRealId[Item_ArmletOfMordiggianActivated_CourierEdition], whichItem) != null) then
		
		// 是臂章物品，并且已经有相关物品了。
		// 只能有一个臂章
		//call BJDebugMsg("提示了啊")
		call InterfaceErrorForPlayer(GetOwningPlayer(tempUnit), GetObjectName('n02C'))
		set TempPlayer = GetItemPlayer(whichItem)
		call RemoveItem(whichItem)
		set TempItem = CreateItem(ItemPowerUpId[itemIndex], x, y)
		call SetItemPlayer(TempItem, TempPlayer, false)
		call SetItemUserData(TempItem, 1)
	endif
	// bkb 重设次数
	if (itemIndex == Item_BlackKingBar10 or itemIndex == Item_BlackKingBar9 or itemIndex == Item_BlackKingBar8 or itemIndex == Item_BlackKingBar7 or itemIndex == Item_BlackKingBar6 or itemIndex == Item_BlackKingBar5) then
		set i = LoadInteger(OtherHashTable, GetHandleId(GetOwningPlayer(tempUnit)), '0BKB')
		if i == 0 and itemIndex != Item_BlackKingBar10 then
			set TempPlayer = GetItemPlayer(whichItem)
			call SilentRemoveItem(whichItem)
			call TDE(whichUnit, ItemRealId[Item_BlackKingBar10], TempPlayer, false, 1)
		elseif i == 9 and itemIndex != Item_BlackKingBar9 then
			set TempPlayer = GetItemPlayer(whichItem)
			call SilentRemoveItem(whichItem)
			call TDE(whichUnit, ItemRealId[Item_BlackKingBar9], TempPlayer, false, 1)
		elseif i == 8 and itemIndex != Item_BlackKingBar8 then
			set TempPlayer = GetItemPlayer(whichItem)
			call SilentRemoveItem(whichItem)
			call TDE(whichUnit, ItemRealId[Item_BlackKingBar8], TempPlayer, false, 1)
		elseif i == 7 and itemIndex != Item_BlackKingBar7 then
			set TempPlayer = GetItemPlayer(whichItem)
			call SilentRemoveItem(whichItem)
			call TDE(whichUnit, ItemRealId[Item_BlackKingBar7], TempPlayer, false, 1)
		elseif i == 6 and itemIndex != Item_BlackKingBar6 then
			set TempPlayer = GetItemPlayer(whichItem)
			call SilentRemoveItem(whichItem)
			call TDE(whichUnit, ItemRealId[Item_BlackKingBar6], TempPlayer, false, 1)
		elseif i == 5 and itemIndex != Item_BlackKingBar5 then
			set TempPlayer = GetItemPlayer(whichItem)
			call SilentRemoveItem(whichItem)
			call TDE(whichUnit, ItemRealId[Item_BlackKingBar5], TempPlayer, false, 1)
		endif
	endif
	// 原始圣剑
	if (itemIndex == Item_DivineRapier_Original and IsPlayerEnemy(GetItemPlayer(whichItem), GetOwningPlayer(tempUnit))) then
		// 被敌对玩家拿了就变自由圣剑
		set TempPlayer = GetItemPlayer(whichItem)
		call SilentRemoveItem(whichItem)
		set TempItem = UnitAddItemById(tempUnit, ItemRealId[Item_DivineRapier_Free])
		call SetItemPlayer(TempItem, TempPlayer, false)
		call SetItemUserData(TempItem, 1)
	endif
	// 拿盾
	// 熊灵或信使不给拿盾
	if (itemIndex == Item_AegisOfTheImmortal) and (IsUnitCourier(tempUnit) or IsUnitSpiritBear(tempUnit)) then
		// 信使不能拿盾的提示
		if IsUnitCourier(tempUnit) then
			call InterfaceErrorForPlayer(GetOwningPlayer(tempUnit), GetObjectName('n02K'))
		endif
		set TempPlayer = GetItemPlayer(whichItem)
		set Q2 = GetItemCharges(whichItem)
		call RemoveItem(whichItem)
		// ?
		if itemIndex == Item_AegisOfTheImmortal then
			set TempItem = CreateItem(ItemPowerUpId[itemIndex], GetRectCenterX(gg_rct_RoshanSpawn), GetRectCenterY(gg_rct_RoshanSpawn))
			call SetItemCharges(TempItem, Q2)
		endif
		call SetItemPlayer(TempItem, TempPlayer, false)
		call SetItemUserData(TempItem, 1)
	endif
	call EnableTrigger(UnitManipulatItemTrig)
	if XMO then
		call XKO(whichUnit, whichItem)
	endif
	set tempUnit = null
	set whichItem = null
	return false
endfunction

function XSO takes unit whichUnit, item whichItem returns boolean
	local integer itemId 		= 0
	local item 	  tempItem  	= whichItem
	local integer itemIndex 	= GetItemIndex(tempItem)
	local integer newIndex  	= 0
	local boolean result 		= false
	local integer disabledIndex = GetDisabledItemIndex(tempItem)
	local boolean disableState 	= false
	if IsUnitType(whichUnit, UNIT_TYPE_HERO) then
		// 如果是英雄 则从信使版本转回来
		if itemIndex == Item_HelmOfTheDominator_CourierEdition then
			set newIndex = Item_HelmOfTheDominator
		elseif itemIndex == Item_HandOfMidas_CourierEdition then
			set newIndex = Item_HandOfMidas
		elseif itemIndex == Item_ArmletOfMordiggianActivated_CourierEdition then
			set newIndex = Item_ArmletOfMordiggianActivated
		elseif itemIndex == Item_ArmletOfMordiggianDeactivated_CourierEdition then
			set newIndex = Item_ArmletOfMordiggianDeactivated
		elseif itemIndex == Item_ShivaGuard_CourierEdition then
			set newIndex = Item_ShivaGuard
		elseif itemIndex == Item_GemOfTrueSight_CourierEdition then
			set newIndex = Item_GemOfTrueSight
		endif
		if disabledIndex == Item_GemOfTrueSight_CourierEdition then
			set newIndex = Item_GemOfTrueSight
			set disableState = true
		endif
		if newIndex != 0 then
			set TempPlayer = GetItemPlayer(tempItem)
			call SilentRemoveItem(tempItem)
			if disableState then
				set TempItem = UnitAddItemById(whichUnit, ItemDisabledId[newIndex])
			else
				set TempItem = UnitAddItemById(whichUnit, ItemRealId[newIndex])
			endif
			call SetItemPlayer(TempItem, TempPlayer, false)
			call SetItemUserData(TempItem, 1)
			set result = true
		endif
	else
		// 如果是信使

		// 不知为何只判了宝石 也许有bug?
		if itemIndex == Item_HelmOfTheDominator then
			set newIndex = Item_HelmOfTheDominator_CourierEdition
		elseif itemIndex == Item_HandOfMidas then
			set newIndex = Item_HandOfMidas_CourierEdition
		elseif itemIndex == Item_ArmletOfMordiggianActivated then
			set newIndex = Item_ArmletOfMordiggianActivated_CourierEdition
		elseif itemIndex == Item_ArmletOfMordiggianDeactivated then
			set newIndex = Item_ArmletOfMordiggianDeactivated_CourierEdition
		elseif itemIndex == Item_ShivaGuard then
			set newIndex = Item_ShivaGuard_CourierEdition
		elseif itemIndex == Item_GemOfTrueSight then
			set newIndex = Item_GemOfTrueSight_CourierEdition
		endif

		// if itemIndex == Item_GemOfTrueSight then
		// 	set newIndex = Item_GemOfTrueSight_CourierEdition
		// endif
		if disabledIndex == Item_GemOfTrueSight then
			set newIndex = Item_GemOfTrueSight_CourierEdition
			set disableState = true
		endif
		//call BJDebugMsg(I2S(newIndex))
		if newIndex != 0 then
			set TempPlayer = GetItemPlayer(tempItem)
			call SilentRemoveItem(tempItem)
			if disableState then
				set TempItem = UnitAddItemById(whichUnit, ItemDisabledId[newIndex])
			else
				set TempItem = UnitAddItemById(whichUnit, ItemRealId[newIndex])
			endif
			call SetItemPlayer(TempItem, TempPlayer, false)
			call SetItemUserData(TempItem, 1)
			set result = true
		endif
	endif
	set tempItem = null
	return result
endfunction
function XYO takes unit whichUnit, item whichItem returns boolean
	// 是有信使版本物品(可用) 或 真视宝石物品(禁用)
	if IsItemCourierEditionByIndex(GetItemIndex(whichItem)) or IsItemGemOfTrueSightByIndex(GetDisabledItemIndex(whichItem)) then
		//call BJDebugMsg("我开始操作了你知道吗？")
		return XSO(whichUnit, whichItem)
	endif
	return false
endfunction
