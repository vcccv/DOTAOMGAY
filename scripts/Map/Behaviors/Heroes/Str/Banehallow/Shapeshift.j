
scope Shapeshift

    globals
        constant integer SKILL_INDEX_SHAPESHIFT = GetHeroSKillIndexBySlot(HERO_INDEX_BANEHALLOW, 4)

        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_AURA_DUMMY = 15
        private constant integer HY_KEY_BONUS_HP = 16
    endglobals

    private function OnExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\MarkOfChaos\\MarkOfChaosDone.mdl", caster, "origin"))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspirittarget.mdl", caster, "origin"))
        call UnitRemoveAbility(caster, 'A0ZC')
        call UnitRemoveAbility(caster, 'B00V')
        call UnitRemoveAbility(caster, 'A521')
        call RemoveUnit(LoadUnitHandle(HY, h, HY_KEY_AURA_DUMMY))
        call SetUnitNoLimitMoveSpeed(caster, 0)
        call UnitAddMaxLife(caster, -1 * LoadInteger(HY, h, HY_KEY_BONUS_HP))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        return false
    endfunction

    private function OnTransformReady takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_AURA_DUMMY)
        local integer bonusHp = LoadInteger(HY, h, HY_KEY_BONUS_HP)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\MarkOfChaos\\MarkOfChaosDone.mdl", caster, "origin"))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspirittarget.mdl", caster, "origin"))
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, 18 - 0.1, false)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnExpired))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_AURA_DUMMY, dummy)
        call SaveInteger(HY, h, HY_KEY_BONUS_HP, bonusHp)
        call SetUnitNoLimitMoveSpeed(caster, 650)
        set dummy = null
        set trig = null
        set caster = null
        return false
    endfunction

    private function ApplyShapeshift takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e01V', 0, 0, 0)
        local real duration = 18
        local real hp = GetWidgetLife(caster)
        local real extraMaxLife = 100 * GetUnitAbilityLevel(caster, GetSpellAbilityId())
        call UnitAddMaxLife(caster, R2I(extraMaxLife))
        call SaveInteger(HY, h, HY_KEY_BONUS_HP, R2I(extraMaxLife))
        call SetWidgetLife(caster, hp + extraMaxLife)
        call UnitAddPermanentAbility(dummy, 'A0ZC')
        call UnitApplyTimedLife(dummy, 'BTLF', duration)
        call TriggerRegisterTimerEvent(trig, .1, false)
        call TriggerAddCondition(trig, Condition(function OnTransformReady))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_AURA_DUMMY, dummy)
        set trig = null
        set caster = null
        set dummy = null
    endfunction

    // 变身
    function ShapeshiftOnSpellEffect takes nothing returns nothing
        if GetUnitTypeId(GetTriggerUnit()) != 'E015' then
            call ApplyShapeshift()
        endif
    endfunction

endscope
