scope DeathPulse

    //***************************************************************************
    //*
    //*  死亡脉冲
    //*
    //***************************************************************************
    globals
        // 与 war3map.j 共享弹道命中回调 YJI 约定的 HY 键
        private constant integer HY_KEY_MISSILE_DAMAGE = 20
        private constant integer HY_KEY_MISSILE_HEAL = 21
    endglobals

    private function LaunchDeathPulseMissile takes nothing returns nothing
        local trigger t = LaunchMissileDummyById(TempUnit, GetEnumUnit(), 'h00W', "YJI", 400, false, true)
        local integer h = GetHandleId(t)

        call SaveReal(HY, h, HY_KEY_MISSILE_DAMAGE, TempReal1 * 1.)
        call SaveReal(HY, h, HY_KEY_MISSILE_HEAL, TempReal2 * 1.)

        set t = null
    endfunction

    private function DeathPulseFilterAndLaunchEnum takes nothing returns nothing
        local unit target = GetEnumUnit()

        if IsUnitVisibleToPlayer(target, GetOwningPlayer(TempUnit)) or (IsUnitFogged(target, GetOwningPlayer(TempUnit)) and IsUnitCloaked(target) == false) then
            call LaunchDeathPulseMissile()
        endif

        set target = null
    endfunction

    function DeathPulseOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(367)
        local integer level = GetUnitAbilityLevel(caster, 'A05V')
        local real radius = 475
        local real damage = 0

        if level == 1 then
            set damage = 125
        elseif level == 2 then
            set damage = 175
        elseif level == 3 then
            set damage = 225
        elseif level == 4 then
            set damage = 275
        endif

        set TempUnit = caster
        set TempReal1 = damage
        set TempReal2 = 50 + 20 * level
        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), radius, Condition(function FVX))
        call GroupRemoveUnit(g, caster)
        call ForGroup(g, function DeathPulseFilterAndLaunchEnum)
        call DeallocateGroup(g)
        call SetWidgetLife(caster, GetWidgetLife(caster) + TempReal2)

        set caster = null
        set g = null
    endfunction

endscope
