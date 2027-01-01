scope Bloodrage

    globals
        private constant integer HY_KEY_TARGET = 0
        private constant integer HY_KEY_IN_REENTRY = 0
        private constant integer HY_KEY_EXPIRE_TIME = 1
        private constant integer HY_KEY_AMP_RATIO = 10
    endglobals

    // 血怒对伤害管线的增伤判定在 DamageSystem.j 中统一执行，此处负责击杀/被杀回血及持续时间管理
    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit killer = null
        local real value
        if GetTriggerEventId() == EVENT_PLAYER_UNIT_DEATH then
            set killer = GetKillingUnit()
            if IsUnitDummy(killer) or IsUnitWard(killer) or GetUnitTypeId(killer) == 'e00E' then
                set killer = PlayerHeroes[GetPlayerId(GetOwningPlayer(killer))]
            endif
            if GetKillingUnit() == owner then
                if GetUnitAbilityLevel(owner, 'A44Y') > 0 then
                    if UnitAlive(owner) and IsUnitIllusion(GetTriggerUnit()) == false and IsUnitType(GetTriggerUnit(), UNIT_TYPE_STRUCTURE) == false and GetTriggerUnit() != Roshan then
                        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\HeroBloodElfBlood.mdl", owner, "overhead"))
                        call SetWidgetLife(owner, GetWidgetLife(owner) + GetUnitState(GetTriggerUnit(), UNIT_STATE_MAX_LIFE) * .2)
                    endif
                endif
            elseif GetTriggerUnit() == owner then
                if GetUnitAbilityLevel(owner, 'A44Y') > 0 then
                    set killer = GetKillingUnit()
                    if IsUnitDummy(killer) or IsUnitWard(killer) or GetUnitTypeId(killer) == 'e00E' then
                        set killer = PlayerHeroes[GetPlayerId(GetOwningPlayer(killer))]
                    endif
                    if IsUnitDeath(killer) == false and IsUnitIllusion(owner) == false and owner != Roshan and IsUnitType(killer, UNIT_TYPE_STRUCTURE) == false then
                        call DestroyEffect(AddSpecialEffectTarget("Objects\\Spawnmodels\\Human\\HumanBlood\\HeroBloodElfBlood.mdl", killer, "overhead"))
                        call SetWidgetLife(killer, GetWidgetLife(killer) + GetUnitState(owner, UNIT_STATE_MAX_LIFE) * .2)
                    endif
                    set killer = null
                endif
                call UnitRemoveAbility(owner, 'A44Y')
                call UnitRemoveAbility(owner, 'B44Y')
                call FlushChildHashtable(HY, h)
                call RemoveSavedHandle(ObjectHashTable, GetHandleId(owner), 'A2X9')
                call RemoveSavedReal(HY, GetHandleId(owner), 'A2X9')
                call DestroyTrigger(trig)
            endif
            set killer = null
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if LoadBoolean(HY, h, HY_KEY_IN_REENTRY) == false then
                call SaveBoolean(HY, h, HY_KEY_IN_REENTRY, true)
                set value = GetEventDamage() * LoadReal(HY, h, HY_KEY_AMP_RATIO)
                call UnitDamageTargetEx(GetEventDamageSource(), GetTriggerUnit(), 3, value)
                call SaveBoolean(HY, h, HY_KEY_IN_REENTRY, false)
            endif
        else
            set value = LoadReal(HY, h, HY_KEY_EXPIRE_TIME)
            if value < GetGameTime() or GetUnitAbilityLevel(owner, 'A44Y') == 0 then
                call UnitRemoveAbility(owner, 'A44Y')
                call UnitRemoveAbility(owner, 'B44Y')
                call FlushChildHashtable(HY, h)
                call RemoveSavedHandle(ObjectHashTable, GetHandleId(owner), 'A2X9')
                call RemoveSavedReal(HY, GetHandleId(owner), 'A2X9')
                call DestroyTrigger(trig)
            endif
        endif
        set trig = null
        set owner = null
        return false
    endfunction

    private function ApplyBloodrage takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local real duration = 8 + level
        local real ampRatio = .15 + .05 * level
        local trigger trig
        local integer h
        local real curAmpRatio
        if not UnitAlive(target) then
            set caster = null
            set target = null
            return
        endif
        if HaveSavedHandle(ObjectHashTable, GetHandleId(target), 'A2X9') then
            set trig = LoadTriggerHandle(ObjectHashTable, GetHandleId(target), 'A2X9')
            set h = GetHandleId(trig)
            set curAmpRatio = LoadReal(HY, h, HY_KEY_AMP_RATIO)
            if curAmpRatio != ampRatio then
                call SaveReal(HY, h, HY_KEY_AMP_RATIO, ampRatio)
                call SaveReal(HY, GetHandleId(target), 'A2X9', ampRatio)
            endif
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, .1, true)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveTriggerHandle(ObjectHashTable, GetHandleId(target), 'A2X9', trig)
            call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_DEATH)
            call TriggerAddCondition(trig, Condition(function OnUpdate))
            call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
            call SaveReal(HY, GetHandleId(target), 'A2X9', ampRatio)
            call SaveReal(HY, h, HY_KEY_AMP_RATIO, ampRatio)
        endif
        call UnitAddPermanentAbility(target, 'A44Y')
        call SetUnitAbilityLevel(target, 'A44Y', level)
        call SaveReal(HY, h, HY_KEY_EXPIRE_TIME, duration + GetGameTime())
        set trig = null
        set caster = null
        set target = null
    endfunction

    function BloodrageOnSpellEffect takes nothing returns nothing
        if IsUnitAlly(GetSpellTargetUnit(), GetOwningPlayer(GetTriggerUnit())) or not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyBloodrage()
        endif
    endfunction

endscope
