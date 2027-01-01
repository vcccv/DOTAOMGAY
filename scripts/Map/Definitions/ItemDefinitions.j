
// 需求黑市的卷轴合成物品 卷轴是BTNSnazzyScroll 即不能双击快速合成
// 不需求黑市的卷轴合成物品 卷轴是BTNSnazzyScrollPurple
library ItemDefinitions requires ItemSystem, ItemStatus

    // 用于检查物品是否价格正确
    static if DEBUG_MODE then
        function ItemDefinttions_Debug takes nothing returns nothing
            local integer i 
            local integer sellDummyId
            local integer realId
            local integer sellCost
            local integer realCost

            set i = 1
            loop
                exitwhen i > MaxItemCount
                
                set sellDummyId = ItemSellDummyId[i]
                set realId      = ItemRealId[i]
                if sellDummyId != 0 and realId != 0 then
                    set sellCost = GetUnitGoldCostById(sellDummyId)
                    if MHItem_GetDefDataInt(realId, ITEM_DEF_DATA_USES) == 0 then
                        set realCost = GetItemGoldCostById(realId)
                    else
                        set realCost = GetItemGoldCostById(realId) / MHItem_GetDefDataInt(realId, ITEM_DEF_DATA_USES) * GetPerishableItemChargesByIndex(i)
                    endif
                    // 售卖马甲价格 == 实际物品价格
                    call ThrowError(RAbsBJ(sellCost - realCost) > 1, /*
                    */ "ItemSystem", "RegisterItem", GetObjectName(realId) + ">" + Id2String(realId), i, /*
                    */ "出售价格和买入价格不符，买入价格为:" + I2S(sellCost) + " 物品价格为：" + I2S(realCost))
                endif

                set i = i + 1
            endloop
          
        endfunction
    endif

    function ItemDefinitions_Init takes nothing returns nothing
        local string s = ""
        call RegisterItem('I0FF', 'I0FG', 0, 0)

        set Item_BootsOfSpeed = RegisterItem('I02Q', 'I02O', 'h011', 'I00A')
        set Item_GlovesOfHaste = RegisterItem('I02S', 'I02P', 'h012', 'I0CA')
        set Item_BootsOfElvenskin = RegisterItem('I02N', 'I02R', 'h013', 'I0CS')
        set Item_CircletOfNobility = RegisterItem('I02X', 'I02Y', 'h015', 'I0D4')
        set Item_BeltOfGiantStrength = RegisterItem('I02Z', 'I043', 'h016', 'I0CV')
        set Item_BladeOfAlacrity = RegisterItem('I030', 'I044', 'h017', 'I0D2')
        set Item_BladesOfAttack = RegisterItem('I031', 'I045', 'h018', 'I0D5')
        set Item_Broadsword = RegisterItem('I032', 'I046', 'h019', 'I0CZ')
        set Item_Chainmail = RegisterItem('I033', 'I047', 'h01A', 'I0D7')
        set Item_Claymore = RegisterItem('I034', 'I048', 'h01B', 'I0CX')
        set Item_DemonEdge = RegisterItem('I035', 'I049', 'h01C', 'I0CI')
        set Item_Eaglehorn = RegisterItem('I036', 'I04A', 'h01D', 'I0CH')
        set Item_EnergyBooster = RegisterItem('I037', 'I04B', 'h01E', 'I0CR')
        set Item_GauntletsOfStrength = RegisterItem('I038', 'I04C', 'h01F', 'I0CJ')

        // 宝石
        set Item_GemOfTrueSight                = RegisterItem('I039', 'I04D', 'h01G', 'I0DG')
        set Item_GemOfTrueSight_CourierEdition = RegisterItem('I0MS', 'I0MR', 0, 'I0MT')

        set Item_HelmOfIronWill = RegisterItem('I03B', 'I04E', 'h01H', 'I0DA')
        set Item_Hyperstone = RegisterItem('I03C', 'I04F', 'h01I', 'I0CQ')
        set Item_IronwoodBranch = RegisterItem('I03D', 'I04G', 'h01J', 'I0CU')

        // 跳刀
        set Item_KelenDagger = RegisterItem('I03E', 'I04H', 'h01K', 'I0C7')
        set Item_DisabledKelenDagger = RegisterItem('I03E', 'I04I', 'h01K', 'I0DH')
        call RegisterItemMethodSimple(Item_KelenDagger, "ItemKelenDaggerOnPickup", "ItemKelenDaggerOnDrop")
        call RegisterItemMethodSimple(Item_DisabledKelenDagger, "ItemKelenDaggerOnPickup", "ItemKelenDaggerOnDrop")

        set Item_MantleOfIntelligence = RegisterItem('I03F', 'I04J', 'h01L', 'I0CM')
        set Item_MaskOfDeath = RegisterItem('I03G', 'I04K', 'h01M', 'I0CD')
        set Item_MesserschmidtReaver = RegisterItem('I03H', 'I04L', 'h01N', 'I0CG')
        set Item_MithrilHammer = RegisterItem('I03I', 'I04M', 'h01O', 'I0D0')
        set Item_MysticStaff = RegisterItem('I03J', 'I04N', 'h01P', 'I0CN')
        set Item_OgreAxe = RegisterItem('I03K', 'I04O', 'h01Q', 'I0D8')
        set Item_PlaneswalkerCloak = RegisterItem('I03L', 'I04P', 'h01R', 'I0CE')
        set Item_PlateMail = RegisterItem('I03M', 'I04Q', 'h01S', 'I0DB')
        set Item_PointBooster = RegisterItem('I03N', 'I04R', 'h01T', 'I0CL')
        set Item_Quarterstaff = RegisterItem('I03P', 'I04S', 'h01U', 'I0CY')
        set Item_RingOfHealth = RegisterItem('I03Q', 'I04T', 'h01V', 'I0DI')
        set Item_RingOfProtection = RegisterItem('I03R', 'I04U', 'h01W', 'I0CW')
        set Item_RingOfRegeneration = RegisterItem('I03S', 'I04V', 'h01X', 'I0DJ')
        set Item_RobeOfTheMagi = RegisterItem('I03T', 'I04W', 'h01Y', 'I0CP')
        set Item_SacredRelic = RegisterItem('I03U', 'I04X', 'h01Z', 'I0CC')
        set Item_SlippersOfAgility = RegisterItem('I03V', 'I04Y', 'h020', 'I0C5')
        set Item_SobiMask = RegisterItem('I03W', 'I04Z', 'h021', 'I0DK')
        set Item_StaffOfWizardry = RegisterItem('I03X', 'I050', 'h022', 'I0D1')
        set Item_StoutShieldMelee = RegisterItem('I03A', 'I051', 'h023', 'I0D9')
        set Item_StoutShieldRanged = RegisterItem('I0KB', 'I0KA', 0, 'I0KC')
        set Item_UltimateOrb = RegisterItem('I03Y', 'I052', 'h024', 'I0C9')
        set Item_VitalityBooster = RegisterItem('I03Z', 'I053', 'h025', 'I0CK')
        set Item_VoidStone = RegisterItem('I040', 'I054', 'h026', 'I0DL')
        set Item_Javelin = RegisterItem('I041', 'I055', 'h027', 'I0D6')

        set Item_EmptyBottleStore           = RegisterItem('I00L', 'I0AV', 'h02B', 0)
        set Item_EmptyBottle                = RegisterItem('I05E', 'I0AM', 0, 'I0DN')
        set Item_MagicalBottleCharges1      = RegisterItem('I0AU', 'I0AN', 0, 'I0DO')
        set Item_MagicalBottleCharges2      = RegisterItem('I0AS', 'I0AO', 0, 'I0DP')
        set Item_MagicalBottleCharges3      = RegisterItem('I0AT', 'I0AP', 0, 'I0DQ')
        set Item_MagicalBottle_Illusion     = RegisterItem('I0GW', 'I0GY', 0, 'I0H3')
        set Item_MagicalBottle_Regeneration = RegisterItem('I0H2', 'I0GX', 0, 'I0DR')
        set Item_MagicalBottle_Haste        = RegisterItem('I0GV', 'I0H1', 0, 'I0H4')
        set Item_MagicalBottle_Bounty       = RegisterItem('I0Q8', 'I0Q7', 0, 'I0Q9')
        set Item_MagicalBottle_DoubleDamage = RegisterItem('I0AR', 'I0H0', 0, 'I0H6')
        set Item_MagicalBottle_Invisibility = RegisterItem('I0AQ', 'I0GZ', 0, 'I0H5')
        
        set Item_MagicStick = RegisterItem('I0GD', 'I0GC', 'h074', 'I0GE')
        set Item_MagicWand = RegisterItem('I0HC', 'I0HB', 0, 'I0HA')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h07S', 0), Item_MagicWand)
        set Item_QuellingBladeMelee = RegisterItem('I0HT', 'I0HR', 'h07W', 'I0HV')
        set Item_QuellingBladeRanged = RegisterItem('I0HU', 'I0HP', 0, 'I0HW')
        set Item_TalismanOfEvasion = RegisterItem('I0J7', 'I0J6', 'h083', 'I0J8')
        set Item_GhostScepter = RegisterItem('I0JJ', 'I0JI', 'h087', 'I0JK')
        set Item_OrbOfVenomMelee = RegisterItem('I0MA', 'I0M9', 'h0CM', 'I0MB')
        set Item_OrbOfVenomRanged = RegisterItem('I0MD', 'I0ME', 0, 'I0MC')
        set Item_AncientTangoOfEssifation = RegisterItem('I057', 'I05C', 'h02A', 'ITGB')
        set Item_CrimsonGuard = RegisterItem('I0QI', 'I0QH', 0, 'I0QJ')
        set Recipe_CrimsonGuard = RegisterItem('I0QL', 'I0QK', 'ho02', 'I0QM')
        set Item_BorrowedAncientTangoOfEssifation = RegisterItem('INTD', 'INTG', 0, 0)
        // Item_ClarityPotion 小净化
        set Item_ClarityPotion = RegisterItem('I042', 'I05D', 'h028', 'INCP')
        set Item_GhostPotion = RegisterItem('I0HO', 'I0HN', 'h07V', 0)

        set Item_HealingSalve  = RegisterItem('I056', 'I05F', 'h029', 'INHS')
        call ResgiterAbilityMethodSimple('B02Z', "HealingSalveBuffOnAdd" , "HealingSalveBuffOnRemove" )
        call ResgiterAbilityMethodSimple('BIrm', "ClarityPotionBuffOnAdd", "ClarityPotionBuffOnRemove")
        call ResgiterAbilityMethodSimple('B04A', "BottleRegenBuffOnAdd"  , "BottleRegenBuffOnRemove"  )
        call ResgiterAbilityMethodSimple('B01S', "RuneRegenerationBuffOnAdd"  , "RuneRegenerationBuffOnRemove"  )
        call ResgiterAbilityMethodSimple('B0CG', "UrnOfShadowsBuffOnAdd"  , "UrnOfShadowsBuffOnRemove"  )
        

        // call RegisterAbilityAddMethod('B02Z', "RegenConsumableBuffOnAdd")
        // call RegisterAbilityAddMethod('B04A', "RegenConsumableBuffOnAdd")

        // Item_TownPortalScroll
        set Item_TownPortalScroll = RegisterItem('I05A', 'I05I', 'h02E', 0)
        call RegisterItemPuckupMethodByIndex(Item_TownPortalScroll, "ItemTownPortalScrollOnPickup")
        
        set Item_AnimalCourier = RegisterItem('I05B', 'I05J', 'h02F', 0)
        // Item_Cheese
        set Item_Cheese = RegisterItem('I0B0', 'I0B1', 0, 0)
        set Item_Cheese_Roshan = RegisterItem('I0TC', 'I0TD', 0, 0)
        set Item_DustOfAppearance = RegisterItem('I0GI', 'I0GH', 'h076', 0)
        // Item_WandOfIllusions
        set Item_WandOfIllusions = RegisterItem('I0KT', 'I0KS', 'h0B9', 0)

        set Item_SmokeOfDeceit = RegisterItem('I0NF', 'I0NG', 'h0D3', 0)
        // 诡计之雾无视真视效果
        call ResgiterAbilityMethodSimple('A20L', "SmokeOfDeceitBuffOnAdd", "SmokeOfDeceitBuffOnRemove")
        
        set Item_Perseverance = RegisterItem('I061', 'I062', 0, 'I01J')
        set Item_HeaddressOfRejuvenation = RegisterItem('I064', 'I063', 0, 'I01K')
        set Item_NathrezimBuckler = RegisterItem('I065', 'I066', 0, 'I01L')
        set Item_RingOfBasiliusNormal = RegisterItem('I068', 'I067', 0, 'I01M')
        set Item_RingOfBasiliusHeroes = RegisterItem('I069', 'I06A', 0, 'I0C6')

        set Item_BootsOfTravel = RegisterItem('I06C', 'I06B', 0, 'I01P')
        call RegisterItemMethodSimple(Item_BootsOfTravel, "ItemBootsOfTravelOnPickup", "ItemBootsOfTravelOnDrop")
        set Item_PowerTreadsAgility = RegisterItem('I03O', 'I02T', 0, 'I01R')
        set Item_PowerTreadsStrength = RegisterItem('I02U', 'I05Y', 0, 'I01Q')
        set Item_PowerTreadsIntelligence = RegisterItem('I060', 'I05Z', 0, 'I01S')

        set Item_HandOfMidas                = RegisterItem('I06E', 'I06D', 0, 'I01T')
        set Item_HandOfMidas_CourierEdition = RegisterItem('I0NO', 'I0NN', 0, 'I0NP')
        set Item_OblivionStaff = RegisterItem('I06G', 'I06F', 0, 'I01U')
        set Item_Bracer = RegisterItem('I06I', 'I06H', 0, 'I01V')
        set Item_WraithBand = RegisterItem('I06K', 'I06J', 0, 'I01W')
        set Item_NullTalisman = RegisterItem('I06M', 'I06L', 0, 'I01X')
        set Item_Yasha = RegisterItem('I08F', 'I08G', 0, 'I01Y')
        set Item_Sange = RegisterItem('I08I', 'I08H', 0, 'I01Z')
        set Item_CraniumBasher = RegisterItem('I08J', 'I08K', 0, 'I020')
        set Item_BladeMail = RegisterItem('I08N', 'I08O', 0, 'I021')
        set Item_Maelstrom = RegisterItem('I08Q', 'I08P', 0, 'I022')

        set Item_DiffusalBladeLevel1Charged = RegisterItem('I08S', 'I08R', 0, 'I023')
        set Item_DiffusalBladeLevel2Charged = RegisterItem('I0JB', 'I0J9', 0, 'I0JD')
        
        set Item_DiffusalBladeLevel1Empty = RegisterItem('I0EW', 'I0EV', 0, 'I0EX')
        set Item_DiffusalBladeLevel2Empty = RegisterItem('I0JC', 'I0JA', 0, 'I0JE')

        set Item_HelmOfTheDominator = RegisterItem('I08U', 'I08T', 0, 'I024')
        set Item_HelmOfTheDominator_CourierEdition = RegisterItem('I08W', 'I08V', 0, 'I0CO')
        set Item_MaskOfMadness = RegisterItem('I08X', 'I08Y', 0, 'I025')
        set Item_EulScepterOfDivinity = RegisterItem('I090', 'I08Z', 0, 'I026')
        set Item_SoulBooster = RegisterItem('I092', 'I091', 0, 'I027')
        set Item_Mekansm = RegisterItem('I094', 'I093', 0, 'I028')
        set Item_SangeAndYasha = RegisterItem('I096', 'I095', 0, 'I029')
        set Item_StygianDesolator = RegisterItem('I098', 'I097', 0, 'I02A')
        set Item_BattleFury = RegisterItem('I09A', 'I099', 0, 'I02B')
        set Item_Crystalys = RegisterItem('I09B', 'I09C', 0, 'I02C')
        // BKB 6 种
        set Item_BlackKingBar10 = RegisterItem('I0G2', 'I0FZ', 0, 'I0G8') // 10
        set Item_BlackKingBar9 = RegisterItem('I0G6', 'I0G0', 0, 'I0G9') // 9
        set Item_BlackKingBar8 = RegisterItem('I09E', 'I0FY', 0, 'I0G7') // 8
        set Item_BlackKingBar7 = RegisterItem('I0G5', 'I0FS', 0, 'I02D') // 7
        set Item_BlackKingBar6 = RegisterItem('I0G3', 'I09D', 0, 'I0GB') // 6
        set Item_BlackKingBar5 = RegisterItem('I0G4', 'I0G1', 0, 'I0GA') // 5

        set Item_AegisOfTheImmortal = RegisterItem('I0AX', 'I0AW', 0, 0)
        set Item_AegisOfTheImmortal_Roshan = RegisterItem('I0TE', 'I0TF', 0, 0)
        set Item_MantaStyleMelee = RegisterItem('I09G', 'I09F', 0, 'I02E')	// 近战分身斧
        set Item_MantaStyleRanged = RegisterItem('I0MV', 'I0MU', 0, 'I0MW')	// 远程分身斧
        set Item_LotharEdge = RegisterItem('I09I', 'I09H', 0, 'I02F')
        set Item_DagonLevel1 = RegisterItem('I09K', 'I09M', 0, 'I01G') // 1
        set Item_DagonLevel2 = RegisterItem('I09J', 'I09P', 0, 'I02G') // 2
        set Item_DagonLevel3 = RegisterItem('I09Q', 'I09N', 0, 'I0DC') // 3
        set Item_DagonLevel4 = RegisterItem('I09S', 'I09O', 0, 'I0DD') // 4
        set Item_DagonLevel5 = RegisterItem('I09R', 'I09L', 0, 'I0D3') // 5级大根
        set Item_NecronomiconLevel1 = RegisterItem('I09U', 'I09T', 0, 'I02H')
        set Item_NecronomiconLevel2 = RegisterItem('I09V', 'I09X', 0, 'I02I')
        set Item_NecronomiconLevel3 = RegisterItem('I09W', 'I09Y', 0, 'I02J')
        set Item_LinkenSphere = RegisterItem('I0A0', 'I09Z', 0, 'I0BO')
        set Item_DisabledLinkenSphere = RegisterItem('I0HK', 'I0HJ', 0, 'I0HL')

        // 自己的圣剑 Item_DivineRapier_Original
        set Item_DivineRapier_Original = RegisterItem('I0A2', 'I0A1', 0, 'I0BP')
        // 被人捡过的圣剑 Item_DivineRapier_Free
        set Item_DivineRapier_Free = RegisterItem('I0LI', 'I0LJ', 0, 'I0LK')

        set Item_BurizaDoKyanon = RegisterItem('I0A4', 'I0A3', 0, 'I0BQ')
        set Item_MonkeyKingBarActivated = RegisterItem('I0A6', 'I0A5', 0, 'I0BR')
        set Item_MonkeyKingBarDeactivated = RegisterItem('I0K8', 'I0K7', 0, 'I0K9')
        set Item_RadianceActivated = RegisterItem('I0A7', 'I0A8', 0, 'I0BS')
        set Item_RadianceDeactivated = RegisterItem('I0KQ', 'I0KP', 0, 'I0KR')

        // 龙心
        set Item_HeartOfTarrasque = RegisterItem('I0AA', 'I0A9', 0, 'I0BT')
        set Item_DisabledHeartOfTarrasque = RegisterItem('I0AA', 'I0KL', 0, 'I0KM')
        call RegisterItemMethodSimple(Item_HeartOfTarrasque, "ItemHeartOfTarrasqueOnPickup", "ItemHeartOfTarrasqueOnDrop")
        call RegisterItemMethodSimple(Item_DisabledHeartOfTarrasque, "ItemHeartOfTarrasqueOnPickup", "ItemHeartOfTarrasqueOnDrop")
        
        set Item_Satanic = RegisterItem('I0AC', 'I0AB', 0, 'I0BU')
        set Item_EyeOfSkadiMelee = RegisterItem('I0AD', 'I0AE', 0, 'I0BV')
        set Item_EyeOfSkadiRanged = RegisterItem('I0AG', 'I0AF', 0, 'I0CT')
        set Item_TheButterfly = RegisterItem('I0AH', 'I0AI', 0, 'I0BW')
        
        // 基础 Item_AghanimScepterBasic
        set Item_AghanimScepterBasic = RegisterItem('I0B8', 'I0AY', 0, 'I00B')
        // 通用的 Item_AghanimScepter
        set Item_AghanimScepter = RegisterItem('I0QT', 'I0QS', 0, 'I0QU')
        call RegisterItemMethodSimple(Item_AghanimScepter, "ItemAghanimScepterOnPickup", "ItemAghanimScepterOnDrop")
        // 炼金的 Item_AghanimScepterGiftable
        set Item_AghanimScepterGiftable = RegisterItem('I0QT', 'I0TB', 0, 'I0QU')
        call RegisterItemMethodSimple(Item_AghanimScepterGiftable, "ItemAghanimScepterOnPickup", "ItemAghanimScepterOnDrop")

        // FastCombine_AghanimScepterBasic
        set FastCombine_AghanimScepterBasic = RegisterItem(0, 0, 'h03K', 0)
        call SaveInteger(HY, 'ITDB', FastCombine_AghanimScepterBasic, Item_AghanimScepterBasic)
        
        //  set Recipe_AetherLens = RegisterItem('I0V3', 'I0V4', 'n12W', 'I0V5')

        // Recipe_AghanimBlessing
        set Recipe_AghanimBlessing = RegisterItem('I0VD', 'I0VE', 'h0EQ', 'I0VF')
        // 阿哈利姆 Item_AghanimBlessing
        set Item_AghanimBlessing   = RegisterItem('I0V6', 'I0V7', 0, 'I0V8')
        call RegisterItemPuckupMethodByIndex(Item_AghanimBlessing, "ItemAghanimBlessingOnPickup")
  
        set Item_RefresherOrb = RegisterItem('I0AK', 'I0AJ', 0, 'I0BX')
        set Item_GuinsooScytheOfVyse = RegisterItem('I07K', 'I0AL', 0, 'I0BY')
        set Item_VanguardMelee = RegisterItem('I0BB', 'I0BA', 0, 'I0BZ')
        set Item_VanguardRanged = RegisterItem('I0LE', 'I0LC', 0, 'I0LD')
        set Item_ArcaneRing = RegisterItem('I0BC', 'I0BD', 0, 'I00C')
        set Item_Mjollnir = RegisterItem('I0BF', 'I0BE', 0, 'I0C0')
        // Item_FlyingCourier
        set Item_FlyingCourier = RegisterItem('I014', 'I01D', 0, 0)
        set Item_VladmirOffering = RegisterItem('I0BH', 'I0BG', 0, 'I0C1')
        set Item_AssaultCuirass = RegisterItem('I0BI', 'I0BJ', 0, 'I0C2')
        // Item_Bloodstone
        set Item_Bloodstone = RegisterItem('I0BL', 'I0BK', 0, 'I0C3')
        set Item_HoodOfDefiance = RegisterItem('I0BN', 'I0BM', 0, 'I0C4')

        set Item_ArmletOfMordiggianActivated                  = RegisterItem('I00S', 'I00M', 0, 'I01C')
        set Item_ArmletOfMordiggianDeactivated                = RegisterItem('I00T', 'I00Q', 0, 'I01E')
        set Item_ArmletOfMordiggianActivated_CourierEdition   = RegisterItem('I00V', 'I00N', 0, 'I01F')
        set Item_ArmletOfMordiggianDeactivated_CourierEdition = RegisterItem('I00W', 'I00R', 0, 'I0DE')
        set Item_ShivaGuard                = RegisterItem('I00X', 'I00Z', 0, 'I0CF')
        set Item_ShivaGuard_CourierEdition = RegisterItem('I00Y', 'I010', 0, 'I0DF')
        set Item_OrchidMalevolence = RegisterItem('I013', 'I012', 0, 'I0CB')
        set Item_PhaseBoots = RegisterItem('I0GK', 'I0GJ', 0, 'I0GL')
        set Item_ForceStaff = RegisterItem('I0HG', 'I0HI', 0, 'I0HH')
        set Item_KhadgarPipeOfInsight = RegisterItem('I0I0', 'I0K6', 0, 'I0I2')
        set Item_PoorManShieldMelee = RegisterItem('I0JG', 'I0JF', 0, 'I0JH')
        set Item_PoorManShieldRanged = RegisterItem('I0KD', 'I0KF', 0, 'I0KE')
        // Item_UrnOfShadows
        set Item_UrnOfShadows = RegisterItem('I0KX', 'I0KY', 0, 'I0KZ')
        set Item_UrnOfShadowsEmpty = RegisterItem('I0LG', 'I0LF', 0, 'I0LH')
        set Item_SoulRing = RegisterItem('I0LP', 'I0LL', 0, 'I0LQ')
        set Item_EtherealBlade = RegisterItem('I0LR', 'I0LT', 0, 'I0LS')
        set Item_ArcaneBoots = RegisterItem('I0MJ', 'I0MI', 0, 'I0MK')
        set Item_MedallionOfCourage = RegisterItem('I0N1', 'I0N0', 0, 'I0N2')
        set Item_AncientJanggoOfEnduranceCharged = RegisterItem('I0ND', 'I0NE', 0, 'I0NC')
        set Item_AncientJanggoOfEnduranceEmpty = RegisterItem('I0NL', 'I0NK', 0, 'I0NM')
        set Item_VeilOfDiscord = RegisterItem('I0O2', 'I0O3', 0, 'I0O4')
        // Item_BladeOfTheReaper
        set Item_BladeOfTheReaper = RegisterItem('I0OC', 'I0OE', 0, 'I0OD')

        // 绿鞋
        set Item_TranquilBoots = RegisterItem('I0OF', 'I0OG', 0, 'I0OH')
        set Item_DisabledTranquilBoots = RegisterItem('I0OJ', 'I0OI', 0, 'I0OK')
        call RegisterItemMethodSimple(Item_TranquilBoots, "ItemTranquilBootsOnPickup", "ItemTranquilBootsOnDrop")
        call RegisterItemMethodSimple(Item_DisabledTranquilBoots, "ItemTranquilBootsOnPickup", "ItemTranquilBootsOnDrop")

        set Item_RodOfAtos = RegisterItem('I0OM', 'I0OL', 0, 'I0ON')
        set Item_MoonShard = RegisterItem('I0SI', 'I0SJ', 0, 'I0SK')
        set Item_OctarineCore = RegisterItem('I0SU', 'I0SV', 0, 'I0SW')
        call RegisterItemMethodSimple(Item_OctarineCore, "ItemOctarineCoreOnPickup", "ItemOctarineCoreOnDrop")
        
        set Item_SilverEdge = RegisterItem('I0SL', 'I0SM', 0, 'I0SN')
        set Item_SolarCrest = RegisterItem('I0SR', 'I0SS', 0, 'I0ST')
        set Item_LotusOrb = RegisterItem('I0T5', 'I0T6', 0, 'I0T7')
        set Item_EnchantedMango = RegisterItem('I0S6', 'I0S7', 'n12A', 'I0S8')
        set Item_GuardianGreaves = RegisterItem('I0SC', 'I0SD', 0, 'I0SE')
        set Item_GlimmerCape = RegisterItem('I0S9', 'I0SA', 0, 'I0SB')
        // Item_BootsOfTravelUpgraded
        set Item_BootsOfTravelUpgraded = RegisterItem('I0SZ', 'I0T0', 0, 'I0T1')
        call RegisterItemMethodSimple(Item_BootsOfTravelUpgraded, "ItemBootsOfTravelUpgradedOnPickup", "ItemBootsOfTravelUpgradedOnDrop")
        set Item_ShadowAmulet = RegisterItem('I0P9', 'I0PB', 'h0EI', 'I0PA')
        set Item_HeavenHalberd = RegisterItem('I0OU', 'I0OV', 0, 'I0OW')
        set Item_AbyssalBlade = RegisterItem('I0OY', 'I0OX', 0, 'I0OZ')
        set Item_RingOfAquilaNormal = RegisterItem('I0P0', 'I0P1', 0, 'I0P2')
        set Item_RingOfAquilaHeroes = RegisterItem('I0P3', 'I0P4', 0, 'I0P5')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h02G', 0), Item_Perseverance)
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h086', 0), Item_PoorManShieldMelee)
        set s = "ReplaceableTextures\\CommandButtons\\BTNSnazzyScroll.blp"
        set FastCombine_MoonShard = RegisterItem(0, 0, 'h0DY', 0)
        set Recipe_LotusOrb = RegisterItem('I0T2', 'I0T3', 'n12H', 'I0T4')
        set Recipe_SilverEdge = RegisterItem('I0SO', 'I0SP', 'n12D', 'I0SQ')
        set Recipe_GuardianGreaves = RegisterItem('I0SF', 'I0SG', 'n12C', 'I0SH')
        set Recipe_HeaddressOfRejuvenation = RegisterItem('I05L', 'I05R', 'h02H', 'I0DS')
        set Recipe_NathrezimBuckler = RegisterItem('I05M', 'I05S', 'h02I', 'I0DT')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h02J', 0), Item_RingOfBasiliusHeroes)
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h014', 0), Item_PowerTreadsAgility)
        set Recipe_BootsOfTravel = RegisterItem('I05O', 'I05T', 'h02K', 'I0DU')
        set Recipe_HandOfMidas = RegisterItem('I05P', 'I05U', 'h02L', 'I0DW')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h02M', 0), Item_OblivionStaff)
        set Recipe_Bracer = RegisterItem('I05K', 'I05V', 'h02N', 'I0DX')
        set Recipe_WraithBand = RegisterItem('I05N', 'I05W', 'h02O', 'I0DY')
        set Recipe_NullTalisman = RegisterItem('I05Q', 'I05X', 'h02P', 'I0DZ')
        set Recipe_Yasha = RegisterItem('I06N', 'I06O', 'h02Q', 'I0E0')
        set Recipe_Sange = RegisterItem('I06Q', 'I06P', 'h02R', 'I0E1')
        set Recipe_CraniumBasher = RegisterItem('I06R', 'I06S', 'h02S', 'I0E2')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h02T', 0), Item_BladeMail)
        set Recipe_Maelstrom = RegisterItem('I06W', 'I06V', 'h02U', 'I0E4')
        set Recipe_DiffusalBlade = RegisterItem('I06X', 'I06Y', 'h02V', 'I0E5')
        //	set Recipe_MaskOfMadness = RegisterItem('I070', 'I06Z', 'h02X', 'I0E6')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h02W', 0), Item_HelmOfTheDominator)
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h02X', 0), Item_MaskOfMadness) //疯脸
        set Recipe_EulScepterOfDivinity = RegisterItem('I071', 'I072', 'h02Y', 'I0E7')
        call RegisterItem(0, 0, 'h02Z', 0)
        set Recipe_Mekansm = RegisterItem('I074', 'I073', 'h030', 'I0E8')
        set FastCombine_SangeAndYasha = RegisterItem(0, 0, 'h031', 0)
        call SaveInteger(HY, 'ITDB', FastCombine_SangeAndYasha, Item_SangeAndYasha)
        set Recipe_StygianDesolator = RegisterItem('I076', 'I07V', 'h032', 'I0EA')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h033', 0), Item_BattleFury)
    
    
        set Recipe_Crystalys = RegisterItem('I077', 'I07W', 'h034', 'I0EB')
        // 黑皇杖
        set Recipe_BlackKingBar = RegisterItem('I078', 'I07X', 'h035', 'I0EC')
        
        set Recipe_MantaStyle = RegisterItem('I079', 'I07Y', 'h036', 'I0ED')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h037', 0), Item_LotharEdge)
        set Recipe_Dagon = RegisterItem('I07B', 'I080', 'h038', 'I0EF')
        set Recipe_Necronomicon = RegisterItem('I07C', 'I081', 'h039', 'I0EG')
        set Recipe_LinkenSphere = RegisterItem('I07D', 'I082', 'h03A', 'I0EH')
        call RegisterItem(0, 0, 'h03C', 0)
        set Recipe_BurizaDoKyanon = RegisterItem('I07E', 'I083', 'h03D', 'I0EI')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h03E', 0), Item_MonkeyKingBarActivated)
        set Recipe_Radiance = RegisterItem('I07G', 'I07F', 'h03F', 'I0EJ')
        set Recipe_HeartOfTarrasque = RegisterItem('I07H', 'I084', 'h03G', 'I0EK')
        set Recipe_Satanic = RegisterItem('I07O', 'I085', 'h03H', 'I0EL')
        set Recipe_RefresherOrb = RegisterItem('I07J', 'I088', 'h03L', 'I0EO')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h03M', 0), Item_GuinsooScytheOfVyse)
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h03N', 0), Item_VanguardMelee)
        // Recipe_ArcaneRing
        set Recipe_ArcaneRing = RegisterItem('I07M', 'I089', 'h03O', 'I0EP')

        set Recipe_FlyingCourier = RegisterItem('I07P', 'I08A', 'h03Q', 'I0EQ')
        set Recipe_VladmirOffering = RegisterItem('I07Q', 'I08B', 'h03R', 'I0ER')
        set Recipe_AssaultCuirass = RegisterItem('I07R', 'I08C', 'h03S', 'I0ES')
        // Recipe_Bloodstone
        set Recipe_Bloodstone = RegisterItem('I0QQ', 'I0QN', 'h03T', 'I0QR')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h03U', 0), Item_HoodOfDefiance)
        set Recipe_ArmletOfMordiggian = RegisterItem('I07S', 'I08D', 'h03V', 'I0ET')
        set Recipe_ShivaGuard = RegisterItem('I07T', 'I08E', 'h03W', 'I0EU')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h079', 0), Item_PhaseBoots)
        set Recipe_ForceStaff = RegisterItem('I0HD', 'I0HF', 'h07T', 'I0HE')
        set Recipe_KhadgarPipeOfInsight = RegisterItem('I0HX', 'I0HZ', 'h07X', 'I0HY')
        set Recipe_Mjollnir = RegisterItem('I07L', 'I0KN', 'h03P', 'I0KO')
        set Recipe_UrnOfShadows = RegisterItem('I0KW', 'I0KV', 'h0BA', 'I0KU')
        set Recipe_SoulRing = RegisterItem('I0LM', 'I0LN', 'h0BQ', 'I0LO')
        set Recipe_AncientJanggoOfEndurance = RegisterItem('I0N9', 'I0NA', 'h0D1', 'I0NB')
        set Recipe_MedallionOfCourage = RegisterItem('I0NH', 'I0NI', 'h0CY', 'I0NJ')
        set Recipe_VeilOfDiscord = RegisterItem('I0O5', 'I0O6', 'h0DD', 'I0O7')
        set Recipe_OrchidMalevolence = RegisterItem('I0OB', 'I0OA', 'h03X', 'I0O9')
        // 快速合成的展示物品?
        set FastCombine_TranquilBoots = RegisterItem(0, 0, 'h0DU', 0)
        call SaveInteger(HY, 'ITDB', FastCombine_TranquilBoots, Item_TranquilBoots)
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h0E9', 0), Item_HeavenHalberd)
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h0DV', 0), Item_RodOfAtos)
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h0EN', 0), Item_GlimmerCape)
        // 依赖黑市?
        call RegisterItem(0, 0, 'h0EA', 0)
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'h0EC', 0), Item_RingOfAquilaHeroes)

        
        // 魔龙枪
        // Item_DragonLance
        set Item_DragonLance = RegisterItem('I0UB', 'I0UC', 0, 'I0UD')
        set Recipe_HurricanePike = RegisterItem('I0VX', 'I0VY', 'n138', 'I0VZ')
        set Item_HurricanePike = RegisterItem('I0W0', 'I0W1', 0, 'I0W2')
        call ResgiterAbilityMethodSimple('A3SH', "DragonReachOnAdd", "DragonReachOnRemove")
        
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'n12V', 0), Item_DragonLance)

        set Item_Bloodthorn = RegisterItem('I0VJ', 'I0VK', 0, 'I0VL')
        set Recipe_Bloodthorn = RegisterItem('I0VG', 'I0VH', 'h0EU', 'I0VI')

        set Item_EchoSabre = RegisterItem('I0VM', 'I0VN', 0, 'I0VO')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'n134', 0), Item_EchoSabre)
        // Item_TomeOfKnowledge
        set Item_TomeOfKnowledge = RegisterItem('I0RC', 'I0RD', 'n139', 0)
        set Item_Nullifier = RegisterItem('IZPS', 'IZPD', 0, 'IZPE')
        call SaveInteger(HY, 'ITDB', RegisterItem(0, 0, 'n125', 0), Item_Nullifier)//否决一键购买
    
        // 以太之镜卷轴
        set Recipe_AetherLens = RegisterItem('I0V3', 'I0V4', 'n12W', 'I0V5')
        // 以太之镜
        set Item_AetherLens    = RegisterItem('I0UE', 'I0UF',     0, 'I0UG')
        call RegisterItemMethodSimple(Item_AetherLens, "ItemAetherLensOnPickup", "ItemAetherLensOnDrop")
    
        
        set Item_ObserverWard  = RegisterItem('I058', 'I05G', 'h02C', 0)
        set Item_SentryWard    = RegisterItem('I059', 'I05H', 'h02D', 0)
        
        call RegisterItemPuckupMethodByIndex(Item_ObserverWard, "ItemObserverWardOnPickup")
        call RegisterItemPuckupMethodByIndex(Item_SentryWard  , "ItemSentryWardOnPickup"  )

        set Item_ObserverWardStackable = RegisterItem('I0UH', 'I0UI', 0, 0)
        set Item_SentryWardStackable   = RegisterItem('I0UK', 'I0UL', 0, 0)

        // 边路野店卖的版本
        set ItemSideLaneShopId[RegisterItem('I03A', 'I051', 'h08K', 'I0D9')] = Item_StoutShieldMelee
        set ItemSideLaneShopId[RegisterItem('I03Y', 'I052', 'h08X', 'I0C9')] = Item_UltimateOrb
        set ItemSideLaneShopId[RegisterItem('I02S', 'I02P', 'h08S', 'I0CA')] = Item_GlovesOfHaste
        set ItemSideLaneShopId[RegisterItem('I02N', 'I02R', 'h08P', 'I0CS')] = Item_BootsOfElvenskin
        set ItemSideLaneShopId[RegisterItem('I02Z', 'I043', 'h08Q', 'I0CV')] = Item_BeltOfGiantStrength
        set ItemSideLaneShopId[RegisterItem('I031', 'I045', 'h08T', 'I0D5')] = Item_BladesOfAttack
        set ItemSideLaneShopId[RegisterItem('I03B', 'I04E', 'h08N', 'I0DA')] = Item_HelmOfIronWill
        set ItemSideLaneShopId[RegisterItem('I03E', 'I04H', 'h08W', 'I0C7')] = Item_KelenDagger
        set ItemSideLaneShopId[RegisterItem('I03G', 'I04K', 'h08O', 'I0CD')] = Item_MaskOfDeath
        set ItemSideLaneShopId[RegisterItem('I03P', 'I04S', 'h08U', 'I0CY')] = Item_Quarterstaff
        set ItemSideLaneShopId[RegisterItem('I03Q', 'I04T', 'h08G', 'I0DI')] = Item_RingOfHealth
        set ItemSideLaneShopId[RegisterItem('I03S', 'I04V', 'h08L', 'I0DJ')] = Item_RingOfRegeneration
        set ItemSideLaneShopId[RegisterItem('I03T', 'I04W', 'h08R', 'I0CP')] = Item_RobeOfTheMagi
        set ItemSideLaneShopId[RegisterItem('I03V', 'I04Y', 'h08E', 'I0C5')] = Item_SlippersOfAgility
        set ItemSideLaneShopId[RegisterItem('I03W', 'I04Z', 'h08J', 'I0DK')] = Item_SobiMask
        set ItemSideLaneShopId[RegisterItem('I0GD', 'I0GC', 'h08I', 'I0GE')] = Item_MagicStick
        set ItemSideLaneShopId[RegisterItem('I0HT', 'I0HR', 'h08F', 'I0HW')] = Item_QuellingBladeMelee
        set ItemSideLaneShopId[RegisterItem('I0J7', 'I0J6', 'h08V', 'I0J8')] = Item_TalismanOfEvasion
        set ItemSideLaneShopId[RegisterItem('I040', 'I054', 'h08M', 'I0DL')] = Item_VoidStone
        set ItemSideLaneShopId[RegisterItem('I05A', 'I05I', 'h08H', 0)]    = Item_TownPortalScroll
        set ItemSideLaneShopId[RegisterItem('I037', 'I04B', 'h093', 'I0CR')] = Item_EnergyBooster
        set ItemSideLaneShopId[RegisterItem('I02Q', 'I02O', 'h0BO', 'I00A')] = Item_BootsOfSpeed
        set ItemSideLaneShopId[RegisterItem('I0MA', 'I0M9', 'h0CN', 'I0MB')] = Item_OrbOfVenomMelee
        set ItemSideLaneShopId[RegisterItem('I033', 'I047', 'h0D0', 'I0D7')] = Item_Chainmail
        set ItemSideLaneShopId[RegisterItem('I032', 'I046', 'u025', 'I0CZ')] = Item_Broadsword
        
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_RingOfHealth
        set CombineIndex2[CombineMaxIndex] = Item_VoidStone
        set CombinedIndex[CombineMaxIndex] = Item_Perseverance
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Perseverance
        set CombineIndex2[CombineMaxIndex] = Item_Chainmail
        set CombineIndex3[CombineMaxIndex] = Recipe_LotusOrb
        set CombineIndex4[CombineMaxIndex] = Item_Chainmail
        set CombinedIndex[CombineMaxIndex] = Item_LotusOrb
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Hyperstone
        set CombineIndex2[CombineMaxIndex] = Item_Hyperstone
        set CombinedIndex[CombineMaxIndex] = Item_MoonShard
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_PlaneswalkerCloak
        set CombineIndex2[CombineMaxIndex] = Item_ShadowAmulet
        set CombinedIndex[CombineMaxIndex] = Item_GlimmerCape
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_MedallionOfCourage
        set CombineIndex2[CombineMaxIndex] = Item_TalismanOfEvasion
        set CombinedIndex[CombineMaxIndex] = Item_SolarCrest
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_RingOfRegeneration
        set CombineIndex2[CombineMaxIndex] = Item_IronwoodBranch
        set CombineIndex3[CombineMaxIndex] = Recipe_HeaddressOfRejuvenation
        set CombinedIndex[CombineMaxIndex] = Item_HeaddressOfRejuvenation
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Chainmail
        set CombineIndex2[CombineMaxIndex] = Item_IronwoodBranch
        set CombineIndex3[CombineMaxIndex] = Recipe_NathrezimBuckler
        set CombinedIndex[CombineMaxIndex] = Item_NathrezimBuckler
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_RingOfProtection
        set CombineIndex2[CombineMaxIndex] = Item_SobiMask
        set CombinedIndex[CombineMaxIndex] = Item_RingOfBasiliusHeroes
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BootsOfSpeed
        set CombineIndex2[CombineMaxIndex] = Recipe_BootsOfTravel
        set CombinedIndex[CombineMaxIndex] = Item_BootsOfTravel
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BootsOfTravel
        set CombineIndex2[CombineMaxIndex] = Recipe_BootsOfTravel
        set CombinedIndex[CombineMaxIndex] = Item_BootsOfTravelUpgraded
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_SoulBooster
        set CombineIndex2[CombineMaxIndex] = Item_MysticStaff
        set CombinedIndex[CombineMaxIndex] = Item_OctarineCore
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BootsOfSpeed
        set CombineIndex2[CombineMaxIndex] = Item_BootsOfElvenskin
        set CombineIndex3[CombineMaxIndex] = Item_GlovesOfHaste
        set CombinedIndex[CombineMaxIndex] = Item_PowerTreadsAgility
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BootsOfSpeed
        set CombineIndex2[CombineMaxIndex] = Item_BeltOfGiantStrength
        set CombineIndex3[CombineMaxIndex] = Item_GlovesOfHaste
        set CombinedIndex[CombineMaxIndex] = Item_PowerTreadsStrength
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BootsOfSpeed
        set CombineIndex2[CombineMaxIndex] = Item_RobeOfTheMagi
        set CombineIndex3[CombineMaxIndex] = Item_GlovesOfHaste
        set CombinedIndex[CombineMaxIndex] = Item_PowerTreadsIntelligence
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_GlovesOfHaste
        set CombineIndex2[CombineMaxIndex] = Recipe_HandOfMidas
        set CombinedIndex[CombineMaxIndex] = Item_HandOfMidas
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Quarterstaff
        set CombineIndex2[CombineMaxIndex] = Item_RobeOfTheMagi
        set CombineIndex3[CombineMaxIndex] = Item_SobiMask
        set CombinedIndex[CombineMaxIndex] = Item_OblivionStaff
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_CircletOfNobility
        set CombineIndex2[CombineMaxIndex] = Item_GauntletsOfStrength
        set CombineIndex3[CombineMaxIndex] = Recipe_Bracer
        set CombinedIndex[CombineMaxIndex] = Item_Bracer
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_CircletOfNobility
        set CombineIndex2[CombineMaxIndex] = Item_SlippersOfAgility
        set CombineIndex3[CombineMaxIndex] = Recipe_WraithBand
        set CombinedIndex[CombineMaxIndex] = Item_WraithBand
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_CircletOfNobility
        set CombineIndex2[CombineMaxIndex] = Item_MantleOfIntelligence
        set CombineIndex3[CombineMaxIndex] = Recipe_NullTalisman
        set CombinedIndex[CombineMaxIndex] = Item_NullTalisman
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BladeOfAlacrity
        set CombineIndex2[CombineMaxIndex] = Item_BootsOfElvenskin
        set CombineIndex3[CombineMaxIndex] = Recipe_Yasha
        set CombinedIndex[CombineMaxIndex] = Item_Yasha
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_OgreAxe
        set CombineIndex2[CombineMaxIndex] = Item_BeltOfGiantStrength
        set CombineIndex3[CombineMaxIndex] = Recipe_Sange
        set CombinedIndex[CombineMaxIndex] = Item_Sange
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Javelin
        set CombineIndex2[CombineMaxIndex] = Item_BeltOfGiantStrength
        set CombineIndex3[CombineMaxIndex] = Recipe_CraniumBasher
        set CombinedIndex[CombineMaxIndex] = Item_CraniumBasher
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_LotharEdge	//大隐刀
        set CombineIndex2[CombineMaxIndex] = Item_Sange
        set CombineIndex3[CombineMaxIndex] = Recipe_SilverEdge
        set CombinedIndex[CombineMaxIndex] = Item_SilverEdge
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Mekansm
        set CombineIndex2[CombineMaxIndex] = Item_ArcaneBoots
        set CombineIndex3[CombineMaxIndex] = Recipe_GuardianGreaves
        set CombinedIndex[CombineMaxIndex] = Item_GuardianGreaves
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Broadsword
        set CombineIndex2[CombineMaxIndex] = Item_Chainmail
        set CombineIndex3[CombineMaxIndex] = Item_RobeOfTheMagi
        set CombinedIndex[CombineMaxIndex] = Item_BladeMail
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_MithrilHammer
        set CombineIndex2[CombineMaxIndex] = Item_GlovesOfHaste
        set CombineIndex3[CombineMaxIndex] = Recipe_Maelstrom
        set CombinedIndex[CombineMaxIndex] = Item_Maelstrom
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BladeOfAlacrity
        set CombineIndex2[CombineMaxIndex] = Item_BladeOfAlacrity
        set CombineIndex3[CombineMaxIndex] = Item_RobeOfTheMagi
        set CombineIndex4[CombineMaxIndex] = Recipe_DiffusalBlade
        set CombinedIndex[CombineMaxIndex] = Item_DiffusalBladeLevel1Charged
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_DiffusalBladeLevel1Charged
        set CombineIndex2[CombineMaxIndex] = Recipe_DiffusalBlade
        set CombinedIndex[CombineMaxIndex] = Item_DiffusalBladeLevel2Charged
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_DiffusalBladeLevel1Empty
        set CombineIndex2[CombineMaxIndex] = Recipe_DiffusalBlade
        set CombinedIndex[CombineMaxIndex] = Item_DiffusalBladeLevel2Charged
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_HelmOfIronWill
        set CombineIndex2[CombineMaxIndex] = Item_MaskOfDeath
        set CombinedIndex[CombineMaxIndex] = Item_HelmOfTheDominator
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_MaskOfDeath
        set CombineIndex2[CombineMaxIndex] = Item_Quarterstaff
        set CombinedIndex[CombineMaxIndex] = Item_MaskOfMadness
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_SobiMask
        set CombineIndex2[CombineMaxIndex] = Item_StaffOfWizardry
        set CombineIndex3[CombineMaxIndex] = Item_VoidStone
        set CombineIndex4[CombineMaxIndex] = Recipe_EulScepterOfDivinity
        set CombinedIndex[CombineMaxIndex] = Item_EulScepterOfDivinity
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_PointBooster
        set CombineIndex2[CombineMaxIndex] = Item_EnergyBooster
        set CombineIndex3[CombineMaxIndex] = Item_VitalityBooster
        set CombinedIndex[CombineMaxIndex] = Item_SoulBooster
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_HeaddressOfRejuvenation
        set CombineIndex2[CombineMaxIndex] = Item_NathrezimBuckler
        set CombineIndex3[CombineMaxIndex] = Recipe_Mekansm
        set CombinedIndex[CombineMaxIndex] = Item_Mekansm
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Sange
        set CombineIndex2[CombineMaxIndex] = Item_Yasha
        set CombinedIndex[CombineMaxIndex] = Item_SangeAndYasha
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_MithrilHammer
        set CombineIndex2[CombineMaxIndex] = Item_MithrilHammer
        set CombineIndex3[CombineMaxIndex] = Recipe_StygianDesolator
        set CombinedIndex[CombineMaxIndex] = Item_StygianDesolator
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Perseverance
        set CombineIndex2[CombineMaxIndex] = Item_Broadsword
        set CombineIndex3[CombineMaxIndex] = Item_Claymore
        set CombineIndex4[CombineMaxIndex] = Item_QuellingBladeMelee
        set CombinedIndex[CombineMaxIndex] = Item_BattleFury
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Perseverance
        set CombineIndex2[CombineMaxIndex] = Item_Broadsword
        set CombineIndex3[CombineMaxIndex] = Item_Claymore
        set CombineIndex4[CombineMaxIndex] = Item_QuellingBladeRanged
        set CombinedIndex[CombineMaxIndex] = Item_BattleFury
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BladesOfAttack
        set CombineIndex2[CombineMaxIndex] = Item_Broadsword
        set CombineIndex3[CombineMaxIndex] = Recipe_Crystalys
        set CombinedIndex[CombineMaxIndex] = Item_Crystalys
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_MithrilHammer
        set CombineIndex2[CombineMaxIndex] = Item_OgreAxe
        set CombineIndex3[CombineMaxIndex] = Recipe_BlackKingBar
        set CombinedIndex[CombineMaxIndex] = Item_BlackKingBar10
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Yasha
        set CombineIndex2[CombineMaxIndex] = Item_UltimateOrb
        set CombineIndex3[CombineMaxIndex] = Recipe_MantaStyle
        set CombinedIndex[CombineMaxIndex] = Item_MantaStyleRanged
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_ShadowAmulet
        set CombineIndex2[CombineMaxIndex] = Item_Claymore
        set CombinedIndex[CombineMaxIndex] = Item_LotharEdge
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_StaffOfWizardry
        set CombineIndex2[CombineMaxIndex] = Item_NullTalisman
        set CombineIndex3[CombineMaxIndex] = Recipe_Dagon
        set CombinedIndex[CombineMaxIndex] = Item_DagonLevel1
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_DagonLevel1
        set CombineIndex2[CombineMaxIndex] = Recipe_Dagon
        set CombinedIndex[CombineMaxIndex] = Item_DagonLevel2
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_DagonLevel2
        set CombineIndex2[CombineMaxIndex] = Recipe_Dagon
        set CombinedIndex[CombineMaxIndex] = Item_DagonLevel3
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_DagonLevel3
        set CombineIndex2[CombineMaxIndex] = Recipe_Dagon
        set CombinedIndex[CombineMaxIndex] = Item_DagonLevel4
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_DagonLevel4
        set CombineIndex2[CombineMaxIndex] = Recipe_Dagon
        set CombinedIndex[CombineMaxIndex] = Item_DagonLevel5
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_StaffOfWizardry
        set CombineIndex2[CombineMaxIndex] = Item_BeltOfGiantStrength
        set CombineIndex3[CombineMaxIndex] = Recipe_Necronomicon
        set CombinedIndex[CombineMaxIndex] = Item_NecronomiconLevel1
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_NecronomiconLevel1
        set CombineIndex2[CombineMaxIndex] = Recipe_Necronomicon
        set CombinedIndex[CombineMaxIndex] = Item_NecronomiconLevel2
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_NecronomiconLevel2
        set CombineIndex2[CombineMaxIndex] = Recipe_Necronomicon
        set CombinedIndex[CombineMaxIndex] = Item_NecronomiconLevel3
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_UltimateOrb
        set CombineIndex2[CombineMaxIndex] = Item_Perseverance
        set CombineIndex3[CombineMaxIndex] = Recipe_LinkenSphere
        set CombinedIndex[CombineMaxIndex] = Item_LinkenSphere
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_DemonEdge
        set CombineIndex2[CombineMaxIndex] = Item_SacredRelic
        set CombinedIndex[CombineMaxIndex] = Item_DivineRapier_Original
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Crystalys
        set CombineIndex2[CombineMaxIndex] = Item_DemonEdge
        set CombineIndex3[CombineMaxIndex] = Recipe_BurizaDoKyanon
        set CombinedIndex[CombineMaxIndex] = Item_BurizaDoKyanon
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_DemonEdge
        set CombineIndex2[CombineMaxIndex] = Item_Javelin
        set CombineIndex3[CombineMaxIndex] = Item_Javelin
        set CombinedIndex[CombineMaxIndex] = Item_MonkeyKingBarActivated
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_SacredRelic
        set CombineIndex2[CombineMaxIndex] = Recipe_Radiance
        set CombinedIndex[CombineMaxIndex] = Item_RadianceActivated
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_MesserschmidtReaver
        set CombineIndex2[CombineMaxIndex] = Item_VitalityBooster
        set CombineIndex3[CombineMaxIndex] = Recipe_HeartOfTarrasque
        set CombinedIndex[CombineMaxIndex] = Item_HeartOfTarrasque
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_MesserschmidtReaver
        set CombineIndex2[CombineMaxIndex] = Item_HelmOfTheDominator
        set CombineIndex3[CombineMaxIndex] = Recipe_Satanic
        set CombinedIndex[CombineMaxIndex] = Item_Satanic
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_MesserschmidtReaver
        set CombineIndex2[CombineMaxIndex] = Item_HelmOfTheDominator_CourierEdition
        set CombineIndex3[CombineMaxIndex] = Recipe_Satanic
        set CombinedIndex[CombineMaxIndex] = Item_Satanic
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_UltimateOrb
        set CombineIndex2[CombineMaxIndex] = Item_UltimateOrb
        set CombineIndex3[CombineMaxIndex] = Item_PointBooster
        set CombineIndex4[CombineMaxIndex] = Item_OrbOfVenomMelee
        set CombinedIndex[CombineMaxIndex] = Item_EyeOfSkadiMelee
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_UltimateOrb
        set CombineIndex2[CombineMaxIndex] = Item_UltimateOrb
        set CombineIndex3[CombineMaxIndex] = Item_PointBooster
        set CombineIndex4[CombineMaxIndex] = Item_OrbOfVenomRanged
        set CombinedIndex[CombineMaxIndex] = Item_EyeOfSkadiMelee
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Recipe_CrimsonGuard
        set CombineIndex2[CombineMaxIndex] = Item_NathrezimBuckler
        set CombineIndex3[CombineMaxIndex] = Item_VanguardMelee
        set CombinedIndex[CombineMaxIndex] = Item_CrimsonGuard
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Recipe_CrimsonGuard
        set CombineIndex2[CombineMaxIndex] = Item_NathrezimBuckler
        set CombineIndex3[CombineMaxIndex] = Item_VanguardRanged
        set CombinedIndex[CombineMaxIndex] = Item_CrimsonGuard
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Eaglehorn
        set CombineIndex2[CombineMaxIndex] = Item_Quarterstaff
        set CombineIndex3[CombineMaxIndex] = Item_TalismanOfEvasion
        set CombinedIndex[CombineMaxIndex] = Item_TheButterfly
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_SobiMask
        set CombineIndex2[CombineMaxIndex] = Item_Chainmail
        set CombineIndex3[CombineMaxIndex] = Recipe_MedallionOfCourage
        set CombinedIndex[CombineMaxIndex] = Item_MedallionOfCourage
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_PointBooster
        set CombineIndex2[CombineMaxIndex] = Item_OgreAxe
        set CombineIndex3[CombineMaxIndex] = Item_BladeOfAlacrity
        set CombineIndex4[CombineMaxIndex] = Item_StaffOfWizardry
        set CombinedIndex[CombineMaxIndex] = Item_AghanimScepterBasic
        
        set CombineMaxIndex = CombineMaxIndex + 1
        // 神杖升级
        set CombineIndex1[CombineMaxIndex] = Recipe_AghanimBlessing
        set CombineIndex2[CombineMaxIndex] = Item_AghanimScepter
        set CombinedIndex[CombineMaxIndex] = Item_AghanimBlessing
        
        set CombineMaxIndex = CombineMaxIndex + 1
        // 包含没有成功升级的版本
        set CombineIndex1[CombineMaxIndex] = Recipe_AghanimBlessing
        set CombineIndex2[CombineMaxIndex] = Item_AghanimScepterBasic
        set CombinedIndex[CombineMaxIndex] = Item_AghanimBlessing
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Perseverance
        set CombineIndex2[CombineMaxIndex] = Item_Perseverance
        set CombineIndex3[CombineMaxIndex] = Recipe_RefresherOrb
        set CombinedIndex[CombineMaxIndex] = Item_RefresherOrb
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_UltimateOrb
        set CombineIndex2[CombineMaxIndex] = Item_MysticStaff
        set CombineIndex3[CombineMaxIndex] = Item_VoidStone
        set CombinedIndex[CombineMaxIndex] = Item_GuinsooScytheOfVyse
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_VitalityBooster
        set CombineIndex2[CombineMaxIndex] = Item_RingOfHealth
        set CombineIndex3[CombineMaxIndex] = Item_StoutShieldMelee
        set CombinedIndex[CombineMaxIndex] = Item_VanguardMelee
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_VitalityBooster
        set CombineIndex2[CombineMaxIndex] = Item_RingOfHealth
        set CombineIndex3[CombineMaxIndex] = Item_StoutShieldRanged
        set CombinedIndex[CombineMaxIndex] = Item_VanguardMelee
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_EnergyBooster
        set CombineIndex2[CombineMaxIndex] = Item_RingOfProtection
        set CombineIndex3[CombineMaxIndex] = Recipe_ArcaneRing
        set CombinedIndex[CombineMaxIndex] = Item_ArcaneRing
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Hyperstone
        set CombineIndex2[CombineMaxIndex] = Item_Maelstrom
        set CombineIndex3[CombineMaxIndex] = Recipe_Mjollnir
        set CombinedIndex[CombineMaxIndex] = Item_Mjollnir
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_AnimalCourier
        set CombineIndex3[CombineMaxIndex] = Recipe_FlyingCourier
        set CombinedIndex[CombineMaxIndex] = Item_FlyingCourier
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_HeaddressOfRejuvenation
        set CombineIndex2[CombineMaxIndex] = Item_RingOfBasiliusNormal
        set CombineIndex3[CombineMaxIndex] = Item_MaskOfDeath
        set CombineIndex4[CombineMaxIndex] = Recipe_VladmirOffering
        set CombinedIndex[CombineMaxIndex] = Item_VladmirOffering
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_HeaddressOfRejuvenation
        set CombineIndex2[CombineMaxIndex] = Item_RingOfBasiliusHeroes
        set CombineIndex3[CombineMaxIndex] = Item_MaskOfDeath
        set CombineIndex4[CombineMaxIndex] = Recipe_VladmirOffering
        set CombinedIndex[CombineMaxIndex] = Item_VladmirOffering
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Hyperstone
        set CombineIndex2[CombineMaxIndex] = Item_PlateMail
        set CombineIndex3[CombineMaxIndex] = Item_Chainmail
        set CombineIndex4[CombineMaxIndex] = Recipe_AssaultCuirass
        set CombinedIndex[CombineMaxIndex] = Item_AssaultCuirass
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_SoulBooster
        set CombineIndex2[CombineMaxIndex] = Recipe_Bloodstone
        set CombineIndex3[CombineMaxIndex] = Item_SoulRing
        set CombinedIndex[CombineMaxIndex] = Item_Bloodstone
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_RingOfRegeneration
        set CombineIndex2[CombineMaxIndex] = Item_RingOfRegeneration
        set CombineIndex3[CombineMaxIndex] = Item_RingOfHealth
        set CombineIndex4[CombineMaxIndex] = Item_PlaneswalkerCloak
        set CombinedIndex[CombineMaxIndex] = Item_HoodOfDefiance
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_GlovesOfHaste
        set CombineIndex2[CombineMaxIndex] = Item_HelmOfIronWill
        set CombineIndex3[CombineMaxIndex] = Item_BladesOfAttack
        set CombineIndex4[CombineMaxIndex] = Recipe_ArmletOfMordiggian
        set CombinedIndex[CombineMaxIndex] = Item_ArmletOfMordiggianDeactivated_CourierEdition
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_MysticStaff
        set CombineIndex2[CombineMaxIndex] = Item_PlateMail
        set CombineIndex3[CombineMaxIndex] = Recipe_ShivaGuard
        set CombinedIndex[CombineMaxIndex] = Item_ShivaGuard
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_OblivionStaff
        set CombineIndex2[CombineMaxIndex] = Item_OblivionStaff
        set CombineIndex3[CombineMaxIndex] = Recipe_OrchidMalevolence
        set CombinedIndex[CombineMaxIndex] = Item_OrchidMalevolence
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BootsOfSpeed
        set CombineIndex2[CombineMaxIndex] = Item_BladesOfAttack
        set CombineIndex3[CombineMaxIndex] = Item_BladesOfAttack
        set CombinedIndex[CombineMaxIndex] = Item_PhaseBoots
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_MagicStick
        set CombineIndex2[CombineMaxIndex] = Item_IronwoodBranch
        set CombineIndex3[CombineMaxIndex] = Item_IronwoodBranch
        set CombineIndex4[CombineMaxIndex] = Item_CircletOfNobility
        set CombinedIndex[CombineMaxIndex] = Item_MagicWand
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_RingOfRegeneration
        set CombineIndex2[CombineMaxIndex] = Item_StaffOfWizardry
        set CombineIndex3[CombineMaxIndex] = Recipe_ForceStaff
        set CombinedIndex[CombineMaxIndex] = Item_ForceStaff
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_HoodOfDefiance
        set CombineIndex2[CombineMaxIndex] = Item_HeaddressOfRejuvenation
        set CombineIndex3[CombineMaxIndex] = Recipe_KhadgarPipeOfInsight
        set CombinedIndex[CombineMaxIndex] = Item_KhadgarPipeOfInsight
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_StoutShieldMelee
        set CombineIndex2[CombineMaxIndex] = Item_SlippersOfAgility
        set CombineIndex3[CombineMaxIndex] = Item_SlippersOfAgility
        set CombinedIndex[CombineMaxIndex] = Item_PoorManShieldMelee
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_StoutShieldRanged
        set CombineIndex2[CombineMaxIndex] = Item_SlippersOfAgility
        set CombineIndex3[CombineMaxIndex] = Item_SlippersOfAgility
        set CombinedIndex[CombineMaxIndex] = Item_PoorManShieldMelee
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_SobiMask
        set CombineIndex2[CombineMaxIndex] = Item_GauntletsOfStrength
        set CombineIndex3[CombineMaxIndex] = Item_GauntletsOfStrength
        set CombineIndex4[CombineMaxIndex] = Recipe_UrnOfShadows
        set CombinedIndex[CombineMaxIndex] = Item_UrnOfShadows
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_SobiMask
        set CombineIndex2[CombineMaxIndex] = Item_RingOfRegeneration
        set CombineIndex3[CombineMaxIndex] = Recipe_SoulRing
        set CombinedIndex[CombineMaxIndex] = Item_SoulRing
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Eaglehorn
        set CombineIndex2[CombineMaxIndex] = Item_GhostScepter
        set CombinedIndex[CombineMaxIndex] = Item_EtherealBlade
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BootsOfSpeed
        set CombineIndex2[CombineMaxIndex] = Item_EnergyBooster
        set CombinedIndex[CombineMaxIndex] = Item_ArcaneBoots
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_RobeOfTheMagi
        set CombineIndex2[CombineMaxIndex] = Item_Bracer
        set CombineIndex3[CombineMaxIndex] = Recipe_AncientJanggoOfEndurance
        set CombinedIndex[CombineMaxIndex] = Item_AncientJanggoOfEnduranceCharged
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_AncientJanggoOfEnduranceCharged
        set CombineIndex2[CombineMaxIndex] = Recipe_AncientJanggoOfEndurance
        set CombinedIndex[CombineMaxIndex] = Item_AncientJanggoOfEnduranceCharged
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_AncientJanggoOfEnduranceEmpty
        set CombineIndex2[CombineMaxIndex] = Recipe_AncientJanggoOfEndurance
        set CombinedIndex[CombineMaxIndex] = Item_AncientJanggoOfEnduranceCharged
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_HelmOfIronWill
        set CombineIndex2[CombineMaxIndex] = Item_NullTalisman
        set CombineIndex3[CombineMaxIndex] = Recipe_VeilOfDiscord
        set CombinedIndex[CombineMaxIndex] = Item_VeilOfDiscord
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_BootsOfSpeed
        set CombineIndex2[CombineMaxIndex] = Item_RingOfProtection
        set CombineIndex3[CombineMaxIndex] = Item_RingOfRegeneration
        set CombinedIndex[CombineMaxIndex] = Item_TranquilBoots
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_StaffOfWizardry
        set CombineIndex2[CombineMaxIndex] = Item_StaffOfWizardry
        set CombineIndex3[CombineMaxIndex] = Item_VitalityBooster
        set CombinedIndex[CombineMaxIndex] = Item_RodOfAtos
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_Sange
        set CombineIndex2[CombineMaxIndex] = Item_TalismanOfEvasion
        set CombinedIndex[CombineMaxIndex] = Item_HeavenHalberd
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_CraniumBasher
        set CombineIndex2[CombineMaxIndex] = Item_SacredRelic
        set CombinedIndex[CombineMaxIndex] = Item_AbyssalBlade
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_WraithBand
        set CombineIndex2[CombineMaxIndex] = Item_RingOfBasiliusNormal
        set CombinedIndex[CombineMaxIndex] = Item_RingOfAquilaNormal
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_WraithBand
        set CombineIndex2[CombineMaxIndex] = Item_RingOfBasiliusHeroes
        set CombinedIndex[CombineMaxIndex] = Item_RingOfAquilaHeroes
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_OgreAxe
        set CombineIndex2[CombineMaxIndex] = Item_BootsOfElvenskin
        set CombineIndex3[CombineMaxIndex] = Item_BootsOfElvenskin
        set CombinedIndex[CombineMaxIndex] = Item_DragonLance
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_OrchidMalevolence
        set CombineIndex2[CombineMaxIndex] = Item_Crystalys
        set CombineIndex3[CombineMaxIndex] = Recipe_Bloodthorn
        set CombinedIndex[CombineMaxIndex] = Item_Bloodthorn
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_OgreAxe
        set CombineIndex2[CombineMaxIndex] = Item_OblivionStaff
        set CombinedIndex[CombineMaxIndex] = Item_EchoSabre
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_DragonLance
        set CombineIndex2[CombineMaxIndex] = Item_ForceStaff
        set CombineIndex3[CombineMaxIndex] = Recipe_HurricanePike
        set CombinedIndex[CombineMaxIndex] = Item_HurricanePike
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_HelmOfIronWill
        set CombineIndex2[CombineMaxIndex] = Item_StygianDesolator
        set CombinedIndex[CombineMaxIndex] = Item_Nullifier 
        
        set CombineMaxIndex = CombineMaxIndex + 1
        set CombineIndex1[CombineMaxIndex] = Item_EnergyBooster
        set CombineIndex2[CombineMaxIndex] = Item_VoidStone
        set CombineIndex3[CombineMaxIndex] = Recipe_AetherLens
        set CombinedIndex[CombineMaxIndex] = Item_AetherLens

        static if DEBUG_MODE then
            call ItemDefinttions_Debug()
        endif
    endfunction


    // 物品索引
    globals
        integer Item_AghanimScepter
        integer Item_AghanimScepterGiftable
        integer Item_AghanimScepterBasic
        
        integer Recipe_AghanimBlessing
        integer Item_AghanimBlessing
        
        integer Item_ShadowAmulet
        integer Item_CrimsonGuard
        integer Recipe_CrimsonGuard
        integer Item_OrbOfVenomMelee
        integer Item_OrbOfVenomRanged
        integer Item_BootsOfSpeed
        integer Item_EchoSabre
        integer Item_Nullifier
        integer Item_TomeOfKnowledge
        // 魔龙枪
        integer Item_DragonLance
        integer Item_Bloodthorn
        integer Recipe_Bloodthorn
        integer Recipe_AetherLens
        integer Item_AetherLens

        integer Item_ObserverWardStackable
        integer Item_SentryWardStackable  

        integer Item_HurricanePike
        integer Recipe_HurricanePike
        integer Item_GlovesOfHaste
        integer Item_BootsOfElvenskin
        integer Item_CircletOfNobility
        integer Item_BeltOfGiantStrength
        integer Item_BladeOfAlacrity
        integer Item_BladesOfAttack
        integer Item_Broadsword
        integer Item_Chainmail
        integer Item_Claymore
        integer Item_DemonEdge
        integer Item_Eaglehorn
        integer Item_EnergyBooster
        integer Item_GauntletsOfStrength
        integer Item_GemOfTrueSight
        integer Item_GemOfTrueSight_CourierEdition
        integer Item_HelmOfIronWill
        integer Item_Hyperstone
        integer Item_IronwoodBranch
        integer Item_KelenDagger
        integer Item_DisabledKelenDagger
        integer Item_MantleOfIntelligence
        integer Item_MaskOfDeath
        integer Item_MesserschmidtReaver
        integer Item_MithrilHammer
        integer Item_MysticStaff
        integer Item_OgreAxe
        integer Item_PlaneswalkerCloak
        integer Item_PlateMail
        integer Item_PointBooster
        integer Item_Quarterstaff
        integer Item_RingOfHealth
        integer Item_RingOfProtection
        integer Item_RingOfRegeneration
        integer Item_RobeOfTheMagi
        integer Item_SacredRelic
        integer Item_SlippersOfAgility
        integer Item_SobiMask
        integer Item_StaffOfWizardry
        integer Item_StoutShieldMelee
        integer Item_StoutShieldRanged
        integer Item_UltimateOrb
        integer Item_VitalityBooster
        integer Item_VoidStone
        integer Item_Javelin
        integer Item_EmptyBottleStore

        // 魔瓶
        integer Item_EmptyBottle
        integer Item_MagicalBottleCharges1
        integer Item_MagicalBottleCharges2
        integer Item_MagicalBottleCharges3
        // 魔瓶 - 隐身
        integer Item_MagicalBottle_Invisibility
        // 魔瓶 - 双倍伤害
        integer Item_MagicalBottle_DoubleDamage
        // 魔瓶 - 急速
        integer Item_MagicalBottle_Haste
        // 魔瓶 - 回复
        integer Item_MagicalBottle_Regeneration
        // 魔瓶 - 幻象
        integer Item_MagicalBottle_Illusion
        // 魔瓶 - 赏金
        integer Item_MagicalBottle_Bounty
        // 魔棒
        integer Item_MagicStick
        integer Item_QuellingBladeMelee
        integer Item_QuellingBladeRanged
        integer Item_TalismanOfEvasion
        integer Item_EtherealBlade
        // 先祖战鼓
        integer Item_AncientJanggoOfEnduranceCharged
        integer Item_AncientJanggoOfEnduranceEmpty
        // 死神之刃
        integer Item_BladeOfTheReaper
        // 静谧之鞋
        integer Item_TranquilBoots
        integer Item_DisabledTranquilBoots
        integer Item_RodOfAtos
        // 银月之晶
        integer Item_MoonShard
        // 玲珑心
        integer Item_OctarineCore
        integer Item_LotusOrb
        integer Recipe_LotusOrb
        integer Item_SolarCrest
        integer FastCombine_MoonShard
        integer Item_SilverEdge
        integer Recipe_SilverEdge
        integer Item_EnchantedMango
        integer Item_GlimmerCape
        integer Recipe_GuardianGreaves
        integer Item_GuardianGreaves
        integer Item_RingOfAquilaNormal
        integer Item_RingOfAquilaHeroes
        integer Item_ClarityPotion
        integer Item_GhostPotion
        // 治疗药膏
        integer Item_HealingSalve
        // 吃树
        integer Item_AncientTangoOfEssifation
        integer Item_BorrowedAncientTangoOfEssifation
        integer Item_ObserverWard
        integer Item_SentryWard
        // 回城卷轴
        integer Item_TownPortalScroll
        integer Item_AnimalCourier
        integer Item_Cheese
        integer Item_Cheese_Roshan
        // 显影之尘
        integer Item_DustOfAppearance
        // 幻象权杖
        integer Item_WandOfIllusions
        // 诡计之雾
        integer Item_SmokeOfDeceit
        integer Item_Perseverance
        integer Item_HeaddressOfRejuvenation
        integer Item_NathrezimBuckler
        integer Item_RingOfBasiliusNormal
        integer Item_RingOfBasiliusHeroes
        integer Item_BootsOfTravel
        integer Item_BootsOfTravelUpgraded
        integer Item_PowerTreadsAgility
        integer Item_PowerTreadsStrength
        integer Item_PowerTreadsIntelligence
        integer Item_HandOfMidas
        integer Item_HandOfMidas_CourierEdition
        integer Item_OblivionStaff
        integer Item_Bracer
        integer Item_WraithBand
        integer Item_NullTalisman
        integer Item_Yasha
        integer Item_Sange
        integer Item_CraniumBasher
        integer Item_BladeMail
        integer Item_Maelstrom
        integer Item_DiffusalBladeLevel1Charged
        integer Item_DiffusalBladeLevel2Charged
        integer Item_DiffusalBladeLevel1Empty
        integer Item_DiffusalBladeLevel2Empty
        integer Item_HelmOfTheDominator
        integer Item_HelmOfTheDominator_CourierEdition
        integer Item_MaskOfMadness
        integer Item_EulScepterOfDivinity
        integer Item_SoulBooster
        integer Item_Mekansm
        integer Item_SangeAndYasha
        integer Item_StygianDesolator
        integer Item_BattleFury
        integer Item_Crystalys
        integer Item_BlackKingBar10
        integer Item_BlackKingBar9
        integer Item_BlackKingBar8
        integer Item_BlackKingBar7
        integer Item_BlackKingBar6
        integer Item_BlackKingBar5
        // 不朽之守护
        integer Item_AegisOfTheImmortal
        integer Item_AegisOfTheImmortal_Roshan
        integer Item_MantaStyleMelee
        integer Item_MantaStyleRanged
        integer Item_LotharEdge
        integer Item_DagonLevel1
        integer Item_DagonLevel2
        integer Item_DagonLevel3
        integer Item_DagonLevel4
        integer Item_DagonLevel5
        integer Item_NecronomiconLevel1
        integer Item_NecronomiconLevel2
        integer Item_NecronomiconLevel3
        integer Item_LinkenSphere
        integer Item_DisabledLinkenSphere
        integer Item_DivineRapier_Original
        integer Item_DivineRapier_Free
        integer Item_BurizaDoKyanon
        integer Item_MonkeyKingBarActivated
        integer Item_MonkeyKingBarDeactivated
        integer Item_RadianceActivated
        integer Item_RadianceDeactivated
        integer Item_HeartOfTarrasque
        integer Item_DisabledHeartOfTarrasque
        integer Item_Satanic
        integer Item_EyeOfSkadiMelee
        integer Item_EyeOfSkadiRanged
        integer Item_TheButterfly
        integer Item_RefresherOrb
        integer Item_GuinsooScytheOfVyse
        integer Item_VanguardMelee
        integer Item_VanguardRanged
        integer Item_ArcaneRing
        integer Item_Mjollnir
        integer Item_FlyingCourier
        integer Item_VladmirOffering
        integer Item_AssaultCuirass
        integer Item_Bloodstone
        integer Recipe_Bloodstone
        integer Item_HoodOfDefiance
        integer Item_ArmletOfMordiggianActivated
        integer Item_ArmletOfMordiggianDeactivated
        // 臂章(信使)
        integer Item_ArmletOfMordiggianActivated_CourierEdition
        integer Item_ArmletOfMordiggianDeactivated_CourierEdition
        integer Item_ShivaGuard
        integer Item_ShivaGuard_CourierEdition
        integer Item_OrchidMalevolence
        integer Item_PhaseBoots
        integer Item_MagicWand
        integer Item_ForceStaff
        integer Item_KhadgarPipeOfInsight
        integer Item_PoorManShieldMelee
        integer Item_PoorManShieldRanged
        integer Item_GhostScepter
        integer Item_UrnOfShadows
        integer Item_UrnOfShadowsEmpty
        integer Item_SoulRing
        integer Item_ArcaneBoots
        integer Item_MedallionOfCourage
        integer Item_VeilOfDiscord
        integer Item_HeavenHalberd
        integer Item_AbyssalBlade
        integer Recipe_HeaddressOfRejuvenation
        integer Recipe_NathrezimBuckler
        integer Recipe_BootsOfTravel
        integer Recipe_HandOfMidas
        integer Recipe_Bracer
        integer Recipe_WraithBand
        integer Recipe_NullTalisman
        integer Recipe_Yasha
        integer Recipe_Sange
        integer Recipe_CraniumBasher
        integer Recipe_Maelstrom
        integer Recipe_DiffusalBlade
        integer Recipe_MaskOfMadness
        integer Recipe_EulScepterOfDivinity
        integer Recipe_Mekansm
        integer FastCombine_SangeAndYasha
        integer Recipe_StygianDesolator
        integer Recipe_Crystalys
        integer Recipe_BlackKingBar
        integer Recipe_MantaStyle
        integer Recipe_Dagon
        integer Recipe_Necronomicon
        integer Recipe_LinkenSphere
        integer Recipe_BurizaDoKyanon
        integer Recipe_Radiance
        integer Recipe_HeartOfTarrasque
        integer Recipe_Satanic
        integer Recipe_RefresherOrb
        integer Recipe_ArcaneRing
        // 飞行信使卷轴
        integer Recipe_FlyingCourier
        integer Recipe_VladmirOffering
        integer Recipe_AssaultCuirass
        integer Recipe_ArmletOfMordiggian
        integer Recipe_ShivaGuard
        integer Recipe_ForceStaff
        integer Recipe_KhadgarPipeOfInsight
        integer FastCombine_AghanimScepterBasic
        integer Recipe_Mjollnir
        integer Recipe_UrnOfShadows
        integer Recipe_SoulRing
        integer Recipe_AncientJanggoOfEndurance
        integer Recipe_MedallionOfCourage
        integer Recipe_VeilOfDiscord
        integer Recipe_OrchidMalevolence
        integer FastCombine_TranquilBoots

    endglobals

endlibrary
