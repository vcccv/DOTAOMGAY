scope Ravage

    //***************************************************************************
    //*
    //*  毁灭
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_RAVAGE = GetHeroSKillIndexBySlot(HERO_INDEX_TIDEHUNTER, 4)

        private constant integer HY_KEY_HIT_GROUP = 22
    endglobals

    private function OnGroupCleanup takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)

        call DeallocateGroup(LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)

        set trig = null
        return false
    endfunction

    private function ScheduleGroupCleanup takes group hitGroup returns nothing
        local trigger trig = CreateTrigger()

        call SaveGroupHandle(HY, GetHandleId(trig), HY_KEY_HIT_GROUP, hitGroup)
        call TriggerRegisterTimerEvent(trig, 10, false)
        call TriggerAddCondition(trig, Condition(function OnGroupCleanup))

        set trig = null
    endfunction

    function RavageOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer i = 1
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real tx
        local real ty
        local real damage
        local real dur
        local integer level = GetUnitAbilityLevel(caster, 'A29I')
        local group hitGroup = AllocationGroup(399)
        local real range = 1025

        if level == 1 then
            set dur = 2
            set damage = 225
        elseif level == 2 then
            set dur = 2.25
            set damage = 325
        elseif level == 3 then
            set dur = 2.5
            set damage = 425
        endif

        loop
            exitwhen i > 16
            set tx = sx + range * Cos(22.5 * i * bj_DEGTORAD)
            set ty = sy + range * Sin(22.5 * i * bj_DEGTORAD)
            call UnitSpellEffectImpale(caster, null, damage, dur, .52, sx, sy, tx, ty, 250, hitGroup, false, 775)
            set i = i + 1
        endloop

        call ScheduleGroupCleanup(hitGroup)
        set caster = null
        set hitGroup = null
    endfunction

endscope
