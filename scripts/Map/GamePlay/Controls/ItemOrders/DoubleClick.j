function YUA takes unit u, item it, integer JOX returns nothing
	local integer YWA = 1
	local integer YYA = 0
	local integer i = 0
	local item YZA
	local integer SQV = GetItemIndexEx(it)
	local player p
	loop
		if UnitItemInSlot(u, i) == null then
			set YWA = YWA + 1
		endif
		set i = i + 1
	exitwhen i > 5
	endloop
	if SQV == Item_EchoSabre or SQV == Item_Perseverance or SQV == Item_MoonShard or SQV == Item_HeavenHalberd or SQV == Item_RingOfBasiliusNormal or SQV == Item_RingOfBasiliusHeroes or SQV == Item_ArcaneBoots or SQV == Item_HelmOfTheDominator or SQV == Item_HelmOfTheDominator_CourierEdition or SQV == Item_EtherealBlade or SQV == Item_SangeAndYasha or SQV == Item_RingOfAquilaNormal or SQV == Item_RingOfAquilaHeroes or SQV == Item_AbyssalBlade or SQV == Item_GlimmerCape or SQV == Item_SolarCrest or SQV == Item_MaskOfMadness then
		set YYA = 2
	elseif SQV == Item_DragonLance or SQV == Item_ShivaGuard or SQV == Item_PowerTreadsAgility or SQV == Item_PowerTreadsStrength or SQV == Item_PowerTreadsIntelligence or SQV == Item_ShivaGuard_CourierEdition or SQV == Item_Mjollnir or SQV == Item_MantaStyleMelee or SQV == Item_MantaStyleRanged or SQV == Item_PhaseBoots or SQV == Item_VanguardMelee or SQV == Item_VanguardRanged or SQV == Item_PoorManShieldMelee or SQV == Item_PoorManShieldRanged or SQV == Item_TranquilBoots or SQV == Item_RodOfAtos or SQV == Item_BladeMail or SQV == Item_TheButterfly or SQV == Item_MonkeyKingBarActivated then
		set YYA = 3
	elseif SQV == Item_HoodOfDefiance or SQV == Item_BattleFury or SQV == Item_LotusOrb then
		set YYA = 4
	endif
	if YWA >= YYA then
		call DisableTrigger(UnitManipulatItemTrig)
		set p = GetItemPlayer(it)
		call RemoveItem(it)
		if SQV == Item_Perseverance then
			call TDE(u, ItemRealId[Item_RingOfHealth], p, false, 1)
			call TDE(u, ItemRealId[Item_VoidStone], p, false, 1)
		elseif SQV == Item_RingOfBasiliusNormal or SQV == Item_RingOfBasiliusHeroes then
			call TDE(u, ItemRealId[Item_RingOfProtection], p, false, 1)
			call TDE(u, ItemRealId[Item_SobiMask], p, false, 1)
		elseif SQV == Item_EchoSabre then //回音战刃
			call TDE(u, ItemRealId[Item_OblivionStaff], p, false, 1)
			call TDE(u, ItemRealId[Item_OgreAxe], p, false, 1)
		elseif SQV == Item_DragonLance then //魔龙枪
			//call Item_dragonlance(true)
			if ( GetItemOfTypeFromUnit(u, ItemRealId[Item_DragonLance]) == null ) and ( GetItemOfTypeFromUnit(u, ItemRealId[Item_HurricanePike]) == null ) then
				//call MCBZZ(GetOwningPlayer(u), 0, u)
			endif
			call TDE(u, ItemRealId[Item_OgreAxe], p, false, 1)
			call TDE(u, ItemRealId[Item_BootsOfElvenskin], p, false, 1)
			call TDE(u, ItemRealId[Item_BootsOfElvenskin], p, false, 1)
		elseif SQV == Item_ShivaGuard or SQV == Item_ShivaGuard_CourierEdition then
			call TDE(u, ItemRealId[Item_PlateMail], p, false, 1)
			call TDE(u, ItemRealId[Item_MysticStaff], p, false, 1)
			call TDE(u, ItemRealId[Recipe_ShivaGuard], p, false, 1)
		elseif SQV == Item_Mjollnir then
			call TDE(u, ItemRealId[Item_Hyperstone], p, false, 1)
			call TDE(u, ItemRealId[Item_Maelstrom], p, false, 1)
			call TDE(u, ItemRealId[Recipe_Mjollnir], p, false, 1)
		elseif SQV == Item_ArcaneBoots then
			call TDE(u, ItemRealId[Item_BootsOfSpeed], p, false, 1)
			call TDE(u, ItemRealId[Item_EnergyBooster], p, false, 1)
		elseif SQV == Item_TheButterfly then //蝴蝶
			call TDE(u, ItemRealId[Item_Eaglehorn], p, false, 1)
			call TDE(u, ItemRealId[Item_TalismanOfEvasion], p, false, 1)
			call TDE(u, ItemRealId[Item_Quarterstaff], p, false, 1)
		elseif SQV == Item_MonkeyKingBarActivated then //金箍棒
			call TDE(u, ItemRealId[Item_DemonEdge], p, false, 1)
			call TDE(u, ItemRealId[Item_Javelin], p, false, 1)
			call TDE(u, ItemRealId[Item_Javelin], p, false, 1)
		elseif SQV == Item_BladeMail then //刃甲
			call TDE(u, ItemRealId[Item_Broadsword], p, false, 1)
			call TDE(u, ItemRealId[Item_RobeOfTheMagi], p, false, 1)
			call TDE(u, ItemRealId[Item_Chainmail], p, false, 1)
		elseif SQV == Item_RodOfAtos then //阿托斯之棍
			call TDE(u, ItemRealId[Item_VitalityBooster], p, false, 1)
			call TDE(u, ItemRealId[Item_StaffOfWizardry], p, false, 1)
			call TDE(u, ItemRealId[Item_StaffOfWizardry], p, false, 1)
		elseif SQV == Item_TranquilBoots then //绿鞋
			call TDE(u, ItemRealId[Item_RingOfProtection], p, false, 1)
			call TDE(u, ItemRealId[Item_BootsOfSpeed], p, false, 1)
			call TDE(u, ItemRealId[Item_RingOfRegeneration], p, false, 1)
		elseif SQV == Item_HelmOfTheDominator or SQV == Item_HelmOfTheDominator_CourierEdition then
			call TDE(u, ItemRealId[Item_HelmOfIronWill], p, false, 1)
			call TDE(u, ItemRealId[Item_MaskOfDeath], p, false, 1)
		elseif SQV == Item_MantaStyleMelee or SQV == Item_MantaStyleRanged then //分身斧
			call TDE(u, ItemRealId[Item_Yasha], p, false, 1)
			call TDE(u, ItemRealId[Item_UltimateOrb], p, false, 1)
			call TDE(u, ItemRealId[Recipe_MantaStyle], p, false, 1)
		elseif SQV == Item_PoorManShieldMelee or SQV == Item_PoorManShieldRanged then
			call TDE(u, ItemRealId[Item_StoutShieldMelee], p, false, 1)
			call TDE(u, ItemRealId[Item_SlippersOfAgility], p, false, 1)
			call TDE(u, ItemRealId[Item_SlippersOfAgility], p, false, 1)
		elseif SQV == Item_EtherealBlade then
			call TDE(u, ItemRealId[Item_Eaglehorn], p, false, 1)
			call TDE(u, ItemRealId[Item_GhostScepter], p, false, 1)
		elseif SQV == Item_SangeAndYasha then
			call TDE(u, ItemRealId[Item_Sange], p, false, 1)
			call TDE(u, ItemRealId[Item_Yasha], p, false, 1)
		elseif SQV == Item_RingOfAquilaNormal or SQV == Item_RingOfAquilaHeroes then
			call TDE(u, ItemRealId[Item_WraithBand], p, false, 1)
			call TDE(u, ItemRealId[Item_RingOfBasiliusNormal], p, false, 1)
		elseif SQV == Item_AbyssalBlade then
			call TDE(u, ItemRealId[Item_CraniumBasher], p, false, 1)
			call TDE(u, ItemRealId[Item_SacredRelic], p, false, 1)
		elseif SQV == Item_LotusOrb then
			call TDE(u, ItemRealId[Item_Perseverance], p, false, 1)
			call TDE(u, ItemRealId[Item_Chainmail], p, false, 1)
			call TDE(u, ItemRealId[Item_Chainmail], p, false, 1)
			call TDE(u, ItemRealId[Recipe_LotusOrb], p, false, 1)
		elseif SQV == Item_GlimmerCape then
			call TDE(u, ItemRealId[Item_PlaneswalkerCloak], p, false, 1)
			call TDE(u, ItemRealId[Item_ShadowAmulet], p, false, 1)
		elseif SQV == Item_SolarCrest then
			call TDE(u, ItemRealId[Item_TalismanOfEvasion], p, false, 1)
			call TDE(u, ItemRealId[Item_MedallionOfCourage], p, false, 1)
		elseif SQV == Item_HeavenHalberd then
			call TDE(u, ItemRealId[Item_TalismanOfEvasion], p, false, 1)
			call TDE(u, ItemRealId[Item_Sange], p, false, 1)
		elseif SQV == Item_MoonShard then
			call TDE(u, ItemRealId[Item_Hyperstone], p, false, 1)
			call TDE(u, ItemRealId[Item_Hyperstone], p, false, 1)
		elseif SQV == Item_MaskOfMadness then
			call TDE(u, ItemRealId[Item_Quarterstaff], p, false, 1)
			call TDE(u, ItemRealId[Item_MaskOfDeath], p, false, 1)
		elseif SQV == Item_PhaseBoots then
			call TDE(u, ItemRealId[Item_BladesOfAttack], p, false, 1)
			call TDE(u, ItemRealId[Item_BladesOfAttack], p, false, 1)
			call TDE(u, ItemRealId[Item_BootsOfSpeed], p, false, 1)
		elseif SQV == Item_VanguardMelee or SQV == Item_VanguardRanged then
			call TDE(u, ItemRealId[Item_VitalityBooster], p, false, 1)
			call TDE(u, ItemRealId[Item_RingOfHealth], p, false, 1)
			call TDE(u, ItemRealId[Item_StoutShieldRanged], p, false, 1)
		elseif SQV == Item_BattleFury then
			call TDE(u, ItemRealId[Item_Perseverance], p, false, 1)
			call TDE(u, ItemRealId[Item_Broadsword], p, false, 1)
			call TDE(u, ItemRealId[Item_Claymore], p, false, 1)
			call TDE(u, ItemRealId[Item_QuellingBladeRanged], p, false, 1)
		elseif SQV == Item_HoodOfDefiance then
			call TDE(u, ItemRealId[Item_RingOfRegeneration], p, false, 1)
			call TDE(u, ItemRealId[Item_RingOfRegeneration], p, false, 1)
			call TDE(u, ItemRealId[Item_RingOfHealth], p, false, 1)
			call TDE(u, ItemRealId[Item_PlaneswalkerCloak], p, false, 1)
		elseif SQV == Item_PowerTreadsAgility or SQV == Item_PowerTreadsIntelligence or SQV == Item_PowerTreadsStrength then
			call TDE(u, ItemRealId[Item_BootsOfSpeed], p, false, 1)
			call TDE(u, ItemRealId[Item_GlovesOfHaste], p, false, 1)
			if SQV == Item_PowerTreadsAgility then
				call TDE(u, ItemRealId[Item_BootsOfElvenskin], p, false, 1)
			elseif SQV == Item_PowerTreadsStrength then
				call TDE(u, ItemRealId[Item_BeltOfGiantStrength], p, false, 1)
			else
				call TDE(u, ItemRealId[Item_RobeOfTheMagi], p, false, 1)
			endif
		endif
		call EnableTrigger(UnitManipulatItemTrig)
	else
		call InterfaceErrorForPlayer(GetOwningPlayer(u), "没有足够的空间，拆分装备需要至少 " + I2S(YYA) + " 个格子.")
	endif
	set YZA = null
