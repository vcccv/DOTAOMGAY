scope Grow

    //***************************************************************************
    //*
    //*  长大
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_GROW = GetHeroSKillIndexBySlot(HERO_INDEX_TINY, 4)

        private constant integer HY_KEY_AURA_DUMMY = 297
    endglobals

    // 'A2KK' 魔法书 / 'A1W0' 50%分裂 / 'A1W4' 1.75粉碎对建筑
    function GrowOnGetScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        call UnitAddAttackRangeBonus(owner, 107.)
        call UnitAddPermanentAbility(owner, 'A2KK')
        call UnitMakeAbilityPermanent(owner, true, 'A1W0')
        call UnitMakeAbilityPermanent(owner, true, 'A1W4')
        call UnitHideAbility(owner, 'A2KK')

        if GetUnitTypeId(owner) == 'Ucrl' then
            call AddUnitAnimationProperties(owner, "upgrade", true)
        endif
        set owner = null
    endfunction

    function GrowOnLostScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        call UnitReduceAttackRangeBonus(owner, 107.)
        call UnitRemoveAbility(owner, 'A2KK')

        if GetUnitTypeId(owner) == 'Ucrl' then
            call AddUnitAnimationProperties(owner, "upgrade", false)
        endif
        set owner = null
    endfunction

    function GrowOnHeroSwap takes nothing returns nothing
        local unit fromUnit = IM
        local unit toUnit = AM
        local unit auraDummy = LoadUnitHandle(HY, GetHandleId(fromUnit), HY_KEY_AURA_DUMMY)

        call SaveUnitHandle(HY, GetHandleId(toUnit), HY_KEY_AURA_DUMMY, auraDummy)
        call SetUnitOwner(auraDummy, GetOwningPlayer(toUnit), true)

        set fromUnit = null
        set toUnit = null
        set auraDummy = null
    endfunction

    function GrowOnHeroCleanup takes nothing returns nothing
        local unit owner = VK
        local unit auraDummy = LoadUnitHandle(HY, GetHandleId(owner), HY_KEY_AURA_DUMMY)

        if auraDummy != null and GetUnitTypeId(auraDummy) == 'e01V' then
            call RemoveUnit(auraDummy)
        endif

        set owner = null
        set auraDummy = null
    endfunction

    function GrowOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, 'A0CY')
        local unit auraDummy
        local real addScale = level * 0.25
        local player ownerPlayer = GetOwningPlayer(owner)

        if level == 1 then
            set auraDummy = CreateUnit(ownerPlayer, 'e01V', 0, 0, 0)
            call UnitAddPermanentAbility(auraDummy, 'A10B')
            call SaveUnitHandle(HY, GetHandleId(owner), HY_KEY_AURA_DUMMY, auraDummy)
        else
            set auraDummy = LoadUnitHandle(HY, GetHandleId(owner), HY_KEY_AURA_DUMMY)
        endif

        if level == 2 then
            call UnitRemoveAbility(auraDummy, 'A10B')
            call UnitRemoveAbility(owner, 'B04E')
            call UnitAddPermanentAbility(auraDummy, 'A10A')
        elseif level == 3 then
            call UnitRemoveAbility(auraDummy, 'A10B')
            call UnitRemoveAbility(auraDummy, 'A10A')
            call UnitRemoveAbility(owner, 'B09C')
            call UnitRemoveAbility(owner, 'B04E')
            call UnitAddPermanentAbility(auraDummy, 'A0ZS')
        endif

        call SetPlayerTechResearched(ownerPlayer, 'R0L1', level)
        if Mode__RearmCombos then
            call SetPlayerTechResearched(ownerPlayer, 'R00E', level)
        else
            call SetPlayerTechResearched(ownerPlayer, 'R00L', level)
            call SetPlayerTechResearched(ownerPlayer, 'R00M', level)
        endif

        call SaveReal(ExtraHT, GetHandleId(owner), HTKEY_UNIT_CURRENT_ADDSCALE, addScale)
        call SetUnitCurrentScaleEx(owner, GetUnitCurrentScale(owner))

        set owner = null
        set auraDummy = null
        set ownerPlayer = null
    endfunction

endscope
