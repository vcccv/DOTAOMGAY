scope Aftershock

    //***************************************************************************
    //*
    //*  余震
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_AFTERSHOCK = GetHeroSKillIndexBySlot(HERO_INDEX_EARTHSHAKER, 3)

        private constant integer AFTERSHOCK_ABILITY_ID      = 'A0DJ'
        private constant integer AFTERSHOCK_SHOW_ABILITY_ID = 'QP1G'
    endglobals

    // 公开供回音击直接触发满级余震
    function AftershockOnTriggerByUnit takes unit caster, integer level returns nothing
        local real duration
        local real damageValue
        local real x
        local real y
        local real area = 300.

        init_group_variable()

        if IsUnitBroken(caster) then
            return
        endif

        set x           = GetUnitX(caster)
        set y           = GetUnitY(caster)
        set duration    = .3 + .3 * level
        set damageValue = 50 + 25 * level

        start_group_enum(x, y, area)

        // 存活、敌对、非魔免、非无敌、非守卫、非建筑
        if IsUnitInRangeXY(first, x, y, area) and IsUnitAlive(first) and IsUnitEnemy(caster, GetOwningPlayer(first)) /*
            */ and not IsUnitMagicImmune(first) and not IsUnitInvulnerable(first) /*
            */ and not IsUnitWard(first) and not IsUnitStructure(first) then
            call CommonUnitAddStun(first, duration, false)
            call UnitDamageTargetEx(caster, first, 1, damageValue)
        endif

        end_group_enum()

        call StartUnitAbilityCooldown(caster, AFTERSHOCK_SHOW_ABILITY_ID)
        call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) * .96)
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Orc\\WarStomp\\WarStompCaster.mdl", GetUnitX(caster), GetUnitY(caster)))
    endfunction

    private function HandleSpellEffect takes unit caster, integer abilId returns nothing
        local integer level = GetUnitAbilityLevel(caster, AFTERSHOCK_ABILITY_ID)

        if level > 0 then
            // OER 判定该技能是否允许触发施法联动被动，同时检查余震内置冷却
            if OER(abilId) and YDWEGetUnitAbilityState(caster, AFTERSHOCK_SHOW_ABILITY_ID, 1) == 0 then
                call AftershockOnTriggerByUnit(caster, level)
            endif
        endif
    endfunction

    function AftershockOnSpellEffect takes nothing returns nothing
        call HandleSpellEffect(GetTriggerUnit(), GetSpellAbilityId())
    endfunction

    function AftershockOnInitializer takes nothing returns nothing
        call RegisterSpellEffectFunc("AftershockOnSpellEffect")
    endfunction

endscope
