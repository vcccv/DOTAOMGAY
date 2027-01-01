
scope AdaptiveStrike

    globals
        constant integer SKILL_INDEX_ADAPTIVE_STRIKE = GetHeroSKillIndexBySlot(HERO_INDEX_MORPHLING, 2)

        private constant integer HY_KEY_DUMMY = 0
        private constant integer HY_KEY_STUN_DURATION = 0
    endglobals

    private function OnProjectileHit takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == LoadUnitHandle(HY, h, HY_KEY_DUMMY) then
                call CommonUnitAddStun(GetTriggerUnit(), LoadReal(HY, h, HY_KEY_STUN_DURATION), false)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        return false
    endfunction

    private function ApplyAdaptiveStrike takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0G6')
        local integer mainAttr
        local integer attrValue
        local real damage
        local unit dummy
        local trigger trig
        local integer h

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        if IsUnitWard(caster) then
            set caster = PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))]
        endif
        set mainAttr = GetHeroMainAttributesType(caster)
        if mainAttr == HERO_ATTRIBUTE_INT then
            set attrValue = GetHeroInt(caster, true)
        elseif mainAttr == HERO_ATTRIBUTE_AGI then
            set attrValue = GetHeroAgi(caster, true)
        elseif mainAttr == HERO_ATTRIBUTE_STR then
            set attrValue = GetHeroStr(caster, true)
        endif
        set damage = attrValue * (1. + .25 * level) + 40. + 20. * level
        set dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0.)
        call UnitAddAbility(dummy, 'A33K')
        call SetUnitAbilityLevel(dummy, 'A33K', level)
        if IssueTargetOrderById(dummy, 852095, target) then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, 3.5, false)
            call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
            call TriggerAddCondition(trig, Condition(function OnProjectileHit))
            call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
            call SaveReal(HY, h, HY_KEY_STUN_DURATION, .8 + .2 * level)
            set trig = null
        endif
        call CommonTextTag("|c001ce6b9+" + I2S(R2I(damage)) + "|r", 1, target, .023, 255, 255, 255, 216)
        call UnitDamageTargetEx(caster, target, 1, damage)
        set caster = null
        set dummy = null
        set target = null
    endfunction

    // 变体攻击
    function AdaptiveStrikeOnSpellEffect takes nothing returns nothing
        if GetUnitTypeId(GetSpellTargetUnit()) != 'n00L' and not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyAdaptiveStrike()
        endif
    endfunction

endscope
