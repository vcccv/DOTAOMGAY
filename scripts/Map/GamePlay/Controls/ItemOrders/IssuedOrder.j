function Y9A takes nothing returns nothing
	local timer t = GetExpiredTimer()
	local integer h = GetHandleId(t)
	local unit u = LoadUnitHandle(HY, h, 0)
	if GetUnitX(u) != LoadReal(HY, h, 0) or GetUnitY(u) != LoadReal(HY, h, 1) or IsUnitDeath(u) then
		call PauseTimer(t)
		call DestroyTimer(t)
		call FlushChildHashtable(HY, h)
		call UnitRemoveAbility(u,'A40E')
	else
		call UnitRemoveAbility(u,'A40E')
		call UnitAddPermanentAbility(u,'A40E')
	endif
	set u = null
	set t = null
endfunction
function ZVA takes unit u returns nothing
	local timer t = CreateTimer()
	call TimerStart(t, .2, true, function Y9A)
	call SaveUnitHandle(HY, GetHandleId(t), 0, u)
	call UnitAddPermanentAbility(u,'A40E')
	call SaveReal(HY, GetHandleId(t), 0, GetUnitX(u))
	call SaveReal(HY, GetHandleId(t), 1, GetUnitY(u))
	set t = null
endfunction
function ZEA takes unit u, item it returns nothing
	if GetOrderPointX() == GetItemX(it) and GetOrderPointY() == GetItemY(it) then
		if IsPlayerSentinel(GetOwningPlayer(u)) then
			if RectContainsUnit(SentinelFountainRect, u) then
				call EXStopUnit(u)
				call InterfaceErrorForPlayer(GetOwningPlayer(u), GetObjectName('TX0Y'))
			endif
		else
			if RectContainsUnit(ScourgeFountainRect, u) then
				call EXStopUnit(u)
				call InterfaceErrorForPlayer(GetOwningPlayer(u), GetObjectName('TX0Y'))
			endif
		endif
	endif