endfunction
function Bke takes item it returns boolean
	local integer id = GetItemIndexEx(it)
	if id == Item_EchoSabre or id == Item_DragonLance or id == Item_Perseverance or id == Item_PowerTreadsAgility or id == Item_PowerTreadsStrength or id == Item_PowerTreadsIntelligence or id == Item_MoonShard or id == Item_RingOfBasiliusNormal or id == Item_RingOfBasiliusHeroes or id == Item_ShivaGuard or id == Item_ShivaGuard_CourierEdition or id == Item_Mjollnir or id == Item_ArcaneBoots or id == Item_HeavenHalberd or id == Item_HelmOfTheDominator or id == Item_HelmOfTheDominator_CourierEdition or id == Item_MantaStyleMelee or id == Item_MantaStyleRanged or id == Item_EtherealBlade or id == Item_SangeAndYasha or id == Item_RingOfAquilaNormal or id == Item_RingOfAquilaHeroes or id == Item_AbyssalBlade or id == Item_LotusOrb or id == Item_GlimmerCape or id == Item_SolarCrest or id == Item_PhaseBoots or id == Item_MaskOfMadness or id == Item_BattleFury or id == Item_VanguardMelee or id == Item_VanguardRanged or id == Item_HoodOfDefiance or id == Item_PoorManShieldMelee or id == Item_PoorManShieldRanged or id == Item_TranquilBoots or id == Item_RodOfAtos or id == Item_BladeMail or id == Item_TheButterfly or id == Item_MonkeyKingBarActivated then
		return true
	endif
	return false
