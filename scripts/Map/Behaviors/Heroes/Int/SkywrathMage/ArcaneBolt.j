scope ArcaneBolt

    globals
        private constant integer HY_KEY_LEVEL = 0
    endglobals

    function ArcaneBoltOnMissileHit takes nothing returns nothing
        local unit caster = TempUnit
        local unit target = MissileHitTargetUnit
        local integer level = LoadInteger(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_LEVEL)
        local integer statValue = 0
        local real damage
        if IsUnitType(caster, UNIT_TYPE_HERO) then
            set statValue = GerHeroMainAttributesValue(caster)
        endif
        if GetUnitAbilityLevel(target, 'A3E9') == 1 and IsUnitMagicImmune(caster) == false then
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
            call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
            call SaveInteger(OtherHashTable2, 'A3E9', 0, level)
            call ExecuteFunc("ArcaneBoltOnReflect")
        endif
        if statValue == 0 then
            set statValue = GerHeroMainAttributesValue(PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))])
        endif
        set damage = 40 + 20 * level + 1.6 * statValue
        call UnitDamageTargetEx(caster, target, 1, damage)
        set caster = null
        set target = null
    endfunction

    private function Launch takes unit caster, unit target, integer level returns nothing
        call SaveInteger(HY, GetHandleId(LaunchMissileDummyById(caster, target, 'h0DQ', "ArcaneBoltOnMissileHit", 500, false, true)), HY_KEY_LEVEL, level)
    endfunction

    function ArcaneBoltOnReflect takes nothing returns nothing
        call PlayLotusReflectEffect(LoadUnitHandle(OtherHashTable2, 'A3E9', 0))
        if UnitHasSpellShield(LoadUnitHandle(OtherHashTable2, 'A3E9', 1)) == false then
            call Launch(LoadUnitHandle(OtherHashTable2, 'A3E9', 0), LoadUnitHandle(OtherHashTable2, 'A3E9', 1), LoadInteger(OtherHashTable2, 'A3E9', 0))
        endif
        call FlushChildHashtable(OtherHashTable2, 'A3E9')
    endfunction

    function ArcaneBoltOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call Launch(GetTriggerUnit(), GetSpellTargetUnit(), GetUnitAbilityLevel(GetTriggerUnit(), GetSpellAbilityId()))
        endif
    endfunction

endscope
