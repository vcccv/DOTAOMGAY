scope FadeBolt

    //***************************************************************************
    //*
    //*  弱化能流
    //*
    //***************************************************************************
    globals
        private unit NextBounceTarget
        private unit CurrentBounceTarget
        private group BounceHitGroup
        private real BestBounceDist

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_HIT_GROUP = 187
    endglobals

    private function ApplyFadeBoltDebuff takes unit caster, unit target, integer level returns nothing
        local integer debuffAbilityId

        if IsUnitType(target, UNIT_TYPE_HERO) then
            if level == 1 then
                set debuffAbilityId = 'A27W'
            elseif level == 2 then
                set debuffAbilityId = 'A286'
            elseif level == 3 then
                set debuffAbilityId = 'A285'
            else
                set debuffAbilityId = 'A287'
            endif
        else
            if level == 1 then
                set debuffAbilityId = 'A291'
            elseif level == 2 then
                set debuffAbilityId = 'A28Z'
            elseif level == 3 then
                set debuffAbilityId = 'A292'
            else
                set debuffAbilityId = 'A290'
            endif
        endif

        call CXX(target, debuffAbilityId, 1, 10)
        call PlaySoundAtPosition(snd_FadeBolt, GetUnitX(target), GetUnitY(target))
    endfunction

    private function FindNextFadeBoltTargetEnum takes nothing returns nothing
        local unit candidate = GetEnumUnit()
        local real dist

        if IsUnitInGroup(candidate, BounceHitGroup) == false then
            set dist = GetUnitDistanceEx(candidate, CurrentBounceTarget)
            if dist < BestBounceDist then
                set BestBounceDist = dist
                set NextBounceTarget = candidate
            endif
        endif

        set candidate = null
    endfunction

    private function FadeBoltBounceOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local group g = AllocationGroup(459)

        call GroupAddUnit(hitGroup, target)
        call ApplyFadeBoltDebuff(caster, target, LoadInteger(HY, h, HY_KEY_LEVEL))
        set TempUnit = caster
        set NextBounceTarget = null
        set CurrentBounceTarget = target
        set BounceHitGroup = hitGroup
        set BestBounceDist = 999999
        call GroupEnumUnitsInArea(g, x, y, 440, Condition(function DSX))
        call ForGroup(g, function FindNextFadeBoltTargetEnum)
        call DeallocateGroup(g)

        if NextBounceTarget == null or GetTriggerEvalCount(t) > 26 then
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set target = NextBounceTarget
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        endif

        set g = null
        set t = null
        set caster = null
        set target = null
        set hitGroup = null
        return false
    endfunction

    private function CastFadeBolt takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local group hitGroup = AllocationGroup(460)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))

        call PlaySoundAtPosition(snd_FadeBolt, GetUnitX(caster), GetUnitY(caster))
        call UnitAddPermanentAbility(dummy, 'A284')
        call SetUnitAbilityLevel(dummy, 'A284', GetUnitAbilityLevel(caster, 'A27G'))
        call IssueTargetOrderById(dummy, 852119, target)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, hitGroup)
        call TriggerRegisterTimerEvent(t, 0.25, true)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call TriggerAddCondition(t, Condition(function FadeBoltBounceOnTick))

        set caster = null
        set target = null
        set t = null
        set dummy = null
        set hitGroup = null
    endfunction

    function FadeBoltOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call CastFadeBolt()
        endif
    endfunction

endscope
