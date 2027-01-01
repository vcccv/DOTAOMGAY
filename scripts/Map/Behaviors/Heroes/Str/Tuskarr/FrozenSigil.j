scope FrozenSigil

    //***************************************************************************
    //*
    //*  冰封魔印
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_FROZEN_SIGIL = GetHeroSKillIndexBySlot(HERO_INDEX_TUSKARR, 3)

        private constant integer HY_KEY_SIGIL_REF = 0
        private constant integer HY_KEY_SIGIL = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_OWNER = 17

        private integer auraAbilId
        private integer auraBuffId
    endglobals

    private function OnSigilDamaged takes nothing returns boolean
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if IsUnitType(GetEventDamageSource(), UNIT_TYPE_HERO) == false then
                call EAA(GetTriggerUnit(), GetEventDamage() - 0.25)
            else
                call EAA(GetTriggerUnit(), GetEventDamage() - 1)
            endif
        elseif GetTriggerEventId() == EVENT_UNIT_DEATH then
            call DestroyTrigger(GetTriggeringTrigger())
        endif
        return false
    endfunction

    private function RegisterSigilDamage takes unit sigil returns nothing
        local trigger trig = CreateTrigger()

        call TriggerRegisterUnitEvent(trig, sigil, EVENT_UNIT_DAMAGED)
        call TriggerRegisterUnitEvent(trig, sigil, EVENT_UNIT_DEATH)
        call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_SIGIL_REF, sigil)
        call TriggerAddCondition(trig, Condition(function OnSigilDamaged))
        set trig = null
    endfunction

    private function ApplyAuraFilter takes nothing returns boolean
        local unit target = GetFilterUnit()

        if IsUnitEnemy(target, TempPlayer) and IsAliveNotStrucNotWard(target) and IsUnitMagicImmune(target) == false then
            call UnitAddAbilityToTimed(target, auraAbilId, 1, 2, auraBuffId)
        endif
        set target = null
        return false
    endfunction

    private function OnAuraTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit sigil = LoadUnitHandle(HY, h, HY_KEY_SIGIL)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local group g
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)

        if GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
            if GetTriggerEvalCount(trig) == 1 then
                call IssueTargetOrderById(sigil, 851986, owner)
                call TriggerRegisterDeathEvent(trig, sigil)
            endif
            set TempPlayer = GetOwningPlayer(sigil)
            if level == 1 then
                set auraAbilId = 'A3JT'
                set auraBuffId = 'B0DT'
            elseif level == 2 then
                set auraAbilId = 'A3JU'
                set auraBuffId = 'B0DU'
            elseif level == 3 then
                set auraAbilId = 'A3JV'
                set auraBuffId = 'B0DS'
            elseif level == 4 then
                set auraAbilId = 'A3JW'
                set auraBuffId = 'B0DR'
            endif

            set g = AllocationGroup(456)
            call GroupEnumUnitsInArea(g, GetUnitX(sigil), GetUnitY(sigil), 1200, Condition(function ApplyAuraFilter))
            call DeallocateGroup(g)
            set g = null
        else
            call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\FrostWyrmMissile\\FrostWyrmMissile.mdl", GetUnitX(sigil), GetUnitY(sigil)))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        set sigil = null
        set owner = null
        return false
    endfunction

    private function StartSigilAura takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call TriggerAddCondition(trig, Condition(function OnAuraTick))
        call TriggerRegisterTimerEvent(trig, .2, true)
        call SaveUnitHandle(HY, h, HY_KEY_SIGIL, GetSummonedUnit())
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, GetSummoningUnit())
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(GetSummoningUnit(), 'A1YR'))
        set trig = null
    endfunction

    private function OnUnitSummon takes nothing returns boolean
        local integer unitTypeId = GetUnitTypeId(GetSummonedUnit())

        if unitTypeId == 'o01J' or unitTypeId == 'o01K' or unitTypeId == 'o01L' or unitTypeId == 'o01M' then
            call RegisterSigilDamage(GetSummonedUnit())
            call StartSigilAura()
        endif
        return false
    endfunction

    function FrozenSigilOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()

        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SUMMON)
        call TriggerAddCondition(trig, Condition(function OnUnitSummon))
        set trig = null
    endfunction

endscope
