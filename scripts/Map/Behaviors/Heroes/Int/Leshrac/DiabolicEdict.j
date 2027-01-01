scope DiabolicEdict

    //***************************************************************************
    //*
    //*  恶魔敕令
    //*
    //***************************************************************************
    globals
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_DUMMY = 19
    endglobals

    private function DiabolicEdictTargetFilter takes nothing returns boolean
        return IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) and not IsUnitWard(GetFilterUnit()) and IsUnitDeath(GetFilterUnit()) == false and GetUnitAbilityLevel(GetFilterUnit(), 'Avul') == 0
    endfunction

    private function DiabolicEdictOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group g
        local unit target
        local real dist
        local real angle
        local real x
        local real y
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)

        if GetTriggerEvalCount(t) > 40 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set g = AllocationGroup(353)
            set TempUnit = caster
            call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 500, Condition(function DiabolicEdictTargetFilter))
            set target = GroupPickRandomUnit(g)
            if target == null then
                set dist = GetRandomReal(175, 400)
                set angle = GetRandomReal(0, 6)
                set x = GetUnitX(caster) + dist * Cos(angle)
                set y = GetUnitY(caster) + dist * Sin(angle)
                call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\SteamTank\\SteamTankImpact.mdl", x, y))
            else
                call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\SteamTank\\SteamTankImpact.mdl", target, "origin"))
                call UnitDamageTargetEx(dummy, target, 5, 12.5 * level)
            endif
            call DeallocateGroup(g)
        endif

        set target = null
        set g = null
        set t = null
        set caster = null
        set dummy = null
        return false
    endfunction

    function DiabolicEdictOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)

        if GetUnitTypeId(caster) == 'e00E' then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\RocketMissile\\RocketMissile.mdl", caster, "hand right"))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, 'A20T'))
        call TriggerRegisterTimerEvent(t, 0.25, true)
        call TriggerAddCondition(t, Condition(function DiabolicEdictOnTick))

        set t = null
        set caster = null
        set dummy = null
    endfunction

endscope
