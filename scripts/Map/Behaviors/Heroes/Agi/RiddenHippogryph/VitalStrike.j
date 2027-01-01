scope VitalStrike

    globals
        private constant integer HY_KEY_MISSILE_UNIT = 45
        private constant integer HY_KEY_MISSILE_EFFECT = '00fx'
    endglobals

    function VitalStrikeOnMissileHit takes nothing returns nothing
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local real damage = 100 + 60 * GetUnitAbilityLevel(caster, 'A45W')
        if GetWidgetLife(target) < GetUnitState(target, UNIT_STATE_MAX_LIFE) / 2 then
            set damage = damage / 2
        endif
        call DestroyEffect(LoadEffectHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_MISSILE_EFFECT))
        call UnitDamageTargetEx(caster, target, 3, damage)
        set caster = null
        set target = null
    endfunction

    function VitalStrikeOnSpellEffect takes nothing returns nothing
        local trigger t = null
        local unit missile = null
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            set t = LaunchMissileDummyById(GetTriggerUnit(), GetSpellTargetUnit(), 'h077', "VitalStrikeOnMissileHit", 1500, true, true)
            set missile = LoadUnitHandle(HY, GetHandleId(t), HY_KEY_MISSILE_UNIT)
            call SaveEffectHandle(HY, GetHandleId(t), HY_KEY_MISSILE_EFFECT, AddSpecialEffectTarget("Abilities\\Spells\\Undead\\DeathCoil\\DeathCoilMissile.mdl", missile, "origin"))
            set t = null
            set missile = null
        endif
    endfunction

endscope
