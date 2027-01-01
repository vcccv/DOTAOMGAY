scope DeathPact

    globals
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_BONUS_DAMAGE = 10
        private constant integer HY_KEY_BONUS_LIFE = 11
    endglobals

    private function OnExpired takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real hp = GetWidgetLife(caster)
        local integer bonusDamage = LoadInteger(HY, h, HY_KEY_BONUS_DAMAGE)
        local integer bonusLife = LoadInteger(HY, h, HY_KEY_BONUS_LIFE)
        call SaveInteger(HY, GetHandleId(caster), 'a272', LoadInteger(HY, GetHandleId(caster), 'a272') - bonusDamage)
        call UnitUpdateCommonAttackDamageBonus(caster)
        call UnitAddMaxLife(caster, -1 * bonusLife)
        call SaveInteger(HY, GetHandleId(caster), 'h272', LoadInteger(HY, GetHandleId(caster), 'h272') - bonusLife)
        if LoadInteger(HY, GetHandleId(caster), 'a272') == 0 then
            call UnitRemoveAbility(caster, 'A1R0')
            call UnitRemoveAbility(caster, 'B0D5')
        endif
        call SetWidgetLife(caster, hp)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        return false
    endfunction

    private function Apply takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer level = GetUnitAbilityLevel(caster, 'A04Q')
        local real targetHp = GetWidgetLife(target)
        local real casterHp = GetWidgetLife(caster)
        local integer bonusDamage = R2I((.035 + .015 * level) * targetHp)
        local integer bonusLife = R2I((.35 + .15 * level) * targetHp)
        call SaveInteger(HY, h, HY_KEY_BONUS_DAMAGE, bonusDamage)
        call SaveInteger(HY, h, HY_KEY_BONUS_LIFE, bonusLife)
        call SaveInteger(HY, GetHandleId(caster), 'a272', LoadInteger(HY, GetHandleId(caster), 'a272') + bonusDamage)
        call UnitUpdateCommonAttackDamageBonus(caster)
        call SaveInteger(HY, GetHandleId(caster), 'h272', LoadInteger(HY, GetHandleId(caster), 'h272') + bonusLife)
        call UnitAddMaxLife(caster, bonusLife)
        call UnitAddPermanentAbility(caster, 'A1R0')
        call SetWidgetLife(target, 1)
        call UnitDamageTargetEx(caster, target, 2, 20)
        call UnitDamageTargetEx(caster, target, 1, 20)
        call UnitDamageTargetEx(caster, target, 3, 20)
        call SetWidgetLife(caster, casterHp + bonusLife)
        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\BloodElfSpellThiefBlood.mdl", target, "chest"))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterTimerEvent(trig, 35, false)
        call TriggerAddCondition(trig, Condition(function OnExpired))
        set caster = null
        set target = null
        set trig = null
    endfunction

    function DeathPactOnSpellEffect takes nothing returns nothing
        if GetWidgetLife(GetTriggerUnit()) > .5 and IsUnitCourier(GetSpellTargetUnit()) == false then
            call Apply()
        endif
    endfunction

endscope
