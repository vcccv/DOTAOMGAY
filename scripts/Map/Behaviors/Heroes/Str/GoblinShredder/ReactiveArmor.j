scope ReactiveArmor

    //***************************************************************************
    //*
    //*  活性护甲
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_REACTIVE_ARMOR = GetHeroSKillIndexBySlot(HERO_INDEX_GOBLIN_SHREDDER, 3)

        private constant integer HY_KEY_OWNER = 2
    endglobals

    private function OnStackExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer ownerH = GetHandleId(owner)

        call SaveInteger(HY, ownerH, 'A2E4', LoadInteger(HY, ownerH, 'A2E4') - 1)
        if 4 * GetUnitAbilityLevel(owner, 'A2E4') > LoadInteger(HY, ownerH, 'A2E4') then
            call UnitSubStateBonus(owner, 1, UNIT_BONUS_LIFE_REGEM)
            call UnitSubStateBonus(owner, 1, UNIT_BONUS_ARMOR)
            call SaveInteger(HY, ownerH, 'A2E5', LoadInteger(HY, ownerH, 'A2E5') - 1)
            call SetAbilitydataD(owner, 'QP1P', LoadInteger(HY, ownerH, 'A2E5'))
        endif

        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)

        set trig = null
        set owner = null
        return false
    endfunction

    private function AddStack takes unit owner returns nothing
        local trigger trig = CreateTrigger()
        local integer ownerH = GetHandleId(owner)
        local integer trigH = GetHandleId(trig)

        if LoadInteger(HY, ownerH, 'A2E5') < 4 * GetUnitAbilityLevel(owner, 'A2E4') then
            call UnitAddStateBonus(owner, 1, UNIT_BONUS_LIFE_REGEM)
            call UnitAddStateBonus(owner, 1, UNIT_BONUS_ARMOR)
            call SaveInteger(HY, ownerH, 'A2E5', LoadInteger(HY, ownerH, 'A2E5') + 1)
            call SetAbilitydataD(owner, 'QP1P', LoadInteger(HY, ownerH, 'A2E5'))
        endif
        call SaveInteger(HY, ownerH, 'A2E4', LoadInteger(HY, ownerH, 'A2E4') + 1)

        call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\ReactiveArmor.mdx", owner, "chest"))
        call TriggerRegisterTimerEvent(trig, 16, false)
        call TriggerRegisterDeathEvent(trig, owner)
        call TriggerAddCondition(trig, Condition(function OnStackExpired))
        call SaveUnitHandle(HY, trigH, HY_KEY_OWNER, owner)

        set trig = null
    endfunction

    function ReactiveArmorOnAttackHit takes nothing returns nothing
        if GetUnitAbilityLevel(DETarget, 'A2E4') > 0 and not IsUnitBroken(DETarget) and IsUnitEnemy(DESource, GetOwningPlayer(DETarget)) then
            call AddStack(DETarget)
        endif
    endfunction

    function ReactiveArmorOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("ReactiveArmorOnAttackHit", 0)
    endfunction

endscope
