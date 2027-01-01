function RKO takes player p, integer itemData, integer id, real x, real y returns nothing
	local item it = CreateItem(ItemPowerUpId[id], x, y)
	call SetItemPlayer(it, p, false)
	call SetItemUserData(it, itemData)
	set it = null
endfunction
function DisassembleItems takes nothing returns nothing
	local unit u = GetTriggerUnit()
	local item it
	local integer i = 0
	local real x = GetUnitX(u)
	local real y = GetUnitY(u)
	local integer TZE
	local player p
	call DisableTrigger(UnitManipulatItemTrig)
	loop
	exitwhen i > 5
		set it = UnitItemInSlot(u, i)
		set TZE = GetItemIndexEx(it)
		set p = GetItemPlayer(it)
		if TZE == Item_Perseverance then
			call RemoveItem(it)
			call RKO(p, 1, Item_RingOfHealth, x, y)
			call RKO(p, 1, Item_VoidStone, x, y)
		elseif TZE == Item_RingOfBasiliusNormal or TZE == Item_RingOfBasiliusHeroes then
			call RemoveItem(it)
			call RKO(p, 1, Item_RingOfProtection, x, y)
			call RKO(p, 1, Item_SobiMask, x, y)
		elseif TZE == Item_ShivaGuard or TZE == Item_ShivaGuard_CourierEdition then
			call RemoveItem(it)
			call RKO(p, 1, Item_PlateMail, x, y)
			call RKO(p, 1, Item_MysticStaff, x, y)
			call RKO(p, 1, Recipe_ShivaGuard, x, y)
		elseif (TZE) == Item_Mjollnir then
			call RemoveItem(it)
			call RKO(p, 1, Item_Hyperstone, x, y)
			call RKO(p, 1, Item_Maelstrom, x, y)
			call RKO(p, 1, Recipe_Mjollnir, x, y)
		elseif TZE == Item_ArcaneBoots then
			call RemoveItem(it)
			call RKO(p, 1, Item_BootsOfSpeed, x, y)
			call RKO(p, 1, Item_EnergyBooster, x, y)
		elseif TZE == Item_HelmOfTheDominator or TZE == Item_HelmOfTheDominator_CourierEdition then
			call RemoveItem(it)
			call RKO(p, 1, Item_HelmOfIronWill, x, y)
			call RKO(p, 1, Item_MaskOfDeath, x, y)
		elseif TZE == Item_MantaStyleMelee or TZE == Item_MantaStyleRanged then
			call RemoveItem(it)
			call RKO(p, 1, Item_Yasha, x, y)
			call RKO(p, 1, Item_UltimateOrb, x, y)
			call RKO(p, 1, Recipe_MantaStyle, x, y)
		elseif TZE == Item_EtherealBlade then
			call RemoveItem(it)
			call RKO(p, 1, Item_Eaglehorn, x, y)
			call RKO(p, 1, Item_GhostScepter, x, y)
		elseif TZE == Item_SangeAndYasha then
			call RemoveItem(it)
			call RKO(p, 1, Item_Sange, x, y)
			call RKO(p, 1, Item_Yasha, x, y)
		elseif TZE == Item_RingOfAquilaNormal or TZE == Item_RingOfAquilaHeroes then
			call RemoveItem(it)
			call RKO(p, 1, Item_WraithBand, x, y)
			call RKO(p, 1, Item_RingOfBasiliusNormal, x, y)
		elseif TZE == Item_AbyssalBlade then
			call RemoveItem(it)
			call RKO(p, 1, Item_CraniumBasher, x, y)
			call RKO(p, 1, Item_SacredRelic, x, y)
		elseif TZE == Item_SolarCrest then
			call RemoveItem(it)
			call RKO(p, 1, Item_MedallionOfCourage, x, y)
			call RKO(p, 1, Item_TalismanOfEvasion, x, y)
		elseif TZE == Item_GlimmerCape then
			call RemoveItem(it)
			call RKO(p, 1, Item_PlaneswalkerCloak, x, y)
			call RKO(p, 1, Item_ShadowAmulet, x, y)
		elseif TZE == Item_LotusOrb then
			call RemoveItem(it)
			call RKO(p, 1, Recipe_LotusOrb, x, y)
			call RKO(p, 1, Item_Chainmail, x, y)
			call RKO(p, 1, Item_Chainmail, x, y)
			call RKO(p, 1, Item_Perseverance, x, y)
		elseif TZE == Item_HeavenHalberd then
			call RemoveItem(it)
			call RKO(p, 1, Item_Sange, x, y)
			call RKO(p, 1, Item_TalismanOfEvasion, x, y)
		elseif TZE == Item_MoonShard then
			call RemoveItem(it)
			call RKO(p, 1, Item_Hyperstone, x, y)
			call RKO(p, 1, Item_Hyperstone, x, y)
		elseif TZE == Item_PowerTreadsAgility or TZE == Item_PowerTreadsIntelligence or TZE == Item_PowerTreadsStrength then
			call RemoveItem(it)
			call RKO(p, 1, Item_BootsOfSpeed, x, y)
			call RKO(p, 1, Item_GlovesOfHaste, x, y)
			if TZE == Item_PowerTreadsAgility then
				call RKO(p, 1, Item_BootsOfElvenskin, x, y)
			elseif TZE == Item_PowerTreadsStrength then
				call RKO(p, 1, Item_BeltOfGiantStrength, x, y)
			else
				call RKO(p, 1, Item_RobeOfTheMagi, x, y)
			endif
		endif
		set i = i + 1
	endloop
	call EnableTrigger(UnitManipulatItemTrig)
	set u = null
	set it = null
endfunction
function RPO takes nothing returns boolean
	if GetSpellAbilityId()=='A0K5' or GetSpellAbilityId()=='A1RF' then
		call DisassembleItems()
	endif
	return false
endfunction
// 不可出售的物品索引?
function RQO takes integer itemIndex returns boolean
	return itemIndex != Item_DivineRapier_Original and itemIndex != Item_Bloodstone and itemIndex != Item_GemOfTrueSight and itemIndex != Item_AegisOfTheImmortal
endfunction
function RSO takes nothing returns nothing
	if GetTriggerEventId() == EVENT_PLAYER_UNIT_PICKUP_ITEM then
		call SetItemPawnable(GetManipulatedItem(), false)
	else
		call SetItemPawnable(GetManipulatedItem(), true)
	endif
endfunction
function RTO takes nothing returns boolean
	if GetItemType(GetManipulatedItem()) == ITEM_TYPE_PERMANENT and RQO(GetItemIndex(GetManipulatedItem())) and IsUnitCourier(GetTriggerUnit()) then
		call RSO()
	endif
	return false
endfunction