endfunction
function BMe takes nothing returns nothing
	local trigger trg = GetTriggeringTrigger()
	local integer key = GetHandleId(trg)
	local unit u = LoadUnitHandle(HY, key, 0)
	call RemoveSavedHandle( ExtraHT, GetHandleId(u), HTKEY_UNIT_SPLIT_ITEM0_5 + LoadInteger(HY, key, 0) )
	call FlushChildHashtable(HY, key)
	call DestroyTrigger(trg)
	set u = null
	set trg = null
endfunction
// 右键双击物品
function RightDoubleClickItemAction takes unit u, item it, integer Ez returns nothing
	local trigger trg = null
	local integer key
	if not Bke(it) then
		return
	endif
	if HaveSavedHandle( ExtraHT, GetHandleId(u), HTKEY_UNIT_SPLIT_ITEM0_5 + Ez ) then
		set trg = LoadTriggerHandle(ExtraHT, GetHandleId(u), HTKEY_UNIT_SPLIT_ITEM0_5 + Ez)
		set key = GetHandleId(trg)
		if Ez == LoadInteger(HY, key, 0) and it == LoadItemHandle(HY, key, 1) then
			call FlushChildHashtable(HY, key)
			call DestroyTrigger(trg)
			call RemoveSavedHandle(ExtraHT, GetHandleId(u), HTKEY_UNIT_SPLIT_ITEM0_5 + Ez)
			call YUA(u , it , Ez)
		endif
	else
		set trg = CreateTrigger()
		set key = GetHandleId(trg)
		call SaveUnitHandle(HY, key, 0, u)
		call SaveItemHandle(HY, key, 1, it)
		call SaveInteger(HY, key, 0, Ez)
		call SaveTriggerHandle(ExtraHT, GetHandleId(u), HTKEY_UNIT_SPLIT_ITEM0_5 + Ez,  trg)
		call TriggerRegisterTimerEvent(trg, 1, false)
		call TriggerAddCondition(trg, Condition(function BMe))
	endif
	set trg = null
endfunction
function RightDoubleClickItemCondition takes nothing returns nothing
	local integer id = GetIssuedOrderId()
	if id >= 852002 and id <= 852007 then
		if GetOrderTargetItem() == UnitItemInSlot(GetTriggerUnit(), id -852002) then
			call RightDoubleClickItemAction(GetTriggerUnit(), GetOrderTargetItem(), id -852002)
		endif
	endif
endfunction
function CreateRightDoubleClickItemTrigger takes nothing returns nothing
	local trigger t = CreateTrigger()
	call TriggerRegisterUserUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER)
	call TriggerAddCondition(t, Condition(function RightDoubleClickItemCondition))
	set t = null
endfunction
