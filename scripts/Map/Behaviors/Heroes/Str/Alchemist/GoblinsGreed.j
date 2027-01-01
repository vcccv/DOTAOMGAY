scope GoblinsGreed

    //***************************************************************************
    //*
    //*  地精的贪婪 / 神杖合成
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_GOBLIN_GREED = GetHeroSKillIndexBySlot(HERO_INDEX_ALCHEMIST, 3)

        private constant integer HT_KEY_OWNER_H = 0
        private constant integer HT_KEY_STACK_DECAY = 1
    endglobals

    private function OnStackExpired takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer ownerH = LoadInteger(ObjectHashTable, h, HT_KEY_OWNER_H)

        call SaveInteger(ObjectHashTable, ownerH, 'A0O3', LoadInteger(ObjectHashTable, ownerH, 'A0O3') - LoadInteger(ObjectHashTable, h, HT_KEY_STACK_DECAY))
        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
    endfunction

    // 普通单位由赏金分支发放，英雄由死亡事件发放。先结算旧层数，再加一层。
    function GrantGoblinsGreedKill takes unit killer, integer level returns integer
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        local integer killerH = GetHandleId(killer)
        local integer bonus = LoadInteger(ObjectHashTable, killerH, 'A0O3')

        call SaveInteger(ObjectHashTable, killerH, 'A0O3', bonus + 2)
        call SaveInteger(ObjectHashTable, h, HT_KEY_OWNER_H, killerH)
        call SaveInteger(ObjectHashTable, h, HT_KEY_STACK_DECAY, 2)
        call TimerStart(tm, 25, false, function OnStackExpired)
        set tm = null
        return IMinBJ(bonus + level * 2 + 2, 8 * level)
    endfunction

    private function GrantHeroBonus takes unit killer, unit victim, player killerPlayer, integer level returns nothing
        local texttag tag = CreateTextTag()
        local integer playerH = GetHandleId(killerPlayer)
        local integer goldBonus = AddPlayerResourceGold(killerPlayer, GrantGoblinsGreedKill(killer, level))

        call SaveInteger(ObjectHashTable, playerH, 'A0O3', LoadInteger(ObjectHashTable, playerH, 'A0O3') + goldBonus)
        call SetTextTagText(tag, "+" + I2S(goldBonus), .025)
        call SetTextTagPosUnit(tag, victim, .3)
        call SetTextTagColor(tag, 255, 220, 0, 255)
        call SetTextTagVelocity(tag, 0, .05)
        call SetTextTagVisibility(tag, LocalPlayer == killerPlayer)
        call SetTextTagFadepoint(tag, 2)
        call SetTextTagLifespan(tag, 3)
        call SetTextTagPermanent(tag, false)
        set tag = null
    endfunction

    private function HandleUnitKill takes unit killer, unit victim returns nothing
        local player killerPlayer = GetOwningPlayer(killer)
        local integer level

        if IsUnitDummy(killer) then
            set killer = PlayerHeroes[GetPlayerId(killerPlayer)]
        endif
        set level = GetUnitAbilityLevel(killer, 'P155')
        if GetUnitAbilityLevel(killer, 'A36D') != 0 then
            set level = 0
        endif
        if level > 0 and IsUnitEnemy(victim, killerPlayer) and IsUnitType(victim, UNIT_TYPE_STRUCTURE) == false and IsUnitIllusion(victim) == false and not IsUnitWard(victim) then
            call GrantHeroBonus(killer, victim, killerPlayer, level)
        endif
        set killerPlayer = null
    endfunction

    function GoblinsGreedOnUnitDeath takes nothing returns nothing
        if IsUnitType(UEDyingUnit, UNIT_TYPE_HERO) then
            call HandleUnitKill(UEKillingUnit, UEDyingUnit)
        endif
    endfunction

    function GoblinsGreedOnInitializer takes nothing returns nothing
        call RegisterUnitDeathMethod("GoblinsGreedOnUnitDeath")
    endfunction

    // 不包含地精贪婪版本
    private function IsItemNormalAghanimScepter takes item itm returns boolean
        local integer id = GetItemTypeId(itm)

        if id == ItemRealId[Item_AghanimScepter] or id == ItemRealId[Item_AghanimScepterBasic] then
            return true
        endif
        return false
    endfunction

    function AghanimScepterSynthOnSpellEffect takes nothing returns nothing
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local integer i
        local player targetPlayer
        local integer pid
        local integer goldCost
        local item itm

        if IsUnitType(target, UNIT_TYPE_HERO) and not IsHeroDummy(target) and not IsUnitAghanimGifted(target) then
            set targetPlayer = GetOwningPlayer(target)
            set pid = GetPlayerId(targetPlayer)
            if target != caster then
                set i = 0
                loop
                    exitwhen i > 5
                    set itm = UnitItemInSlot(target, i)
                    if IsItemNormalAghanimScepter(itm) then
                        set goldCost = GetItemGoldCostById(GetItemTypeId(itm))
                        set PlayerExtraNetWorth[pid] = PlayerExtraNetWorth[pid] + goldCost
                        call RemoveItem(itm)
                        call DisplayTimedTextToPlayer(targetPlayer, 0, 0, 5, GetPlayerName(GetOwningPlayer(caster)) + "给予了你阿哈利姆福佑，现在销毁神杖并退还|cfffffa00" + I2S(goldCost) + "|r 金钱。")
                        call PlayerAddUnitUnreliableGold(targetPlayer, target, goldCost)
                    endif
                    set i = i + 1
                endloop
                set itm = null
                if IsUnitAghanimBlessed(target) then
                    // 仅退款
                    set goldCost = GetItemGoldCostById(ItemRealId[Item_AghanimBlessing])
                    set PlayerExtraNetWorth[pid] = PlayerExtraNetWorth[pid] + goldCost
                    call DisplayTimedTextToPlayer(targetPlayer, 0, 0, 5, GetPlayerName(GetOwningPlayer(caster)) + "给予了你阿哈利姆福佑，现在退还之前升级消耗的|cfffffa00" + I2S(goldCost) + "|r 金钱。")
                    call PlayerAddUnitUnreliableGold(targetPlayer, target, goldCost)
                endif
            endif

            call UnitAddAghanimGiftable(target)
            call SilentRemoveItem(GetAbilitySourceItem(GetSpellAbility()))

            // PlayerExtraNetWorth = 净资产
            set PlayerItemTotalGoldCostDirty[pid] = true
            set PlayerItemTotalGoldCostDirty[GetPlayerId(GetOwningPlayer(caster))] = true
            set targetPlayer = null
        endif

        set caster = null
        set target = null
    endfunction

endscope
