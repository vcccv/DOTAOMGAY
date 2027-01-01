// 获取装备和丢弃装备
function OnManipulatItem takes nothing returns boolean
	local item whichItem
	local integer eventType
	local unit u = GetTriggerUnit()
	local trigger t
	local integer h
	//local integer scepter_indexid
	//local integer scepter_abilityid
	local integer id
	local item it
	local integer i = GetItemTypeId(GetManipulatedItem())
	local integer itemIndex
	set PlayerItemTotalGoldCostDirty[GetPlayerId(GetOwningPlayer(u))] = true
	set id = GetPlayerId(GetOwningPlayer(u))
	// 非镜像 英雄或者熊灵
	if (IsUnitType(u, UNIT_TYPE_HERO) or IsUnitSpiritBear(u)) and not IsUnitIllusion(u) then
		if GetTriggerEventId() == EVENT_PLAYER_UNIT_PICKUP_ITEM then
			// call ItemSystem_OnPickup(u, GetManipulatedItem())
			if i == ItemRealId[Item_TheButterfly]or i == ItemRealId[Item_TalismanOfEvasion]or i == ItemRealId[Item_MonkeyKingBarActivated]or i == ItemRealId[Item_HeavenHalberd]or i == ItemRealId[Item_SolarCrest] or i == ItemRealId[Item_DivineRapier_Original] then
				if i == ItemRealId[Item_TheButterfly] then
					call EnableAttackEffectByTime(2, 0)
				elseif i == ItemRealId[Item_TalismanOfEvasion] then
					call EnableAttackEffectByTime(6, 0)
				elseif i == ItemRealId[Item_HeavenHalberd] then
					call EnableAttackEffectByTime(3, 0)
				elseif i == ItemRealId[Item_SolarCrest] then
					call EnableAttackEffectByTime(5, 0)
				elseif i == ItemRealId[Item_MonkeyKingBarActivated] or i == ItemRealId[Item_DivineRapier_Original] then
					call EnableAttackEffectByTime(17, 0)
				endif
			endif
			if i == ItemRealId[Item_MaskOfDeath] or i == ItemRealId[Item_MaskOfMadness] or i == ItemRealId[Item_HelmOfTheDominator] or i == ItemRealId[Item_Satanic]  then
				call OOZ()
			endif
			if i == ItemRealId[Item_Javelin] then
				set CDV[id] = CDV[id] + 1
			//elseif i == ItemRealId[Item_KelenDagger] then
				//set KelenDaggerCount = KelenDaggerCount + 1
				//set PlayerKelenDaggerCount[id] = PlayerKelenDaggerCount[id] + 1
				//call ItemKelenDaggerOnPickup(u, it)
			elseif i == ItemRealId[Item_MonkeyKingBarActivated]or i == ItemRealId[Item_MonkeyKingBarDeactivated] then
				call ExecuteFunc("OPO")
			elseif i == ItemRealId[Item_Bloodstone] then
				set CZV = CZV + 1
				set CGV[id] = CGV[id] + 1
			elseif i == ItemRealId[Item_CraniumBasher]or(i) == ItemRealId[Item_AbyssalBlade] then
				set CHV[id] = CHV[id] + 1
				call ExecuteFunc("OPO")
			elseif i == ItemRealId[Item_StygianDesolator] or i == ItemRealId[Item_Nullifier] then
				call OOO()
			//elseif i == ItemRealId[Item_HeartOfTarrasque] then
			//	set HeartOfTarrasqueCount = HeartOfTarrasqueCount + 1
			//	set C7V[id] = C7V[id] + 1
			elseif i == ItemRealId[Item_LinkenSphere] then
				set CWV = CWV + 1
				set CJV[id] = CJV[id] + 1
				call DisableTrigger(UnitManipulatItemTrig)
				set it = CreateItem('I0HM', GetUnitX(u), GetUnitY(u))
				call UnitAddItem(u, it)
				if GetWidgetLife(it) > 0 then
					call RemoveItem(it)
				endif
				set it = null
				call EnableTrigger(UnitManipulatItemTrig)
			elseif i == ItemRealId[Item_SangeAndYasha] then
				set CKV[id] = CKV[id] + 1
			elseif i == ItemRealId[Item_Sange] then
				set CLV[id] = CLV[id] + 1
			elseif i == ItemRealId[Item_HeavenHalberd] then
				set C1V[id] = C1V[id] + 1
			elseif i == ItemRealId[Item_SilverEdge] then
				set C1Z[id] = C1Z[id] + 1
				call OCO()
			//elseif i == ItemRealId[Item_TranquilBoots] then
			//	set TranquilBootsCount = TranquilBootsCount + 1
			//	set C8V[id] = C8V[id] + 1
			elseif i == ItemRealId[Item_OctarineCore] then //玲珑心
				set HasOctarineCore = true
			elseif i == ItemRealId[Item_EchoSabre] then
				call XHYZR()
			elseif i == ItemRealId[Item_QuellingBladeMelee]or i == ItemRealId[Item_QuellingBladeRanged] then
				call X9O()
			elseif i == ItemRealId[Item_DiffusalBladeLevel1Charged] or i == ItemRealId[Item_DiffusalBladeLevel2Charged]or id == ItemRealId[Item_DiffusalBladeLevel1Empty] then
				call OEO()
			elseif i == ItemRealId[Item_EyeOfSkadiMelee]or i == ItemRealId[Item_EyeOfSkadiRanged] then
				call ONO()
			elseif i == ItemRealId[Item_OrbOfVenomMelee]or i == ItemRealId[Item_OrbOfVenomRanged] then
				call OIO()
			elseif i == ItemRealId[Item_Mjollnir]or i == ItemRealId[Item_Maelstrom] then	//漩涡and雷神之锤
				call X7O()
			elseif i == ItemRealId[Item_TheButterfly] then
				if HaveSavedHandle(HY, GetHandleId(u),'AIev') == false then
					call UnitAddPermanentAbility(u,'A431')
					call UnitMakeAbilityPermanent(u, true,'AIev')
				endif
			elseif i == ItemRealId[Item_VladmirOffering] then
				call OFO()
			elseif i == ItemRealId[Item_DragonLance] or i == ItemRealId[Item_HurricanePike] then //拾取魔龙枪
				if not IsUnitSpiritBear(u) then
					//call Item_dragonlance(false)
					if i == ItemRealId[Item_HurricanePike] then
						call RegisterUnitAttackFunc("UYYEQ",-1)
						call RegisterUnitAttackFunc("UYYRQ", 2)
					endif
				endif
			//elseif i == ItemRealId[Item_AetherLens] then
			//	call AetherLensOnPick(u)
			endif
		elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_DROP_ITEM then
			// call ItemSystem_OnDrop(u, GetManipulatedItem())
			if i == ItemRealId[Item_Javelin] then
				set CDV[id] = CDV[id]-1
			//elseif i == ItemRealId[Item_KelenDagger] then
				//set PlayerKelenDaggerCount[id] = PlayerKelenDaggerCount[id]-1
				//set KelenDaggerCount = KelenDaggerCount -1
				//call ItemKelenDaggerOnDrop(u, it)
			//elseif i == ItemRealId[Item_TranquilBoots] then
			//	set C8V[id] = C8V[id]-1
			//	set TranquilBootsCount = TranquilBootsCount -1
			elseif i == ItemRealId[Item_Bloodstone] then
				set CGV[id] = CGV[id]-1
				set CZV = CZV -1
			elseif i == ItemRealId[Item_CraniumBasher]or(i) == ItemRealId[Item_AbyssalBlade] then
				set CHV[id] = CHV[id]-1
				if CHV[id]< 1 or GZX(u, ItemRealId[Item_CraniumBasher], GetManipulatedItem()) == null or GZX(u, ItemRealId[Item_AbyssalBlade], GetManipulatedItem()) == null then
					call UnitRemoveAbility(u,'A174')
				endif
			//elseif i == ItemRealId[Item_HeartOfTarrasque] then
			//	set C7V[id] = C7V[id]-1
			//	set HeartOfTarrasqueCount = HeartOfTarrasqueCount -1
			elseif i == ItemRealId[Item_LinkenSphere]or i == ItemDisabledId[Item_LinkenSphere] then
				set CWV = IMaxBJ(CWV -1, 0)
				set CJV[id] = IMaxBJ(CJV[id]-1, 0)
				call UnitRemoveAbility(u,'B0BI')
			elseif i == ItemRealId[Item_TheButterfly] then
				if GZX(u, ItemRealId[Item_TheButterfly], GetManipulatedItem()) == null then
					call UnitRemoveAbility(u,'A431')
				endif
				// 魔龙枪和飓风长戟
			elseif i == ItemRealId[Item_DragonLance] or i == ItemRealId[Item_HurricanePike]  then 
				if not IsUnitSpiritBear(u) then
					//call Item_dragonlance(true)
				endif
			//elseif i == ItemRealId[Item_AetherLens] then
			//	call AetherLensOnDrop(u)
			endif
		endif
	endif
	if GetTriggerEventId() == EVENT_PLAYER_UNIT_PAWN_ITEM then
		set whichItem = GetSoldItem()
		call SetItemUserData(whichItem,-2)
		call OLO(GetOwningPlayer(u), whichItem)
		set TempItem = whichItem
	elseif GetItemTypeId(GetManipulatedItem())!='I02M' then
		set whichItem = GetManipulatedItem()
		if IsUnitIllusion(u) or GetItemUserData(whichItem)==-2 then
			set whichItem = null
			set u = null
			set t = null
			return false
		endif
		if GetTriggerEventId() == EVENT_PLAYER_UNIT_PICKUP_ITEM then
			set eventType = 1
		else
			set eventType = 2
		endif
		if ((eventType == 1) or(eventType == 2 and H8X(whichItem) == false and GetWidgetLife(whichItem)> 0)) and GetUnitTypeId(u)!='H00J' then
			if ZBX(GetItemTypeId(whichItem)) or ZNX(GetItemTypeId(whichItem)) or GetItemTypeId(whichItem)=='I0HM' then
				set whichItem = null
				set u = null
				set t = null
				return false
			endif
			set t = CreateTrigger()
			set h = GetHandleId(t)
			call TriggerRegisterTimerEvent(t, 0., false)
			call TriggerAddCondition(t, Condition(function ManipulatItemDelayOnExpired))

			// 储存真假眼信息
			set itemIndex = GetItemIndexEx(whichItem)
			if (eventType == 1) and (itemIndex == Item_ObserverWardStackable or itemIndex == Item_SentryWardStackable) then
				//call BJDebugMsg("捡起来之前handle:" + I2S(GetHandleId(whichItem)) + "：GetObserverWardStack" + I2S(GetObserverWardStack(whichItem)) + "GetSentryWardStack(whichItem):" + I2S(GetSentryWardStack(whichItem)))
				call SaveInteger(HY, h, 'O', GetObserverWardStack(whichItem))
				call SaveInteger(HY, h, 'S', GetSentryWardStack(whichItem)  )
			endif

			call SaveUnitHandle(HY, h, 26,(u))
			call SaveInteger(HY, h, 97,(eventType))
			call SaveInteger(HY, h, 93,(itemIndex))
			call SaveItemHandle(HY, h, 0, whichItem)
			if H8X(whichItem) then
				call SaveBoolean(HY, h, 95,(true))
				call SavePlayerHandle(HY, h, 54,(GetItemPlayer(whichItem)))
				call SaveInteger(HY, h, 76,(GetItemCharges(whichItem)))
				call SaveReal(HY, h, 6,((GetItemX(whichItem))* 1.))
				call SaveReal(HY, h, 7,((GetItemY(whichItem))* 1.))
				call SilentRemoveItem(whichItem) // ? 立即删除？
				// call BJDebugMsg("是力量提升物品")
			else
				call SaveBoolean(HY, h, 95,(false))
				call SaveItemHandle(HY, h, 96,(whichItem))
				call SetItemUserData(whichItem, 0)
			endif
		endif
	endif
	set whichItem = null
	set u = null
	set t = null
	return false
endfunction
