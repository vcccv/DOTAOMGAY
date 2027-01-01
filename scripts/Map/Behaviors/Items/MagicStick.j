function SetMagicCharges takes unit whichUnit, integer charges returns nothing
	local integer h = GetHandleId(whichUnit)
	call SaveInteger(HY, h, 750, charges )
endfunction
// 获取魔棒的充能
function GetMagicCharges takes unit whichUnit returns integer
	local integer h = GetHandleId(whichUnit)
	return LoadInteger( HY, h, 750 )
endfunction

function G5E takes nothing returns nothing
	// 通过当前命令Id来得知按了哪个物品 之前那个遍历所有物品太坑爹
	local unit spellUnit = GetTriggerUnit()
	local item it = null
	local integer index = 0
	local integer charges = 0
	local integer iOrder = GetUnitCurrentOrder( spellUnit )
	local integer i = iOrder - 852008 
	set it = UnitItemInSlot(spellUnit, i)
	set index = GetItemIndex(it)
	if index == Item_MagicStick or index == Item_MagicWand then
		set charges = GetItemCharges(it)
		if charges > 0 then
			call SetItemCharges(it, 0)
			call SetMagicCharges(spellUnit, 0)
			//if not CJO then
			//	set CJO = true
			call SetUnitState(spellUnit, UNIT_STATE_MANA, GetUnitState(spellUnit, UNIT_STATE_MANA) + 15 * charges)
			call SetWidgetLife(spellUnit, GetWidgetLife(spellUnit) + 15 * charges)
			call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIre\\AIreTarget.mdl", spellUnit, "origin"))
			//endif
		endif
	endif
	set it = null
	set spellUnit = null

endfunction
function CKO takes integer id returns boolean
	local integer i = 1
	loop
	exitwhen i > EHV
		if id == EGV[i] then
			return false
		endif
		set i = i + 1
	endloop
	return true
endfunction
// 给单位的魔棒充能 按顺序优先 78 45 12
// MagicStick Magic Wand
function MagicStickCharges takes unit whichUnit returns nothing
	local integer i = 0
	local integer c
	local integer id
	local integer maxCharges
	local item it
	loop
		set it = UnitItemInSlot(whichUnit, i)
		set id = GetItemIndex(it)
		if id == Item_MagicStick or id == Item_MagicWand then
			if id == Item_MagicStick then
				set maxCharges = 10
			else
				set maxCharges = 17
			endif
			set c = GetItemCharges(it)
			call SetMagicCharges(whichUnit, IMinBJ(c + 1, maxCharges))
			call SetItemCharges(it, IMinBJ(c + 1, maxCharges))
			call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ReplenishMana\\SpiritTouchTarget.mdl", whichUnit, "chest"))
			set i = 5
		endif
		set i = i + 1
	exitwhen i > 5
	endloop
	set it = null
endfunction
function CMO takes nothing returns nothing
	local group g = AllocationGroup(33)
	local unit spellUnit = GetTriggerUnit()
	local unit firstUnit = null
	local real x = GetUnitX(spellUnit)
	local real y = GetUnitY(spellUnit)
	call GroupEnumUnitsInRange( g, x, y, 1225, null )
	loop
		set firstUnit = FirstOfGroup(g)
	exitwhen firstUnit == null
		call GroupRemoveUnit( g, firstUnit )
		// 英雄单位 敌人 存活 非建筑 非守卫 不是远古 但可以是熊灵 施法者对单位来是说可见的
		if IsUnitVisibleToPlayer( spellUnit, GetOwningPlayer(firstUnit)) and IsUnitType(firstUnit, UNIT_TYPE_HERO) and IsUnitEnemy(spellUnit, GetOwningPlayer(firstUnit)) and IsAliveNotStrucNotWard(firstUnit) and IsNotAncientOrBear(firstUnit) then
			call MagicStickCharges( firstUnit )
		endif
	endloop
	set firstUnit = null
	//call ForGroup(g, function CLO)
	call DeallocateGroup(g)
	set g = null
	set spellUnit = null
endfunction
function CPO takes nothing returns nothing
	local integer id = GetSpellAbilityId()
	// 魔棒充能
	if id != 0 and IsNotItemAbility(id) and CKO(id) and not IsUnitWard(GetTriggerUnit()) and not LNX(id) then
		call CMO()
	endif
endfunction
