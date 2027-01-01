scope UnstableCurrent

    globals
        private constant integer HY_KEY_OWNER = 2
    endglobals

    private function IsTriggerableSpell takes integer abilId returns boolean
        return abilId != 'A09V' and abilId != 'A026' and abilId != 'A0LZ' and abilId != 'A0OI' and abilId != 'A0DY' and abilId != 'A1WB' and abilId != 'AHfa'
    endfunction

    private function ApplyPunishDebuff takes unit owner, unit originUnit, unit target, integer level returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(owner), 'e00E', GetUnitX(originUnit), GetUnitY(originUnit), 0)
        call UnitAddPermanentAbility(dummy, 'A1AK')
        call SetUnitAbilityLevel(dummy, 'A1AK', level)
        call IssueTargetOrderById(dummy, 852119, target)
        call UnitAddPermanentAbility(dummy, 'A18D')
        call SetUnitAbilityLevel(dummy, 'A18D', level)
        call IssueTargetOrderById(dummy, 852111, target)
        set dummy = null
    endfunction

    private function OnSpellEffect takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer level
        if GetSpellTargetUnit() == owner and not IsUnitBroken(owner) and IsTriggerableSpell(GetSpellAbilityId()) and IsUnitAlly(GetTriggerUnit(), GetOwningPlayer(owner)) == false and IsUnitType(GetTriggerUnit(), UNIT_TYPE_HERO) then
            set level = GetUnitAbilityLevel(owner, 'P283')
            call ApplyPunishDebuff(owner, owner, GetTriggerUnit(), level)
        endif
        set trig = null
        set owner = null
        return false
    endfunction

    function UnstableCurrentOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnSpellEffect))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        set owner = null
        set trig = null
    endfunction

endscope
