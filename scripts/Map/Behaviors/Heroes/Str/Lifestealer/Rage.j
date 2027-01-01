scope Rage

    globals
        private constant integer HY_KEY_CASTER = 14
    endglobals

    private function OnExpire takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        call ResetUnitVertexColor(caster)
        call UnitRemoveAbility(caster, 'A0SR')
        call UnitRemoveAbility(caster, 'A0ST')
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)
        set t = null
        set caster = null
        return false
    endfunction

    function RageOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0T2')
        call SetUnitVertexColorEx(caster, 0, 0, 0, -1)
        call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'A0ST', false)
        call UnitAddPermanentAbility(caster, 'A0ST')
        call UnitAddPermanentAbility(caster, 'A0SR')
        call SetUnitAbilityLevel(caster, 'A0SR', level)
        call UnitDispelBuffs(caster, false)
        call UnitDispelDisarmBuff(caster)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TriggerRegisterTimerEvent(t, 2 + level, false)
        call TriggerAddCondition(t, Condition(function OnExpire))
        set caster = null
        set t = null
    endfunction

endscope
