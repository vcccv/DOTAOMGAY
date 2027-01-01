scope NetherWard

    globals
        private constant integer NETHER_WARD_ABILITY_ID = 'A09D'

        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_WARD = 19
    endglobals

    private function OnWardDamaged takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit ward = LoadUnitHandle(HY, h, HY_KEY_WARD)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call SetUnitAnimation(ward, "death")
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if IsUnitIdType(GetUnitTypeId(GetEventDamageSource()), UNIT_TYPE_HERO) then
                call SetUnitToReduceDamage(ward, GetEventDamage() - 1)
            else
                call SetUnitToReduceDamage(ward, GetEventDamage() - 0.25)
            endif
        endif

        set t = null
        set ward = null
        return false
    endfunction

    function NetherWardOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, NETHER_WARD_ABILITY_ID)
        local real x = CoordinateX50(GetSpellTargetX())
        local real y = CoordinateY50(GetSpellTargetY())
        local unit ward
        local integer unitId = 0
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        if level == 1 then
            set unitId = 'o00M'
        elseif level == 2 then
            set unitId = 'o00L'
        elseif level == 3 then
            set unitId = 'o00O'
        else
            set unitId = 'o00N'
        endif
        set ward = CreateUnit(GetTriggerPlayer(), unitId, x, y, 0)
        call TriggerRegisterDeathEvent(t, ward)
        call TriggerRegisterUnitEvent(t, ward, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(t, Condition(function OnWardDamaged))
        call SaveUnitHandle(HY, h, HY_KEY_WARD, ward)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SetUnitAbilityLevel(ward, 'A08T', level)
        call SetUnitAbilityLevel(ward, 'A0CF', level)
        call IssueImmediateOrderById(ward, 852512)
        call UnitApplyTimedLife(ward, 'BTLF', 30)

        set caster = null
        set ward = null
        set t = null
    endfunction

endscope