endfunction
function UnitIssuedItemOrder takes nothing returns nothing // 发布物品命令
	local unit whichUnit = GetTriggerUnit()
	local unit targetUnit = GetOrderTargetUnit()
	local item it = UnitItemInSlot(whichUnit, GetIssuedOrderId() - 852008)
	local integer id = GetItemIndexEx(it)
	local integer i
	local boolean b
	local player trigPlayer = GetTriggerPlayer()
	if targetUnit == null then
		// 不指向单位的操作
		if id == Item_TownPortalScroll or id == Item_BootsOfTravel or id == Item_BootsOfTravelUpgraded then // tp
			call ZEA(whichUnit, it)
		elseif id == Item_DisabledKelenDagger or id == Item_DisabledLinkenSphere or id == Item_DisabledTranquilBoots or id == Item_DisabledHeartOfTarrasque then // 禁止使用破碎的物品?
			if GetUnitTypeId(whichUnit) !='e00E'then 
				call EXStopUnit(whichUnit)
			endif
		endif
	else	// 指向单位
		if id == Item_AncientTangoOfEssifation or id == Item_BorrowedAncientTangoOfEssifation then
			call SetUnitAbilityLevel(whichUnit,'Aeat', 1)
			call SetUnitAbilityLevel(whichUnit,'A2VG', 1)
			// 如果吃了 真眼或者假眼 技能提升为2级 双倍恢复效果
			if GetUnitTypeId(targetUnit)=='oeye' or GetUnitTypeId(targetUnit)=='o004' then
				if IsUnitEnemy(targetUnit, trigPlayer) then
					call SetUnitAbilityLevel(whichUnit,'Aeat', 2)
					call SetUnitAbilityLevel(whichUnit,'A2VG', 2)
				else
					call EXStopUnit(whichUnit)
					call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX0Z'))
				endif
			else
				if IsUnitEnemy(targetUnit, trigPlayer) then
					call EXStopUnit(whichUnit)
					call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX10'))
				elseif not (IsUnitType(targetUnit, UNIT_TYPE_HERO) or IsUnitSpiritBear(targetUnit)) then
					call EXStopUnit(whichUnit)
					call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX11'))
				else
					set i = 0
					set b = false
					loop
						if UnitItemInSlot(targetUnit, i) == null then
							set b = true
							exitwhen true
						endif
						set i = i + 1
					exitwhen i > 5
					endloop
					if not b then
						call EXStopUnit(whichUnit)
						call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX12'))
					endif
				endif
			endif
		elseif id == Item_QuellingBladeMelee or id == Item_QuellingBladeRanged or id == Item_BattleFury then
			// 拆地雷 真假眼时 射程提高
			if (GetUnitTypeId(targetUnit)=='oeye' or GetUnitTypeId(targetUnit)=='o004' or IsUnitGoblinLandMine(targetUnit)) then
				call SetUnitAbilityLevel(whichUnit,'A1FD', 2)
			else
				call SetUnitAbilityLevel(whichUnit,'A1FD', 1)
			endif
		elseif id == Item_EulScepterOfDivinity then
			// 吹风 不能对魔免敌对单位使用
			if IsUnitEnemy(targetUnit, trigPlayer) and IsUnitMagicImmune(targetUnit) then
				call EXStopUnit(whichUnit)
				call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX13'))
			endif
		elseif id == Item_ForceStaff or id == Item_HurricanePike then
			// 推推 不能对肉山和敌对魔免单位使用
			call SetUnitAbilityLevel(whichUnit,'A3U8', 1)
			if GetOwningPlayer(targetUnit) != trigPlayer then
				if targetUnit == Roshan then
					call EXStopUnit(whichUnit)
					call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX14'))
				elseif IsUnitAlly(whichUnit, GetOwningPlayer(targetUnit)) and LoadBoolean(HY, GetHandleId(GetOwningPlayer(targetUnit)), 139) then
					call EXStopUnit(whichUnit)
					call InterfaceErrorForPlayer(trigPlayer, GetObjectName('n038'))
				elseif IsUnitEnemy(whichUnit, GetOwningPlayer(targetUnit)) then
					if IsUnitMagicImmune(targetUnit) then
						call EXStopUnit(whichUnit)
						call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX13'))
					elseif id == Item_HurricanePike then
						call SetUnitAbilityLevel(whichUnit,'A3U8', 2)
					endif
				endif
			endif
			if R4X(targetUnit) or IsUnitBeetleById(GetUnitTypeId(targetUnit)) then // 不能对守卫单位使用
				if not IsUnitHomingMissileById(GetUnitTypeId(targetUnit)) then // 但可以对追踪导弹使用?
					call EXStopUnit(whichUnit)
					call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX15'))
				endif
			endif
		elseif id == Item_UrnOfShadows then
			// 骨灰 不能对魔免敌对单位使用
			if IsUnitEnemy(targetUnit, trigPlayer) and IsUnitMagicImmune(targetUnit) then
				call EXStopUnit(whichUnit)
				call InterfaceErrorForPlayer(trigPlayer, GetObjectName('n0LR'))
			endif
		elseif id == Item_HandOfMidas then
			// 迈达斯之手
			if IsUnitNecronomicon(targetUnit) then // 不能对死灵书单位使用
				call EXStopUnit(whichUnit)
				call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX19'))
			endif
		elseif id == Item_LinkenSphere then
			// 林肯法球 不能作用于幻象
			if IsUnitIllusion(targetUnit) then
				call EXStopUnit(whichUnit)
				call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX0V'))
			endif
		elseif id == Item_MoonShard then
			if IsUnitIllusion(targetUnit) or not ( IsUnitType(targetUnit, UNIT_TYPE_HERO) or IsUnitSpiritBear( targetUnit ) ) then
				call InterfaceErrorForPlayer( trigPlayer, "不能给目标使用银月之晶")
				call EXStopUnit(whichUnit)
			elseif GetUnitAbilityLevel(targetUnit, MOON_SHARD_CONSUMED_ABILITY_ID) == 1 then
				call InterfaceErrorForPlayer( trigPlayer, "该单位已经有银月之晶了")
				call EXStopUnit(whichUnit)
			endif
		endif

	endif

 	// 放置真假眼
	if id == Item_ObserverWard or id == Item_SentryWard or id == Item_ObserverWardStackable or id == Item_SentryWardStackable then
		if targetUnit != null then
			// 如果目标是英雄 或者不是熊灵
			if (IsUnitType(targetUnit, UNIT_TYPE_HERO) or not IsUnitSpiritBear(targetUnit)) then
				call EXStopUnit(whichUnit)
				call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX16'))
			else
				set i = 0
				set b = false
				loop
					if UnitItemInSlot(targetUnit, i) == null then
						set b = true
					exitwhen true
					endif
					set i = i + 1
				exitwhen i > 5
				endloop
				if b == false then // 格子满了
					call EXStopUnit(whichUnit)
					call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX12'))
				endif
			endif
		else
			if IsTerrainPathable(GetOrderPointX(), GetOrderPointY(), PATHING_TYPE_WALKABILITY) then
				call EXStopUnit(whichUnit)
				call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX17'))
			elseif RectContainsCoords(SentinelFountainRect, GetOrderPointX(), GetOrderPointY()) or RectContainsCoords(ScourgeFountainRect, GetOrderPointX(), GetOrderPointY()) then
				call EXStopUnit(whichUnit)
				call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX18'))
			elseif IsPointInRegion(RoshanAllowedAttackRect, GetOrderPointX(), GetOrderPointY()) then
				call EXStopUnit(whichUnit)
				call InterfaceErrorForPlayer(trigPlayer, GetObjectName('TX17'))
			endif
		endif
	endif

	set trigPlayer = null
	set targetUnit = null
	set whichUnit = null
	set it = null
