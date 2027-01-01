
scope GhostWalk

    globals
        constant integer SKILL_INDEX_GHOST_WALK = GetHeroSKillIndexBySlot(HERO_INDEX_INVOKER_QUAS, 2)

        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_AURA_DUMMY = 19
    endglobals

    private function OnTrackTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit auraDummy = LoadUnitHandle(HY, h, HY_KEY_AURA_DUMMY)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        if GetUnitAbilityLevel(caster, 'B08X') == 0 then
            call ToggleSkill.SetState(caster, 'Z605', false)
            call KillUnit(auraDummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call SetUnitX(auraDummy, GetUnitX(caster))
            call SetUnitY(auraDummy, GetUnitY(caster))
        endif
        set trig = null
        set auraDummy = null
        set caster = null
        return false
    endfunction

    // 幽灵漫步
    function GhostWalkOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit auraDummy = CreateUnit(GetOwningPlayer(caster), 'e01V', GetUnitX(caster), GetUnitY(caster), 0)
        local integer level = GetUnitAbilityLevel(caster, 'Z605')
        call UnitAddPermanentAbility(auraDummy, 'QH50')
        call SetUnitAbilityLevel(auraDummy, 'QH50', level)
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerAddCondition(trig, Condition(function OnTrackTick))
        call SaveUnitHandle(HY, h, HY_KEY_AURA_DUMMY, auraDummy)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call ToggleSkill.SetState(caster, 'Z605', true)
        set trig = null
        set caster = null
        set auraDummy = null
    endfunction

endscope
