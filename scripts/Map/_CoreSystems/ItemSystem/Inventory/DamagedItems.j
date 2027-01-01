// 跳刀 龙心 绿鞋
// 对于死亡竞赛，需要特殊处理，在新的英雄创建时，将所有破碎版本更新。
// forceEnableItem 立即将所有破碎版本更新为正常版本
function UnitUpdateDamagedItems takes unit whichUnit, boolean forceEnableItem returns nothing
	local real heartOfTarrasqueCooldown = 0.
	local real kelenDaggerCooldown		= 0.
	local real tranquilBootsCooldown    = 0.

	local integer    i
	local item       whichItem         
	local integer    itemIndex

	if not IsUnitAlive(whichUnit) then
		return
	endif

	call ItemSystem_EnableItemManipulateMethod(false)
	call DisableStartCooldownTrigger()

	if not forceEnableItem then
		set heartOfTarrasqueCooldown = RMaxBJ(Table[GetHandleId(whichUnit)].real[HEART_OF_TARRASQUE_COOLDOWN_KEY] - GameTimer.GetElapsed(), 0.)
		set kelenDaggerCooldown		 = RMaxBJ(Table[GetHandleId(whichUnit)].real[KELEN_DAGGER_COOLDOWN_KEY] - GameTimer.GetElapsed(), 0.)
		set tranquilBootsCooldown    = RMaxBJ(Table[GetHandleId(whichUnit)].real[TRANQUIL_BOOTS_COOLDOWN_KEY] - GameTimer.GetElapsed(), 0.)
	endif

	set i = 0
	loop
		set whichItem = UnitItemInSlot(whichUnit, i)
		set itemIndex = GetItemIndex(whichItem)

		// 龙心 常态→破损
		if ( itemIndex == Item_HeartOfTarrasque ) and ( heartOfTarrasqueCooldown != 0. ) then
			set TempItem = UnitReplaceItemSimple(whichUnit, whichItem, i, ItemRealId[Item_DisabledHeartOfTarrasque])
			call StartAbilityCooldownAbsoluteEx(MHItem_GetAbility(TempItem, 1), heartOfTarrasqueCooldown)
		elseif ( itemIndex == Item_DisabledHeartOfTarrasque ) and ( heartOfTarrasqueCooldown == 0. ) then
			// 龙心 破损 → 常态
			set TempItem = UnitReplaceItemSimple(whichUnit, whichItem, i, ItemRealId[Item_HeartOfTarrasque])
		endif

		// 跳刀 常态→破损
		if ( itemIndex == Item_KelenDagger ) and ( kelenDaggerCooldown != 0. ) then
			set TempItem = UnitReplaceItemSimple(whichUnit, whichItem, i, ItemRealId[Item_DisabledKelenDagger])
			call StartAbilityCooldownAbsoluteEx(MHItem_GetAbility(TempItem, 1), kelenDaggerCooldown)
		elseif ( itemIndex == Item_DisabledKelenDagger ) and ( kelenDaggerCooldown == 0. )  then
			// 跳刀 破损 → 常态
			set TempItem = UnitReplaceItemSimple(whichUnit, whichItem, i, ItemRealId[Item_KelenDagger])
		endif

		// 绿鞋 常态→破损
		if ( itemIndex == Item_TranquilBoots ) and ( tranquilBootsCooldown != 0. ) then
			set TempItem = UnitReplaceItemSimple(whichUnit, whichItem, i, ItemRealId[Item_DisabledTranquilBoots])
			call StartAbilityCooldownAbsoluteEx(MHItem_GetAbility(TempItem, 1), tranquilBootsCooldown)
		elseif ( itemIndex == Item_DisabledTranquilBoots ) and ( tranquilBootsCooldown == 0. )  then
			// 绿鞋 破损 → 常态
			set TempItem = UnitReplaceItemSimple(whichUnit, whichItem, i, ItemRealId[Item_TranquilBoots])
		endif

		set i = i + 1
	exitwhen i > 5
	endloop
	
	call EnableStartCooldownTrigger()
	call ItemSystem_EnableItemManipulateMethod(true)
endfunction