endfunction
function ZOA takes nothing returns nothing
	local unit u
	local integer h
	local integer id
	// 必须是玩家单位
	if not IsPlayerValid(GetTriggerPlayer()) or IsUnitIllusion(GetTriggerUnit()) then
		return
	endif
	set id = GetIssuedOrderId()
	set u = GetTriggerUnit()
	// 发布物品命令
	if id >=852008 and id <=852013 then
		call UnitIssuedItemOrder()
	elseif id == 852583 then // 末日不能对 非熊灵的远古单位使用
		if GetUnitAbilityLevel(u,'A0A2')> 0 or GetUnitAbilityLevel(u,'A0MU')> 0 then
			call U8I()
		endif
	endif
	set h = GetHandleId(u)
	// ORDER_holdposition
	if id == 851993 then
		if LoadBoolean(HY, h,'ACQR') == false then
			if LoadInteger(HY, h,'ACQR') != 1 then
				call StartTimedUnitFlag(u,'ACQR', .2)
			else
				call StartTimedUnitFlag(u,'ACQR', 0)
				call ZVA(u)
				if IsPlayerScourge(GetOwningPlayer(u)) then
					call SetPlayerAlliance(GetOwningPlayer(u), ScourgePlayers[0], ALLIANCE_HELP_RESPONSE, false)
				else
					call SetPlayerAlliance(GetOwningPlayer(u), SentinelPlayers[0], ALLIANCE_HELP_RESPONSE, false)
				endif
			endif
		endif
	else
		if GetUnitAbilityLevel(u,'A40E')> 0 then
			if IsPlayerScourge(GetOwningPlayer(u)) then
				call SetPlayerAlliance(GetOwningPlayer(u), ScourgePlayers[0], ALLIANCE_HELP_RESPONSE, true)
			else
				call SetPlayerAlliance(GetOwningPlayer(u), SentinelPlayers[0], ALLIANCE_HELP_RESPONSE, true)
			endif
		endif
	endif
	set u = null
endfunction
