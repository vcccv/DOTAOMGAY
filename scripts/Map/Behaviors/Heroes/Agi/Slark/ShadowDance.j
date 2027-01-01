scope ShadowDance

    globals
        private constant integer HY_KEY_OWNER = 2
        private constant integer HY_KEY_CLOUD_DUMMY = 19
        private constant integer HY_KEY_NEUTRAL_LOCK_UNTIL = 414
        private constant integer HY_KEY_VISIBLE_TIME = 415
        private constant integer HY_KEY_HIDDEN_TIME = 416
    endglobals

    private function OnActiveUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local unit cloudDummy = LoadUnitHandle(HY, h, HY_KEY_CLOUD_DUMMY)
        if GetUnitAbilityLevel(caster, 'A1HX') == 0 then
            call KillUnit(cloudDummy)
            call UnitDecTruesightImmunityCount(caster)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call SetUnitX(cloudDummy, GetUnitX(caster))
            call SetUnitY(cloudDummy, GetUnitY(caster))
        endif
        set trig = null
        set caster = null
        set cloudDummy = null
        return false
    endfunction

    function ShadowDanceOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit cloudDummy = CreateUnit(GetOwningPlayer(caster), 'h0B1', GetUnitX(caster), GetUnitY(caster), 0)
        local integer level = GetUnitAbilityLevel(caster, 'A1IN')
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer duration = 3
        call UnitDodgeMissile(caster)
        if level > 1 then
            set duration = 4
        endif
        call CXX(caster, 'A1HW', 1, duration)
        call CXX(caster, 'A1HX', 1, duration)
        call UnitIncTruesightImmunityCount(caster)
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerAddCondition(trig, Condition(function OnActiveUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CLOUD_DUMMY, cloudDummy)
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, caster)
        set caster = null
        set cloudDummy = null
        set trig = null
    endfunction

    private function OnPassiveUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local player enemyPlayer
        local integer level = GetUnitAbilityLevel(owner, 'A1IN')
        local real now = GetGameTime()
        local real visibleTime = LoadReal(HY, h, HY_KEY_VISIBLE_TIME)
        local real hiddenTime = LoadReal(HY, h, HY_KEY_HIDDEN_TIME)
        local integer regenRatio
        if IsUnitDeath(owner) then
            set trig = null
            set owner = null
            return false
        endif
        if IsPlayerSentinel(GetOwningPlayer(owner)) then
            set enemyPlayer = ScourgePlayers[1]
        else
            set enemyPlayer = SentinelPlayers[1]
        endif
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED and GetOwningPlayer(GetEventDamageSource()) == NeutralCreepPlayer then
            if GetUnitAbilityLevel(owner, 'A1IE') > 0 then
                call UnitRemoveAbility(owner, 'A1IE')
                call UnitRemoveAbility(owner, 'B0C9')
            endif
            if GetUnitAbilityLevel(owner, 'A1IF') > 0 then
                call UnitRemoveAbility(owner, 'A1IF')
                call UnitRemoveAbility(owner, 'B0C9')
            endif
            if GetUnitAbilityLevel(owner, 'A1IG') > 0 then
                call UnitRemoveAbility(owner, 'A1IG')
                call UnitRemoveAbility(owner, 'B0C9')
            endif
            call SaveReal(HY, h, HY_KEY_NEUTRAL_LOCK_UNTIL, (now + 2) * 1.)
            set trig = null
            set owner = null
            set enemyPlayer = null
            return false
        endif
        if LoadReal(HY, h, HY_KEY_NEUTRAL_LOCK_UNTIL) > now then
            set trig = null
            set owner = null
            set enemyPlayer = null
            return false
        endif
        if (IsUnitVisibleToPlayer(owner, enemyPlayer) and GetUnitAbilityLevel(owner, 'A1HX') == 0) or IsUnitBroken(owner) then
            set hiddenTime = 0
            if GetUnitAbilityLevel(owner, 'A1IE') > 0 or GetUnitAbilityLevel(owner, 'A1IF') > 0 or GetUnitAbilityLevel(owner, 'A1IG') > 0 then
                set visibleTime = visibleTime + .1
                if visibleTime > .4 then
                    set visibleTime = 0
                    if GetUnitAbilityLevel(owner, 'A1IE') > 0 then
                        call UnitRemoveAbility(owner, 'A1IE')
                        call UnitRemoveAbility(owner, 'B0C9')
                    endif
                    if GetUnitAbilityLevel(owner, 'A1IF') > 0 then
                        call UnitRemoveAbility(owner, 'A1IF')
                        call UnitRemoveAbility(owner, 'B0C9')
                    endif
                    if GetUnitAbilityLevel(owner, 'A1IG') > 0 then
                        call UnitRemoveAbility(owner, 'A1IG')
                        call UnitRemoveAbility(owner, 'B0C9')
                    endif
                endif
            endif
            call SaveReal(HY, h, HY_KEY_VISIBLE_TIME, visibleTime * 1.)
            call SaveReal(HY, h, HY_KEY_HIDDEN_TIME, hiddenTime * 1.)
        elseif (IsUnitVisibleToPlayer(owner, enemyPlayer) == false or GetUnitAbilityLevel(owner, 'A1HX') > 0) and not IsUnitBroken(owner) then
            set visibleTime = 0
            if GetUnitAbilityLevel(owner, 'A1IE' - 1 + level) == 0 then
                set hiddenTime = hiddenTime + .1
                if hiddenTime > .4 then
                    set hiddenTime = 0
                    if level == 1 then
                        if GetUnitAbilityLevel(owner, 'A1IE') == 0 then
                            call UnitAddPermanentAbility(owner, 'A1IE')
                            call UnitMakeAbilityPermanent(owner, true, 'A1I7')
                            call UnitMakeAbilityPermanent(owner, true, 'A1I8')
                        endif
                    endif
                    if level == 2 then
                        if GetUnitAbilityLevel(owner, 'A1IE') > 0 then
                            call UnitRemoveAbility(owner, 'A1IE')
                            call UnitRemoveAbility(owner, 'B0C9')
                        endif
                        if GetUnitAbilityLevel(owner, 'A1IF') == 0 then
                            call UnitAddPermanentAbility(owner, 'A1IF')
                            call UnitMakeAbilityPermanent(owner, true, 'A1I7')
                            call UnitMakeAbilityPermanent(owner, true, 'A1I9')
                        endif
                    endif
                    if level == 3 then
                        if GetUnitAbilityLevel(owner, 'A1IE') > 0 then
                            call UnitRemoveAbility(owner, 'A1IE')
                            call UnitRemoveAbility(owner, 'B0C9')
                        endif
                        if GetUnitAbilityLevel(owner, 'A1IF') > 0 then
                            call UnitRemoveAbility(owner, 'A1IF')
                            call UnitRemoveAbility(owner, 'B0C9')
                        endif
                        if GetUnitAbilityLevel(owner, 'A1IG') == 0 then
                            call UnitAddPermanentAbility(owner, 'A1IG')
                            call UnitMakeAbilityPermanent(owner, true, 'A1I7')
                            call UnitMakeAbilityPermanent(owner, true, 'A1IA')
                        endif
                    endif
                endif
            elseif IsUnitDeath(owner) == false then
                set regenRatio = 2 + level
                call SetWidgetLife(owner, GetWidgetLife(owner) + GetUnitState(owner, UNIT_STATE_MAX_LIFE) / 1000 * regenRatio)
            endif
            call SaveReal(HY, h, HY_KEY_VISIBLE_TIME, visibleTime * 1.)
            call SaveReal(HY, h, HY_KEY_HIDDEN_TIME, hiddenTime * 1.)
        endif
        set trig = null
        set owner = null
        set enemyPlayer = null
        return false
    endfunction

    function ShadowDanceOnLearn takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = GetTriggerUnit()
        call SaveReal(HY, h, HY_KEY_VISIBLE_TIME, .0)
        call SaveReal(HY, h, HY_KEY_HIDDEN_TIME, .0)
        call SaveReal(HY, h, HY_KEY_NEUTRAL_LOCK_UNTIL, GetGameTime())
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, owner)
        call TriggerRegisterTimerEvent(trig, .1, true)
        call TriggerRegisterUnitEvent(trig, owner, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnPassiveUpdate))
        set trig = null
        set owner = null
    endfunction

endscope
