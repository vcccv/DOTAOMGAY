
scope FeralImpulse

    globals
        constant integer SKILL_INDEX_FERAL_IMPULSE = GetHeroSKillIndexBySlot(HERO_INDEX_BANEHALLOW, 3)

        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_AURA_DUMMY = 19
        private constant integer HY_KEY_OWNER_DUMMY = 219
    endglobals

    private function OnAuraDummyTrack takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_AURA_DUMMY)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        if dummy != null and GetUnitTypeId(dummy) == 'e01V' then
            if IsUnitDeath(owner) == false then
                call SetUnitX(dummy, GetUnitX(owner))
                call SetUnitY(dummy, GetUnitY(owner))
            endif
        endif
        set trig = null
        set dummy = null
        set owner = null
        return false
    endfunction

    // 野性驱使
    function FeralImpulseOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(owner, 'A03E')
        local unit dummy
        local trigger trig
        local integer h
        if level == 1 then
            set dummy = CreateUnit(GetOwningPlayer(owner), 'e01V', 0, 0, 0)
            call UnitAddPermanentAbility(dummy, 'A0ZJ')
            call SaveUnitHandle(HY, GetHandleId(owner), HY_KEY_OWNER_DUMMY, dummy)
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerAddCondition(trig, Condition(function OnAuraDummyTrack))
            call TriggerRegisterTimerEvent(trig, .2, true)
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
            call SaveUnitHandle(HY, h, HY_KEY_AURA_DUMMY, dummy)
            set trig = null
        else
            set dummy = LoadUnitHandle(HY, GetHandleId(owner), HY_KEY_OWNER_DUMMY)
        endif
        if level == 2 then
            call UnitRemoveAbility(dummy, 'A0ZJ')
            call UnitAddPermanentAbility(dummy, 'A0ZI')
            call UnitRemoveAbility(owner, 'B09B')
        elseif level == 3 then
            call UnitRemoveAbility(dummy, 'A0ZJ')
            call UnitRemoveAbility(dummy, 'A0ZI')
            call UnitRemoveAbility(owner, 'B09A')
            call UnitRemoveAbility(owner, 'B09B')
            call UnitAddPermanentAbility(dummy, 'A0ZH')
        elseif level == 4 then
            call UnitRemoveAbility(dummy, 'A0ZJ')
            call UnitRemoveAbility(dummy, 'A0ZI')
            call UnitRemoveAbility(dummy, 'A0ZH')
            call UnitRemoveAbility(owner, 'B097')
            call UnitRemoveAbility(owner, 'B09A')
            call UnitRemoveAbility(owner, 'B09B')
            call UnitAddPermanentAbility(dummy, 'A0ZG')
        endif
        set owner = null
        set dummy = null
    endfunction

endscope
