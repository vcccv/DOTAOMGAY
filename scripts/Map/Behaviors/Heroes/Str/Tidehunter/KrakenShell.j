scope KrakenShell

    //***************************************************************************
    //*
    //*  海妖外壳
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_KRAKEN_SHELL = GetHeroSKillIndexBySlot(HERO_INDEX_TIDEHUNTER, 2)

        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_LAST_TIME = 411
        private constant integer HY_KEY_ACCUM_DAMAGE = 412
    endglobals

    private function OnDamaged takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local unit attacker = GetEventDamageSource()
        local real damage = GetEventDamage()
        local real accumDamage = LoadReal(HY, h, HY_KEY_ACCUM_DAMAGE)
        local real lastTime = LoadReal(HY, h, HY_KEY_LAST_TIME)
        local integer level = GetUnitAbilityLevel(owner, 'A04E')

        if IsPlayerValid(GetOwningPlayer(attacker)) and not IsUnitBroken(owner) then
            if (lastTime + 6) < GetGameTime() then
                set accumDamage = 0
            endif
            set lastTime = GetGameTime()
            set accumDamage = accumDamage + damage
            if accumDamage > 400 then
                set accumDamage = 0
                call GBX(owner)
                call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", owner, "origin"))
            endif
            call SaveReal(HY, h, HY_KEY_ACCUM_DAMAGE, accumDamage)
            call SaveReal(HY, h, HY_KEY_LAST_TIME, lastTime)
        endif

        if SpellDamageCount > 0 and (GX == 2 or GX == 3) then
            call SetUnitToReduceDamage(owner, RMinBJ(12. * level, GetEventDamage()))
        endif

        set trig = null
        set owner = null
        set attacker = null
        return false
    endfunction

    function KrakenShellOnLearn takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = GetTriggerUnit()

        call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnDamaged))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        call SaveReal(HY, h, HY_KEY_ACCUM_DAMAGE, .0)
        call SaveReal(HY, h, HY_KEY_LAST_TIME, GetGameTime())

        set trig = null
        set owner = null
    endfunction

    function KrakenShellOnAttackHit takes nothing returns nothing
        // RSA 留在 war3map.j（由法球施法钩子直接调用）
        call RSA(DESource, DETarget)
    endfunction

    function KrakenShellOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("KrakenShellOnAttackHit", -1)
    endfunction

endscope
