scope TestOfFaith

    //***************************************************************************
    //*
    //*  忠诚考验
    //*
    //***************************************************************************
    globals
        private constant integer HT_KEY_TARGET = 0
        private constant integer HT_KEY_DEST_X = 0
        private constant integer HT_KEY_DEST_Y = 1

        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_TARGET = 1
        private constant integer HY_KEY_EFFECT = 32
    endglobals

    private function TestOfFaithTeleportOnExpire takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET)

        if GetUnitAbilityLevel(target, 'A3KA') == 1 then
            call SetUnitX(target, LoadReal(ObjectHashTable, h, HT_KEY_DEST_X))
            call SetUnitY(target, LoadReal(ObjectHashTable, h, HT_KEY_DEST_Y))
        endif
        call UnitRemoveAbility(target, 'A3KA')
        call FlushChildHashtable(ObjectHashTable, h)
        call DestroyTrigger(t)

        set t = null
        set target = null
        return false
    endfunction

    private function StartHeroTeleport takes unit target, real destX, real destY, integer level returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer timeout = 7 - level

        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, target)
        call UnitAddPermanentAbility(target, 'A3KA')
        call SaveReal(ObjectHashTable, h, HT_KEY_DEST_X, destX)
        call SaveReal(ObjectHashTable, h, HT_KEY_DEST_Y, destY)
        call TriggerRegisterTimerEvent(t, timeout, false)
        call TriggerAddCondition(t, Condition(function TestOfFaithTeleportOnExpire))

        set t = null
    endfunction

    private function OwnCreepFilter takes nothing returns boolean
        return IsUnitDeath(GetFilterUnit()) == false and not IsUnitDummy(GetFilterUnit()) and not IsUnitWard(GetFilterUnit()) and IsUnitIdType(GetUnitTypeId(GetFilterUnit()), UNIT_TYPE_HERO) == false
    endfunction

    private function TestOfFaithRecallUnitOnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call SetUnitPosition(target, GetUnitX(caster) + GetRandomReal(50, 100) * Cos(GetRandomReal(0, 359) * bj_DEGTORAD), GetUnitY(caster) + GetRandomReal(50, 100) * Sin(GetRandomReal(0, 359) * bj_DEGTORAD))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set caster = null
        set target = null
        set t = null
        return false
    endfunction

    private function StartUnitRecallToCaster takes unit caster, unit target returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer timeout = 7 - GetUnitAbilityLevel(caster, 'A0LV')

        call TriggerRegisterTimerEvent(t, timeout, false)
        call TriggerRegisterDeathEvent(t, caster)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerAddCondition(t, Condition(function TestOfFaithRecallUnitOnEvent))
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("effects\\Test_of_Faith_FX.mdx", target, "overhead"))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)

        set t = null
    endfunction

    function TestOfFaithTeleportOnSpellEffect takes nothing returns nothing
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local player targetPlayer = GetOwningPlayer(target)
        local integer level = GetUnitAbilityLevel(caster, 'A2MC')
        local real destX
        local real destY
        local group g
        local unit first

        if IsPlayerSentinel(targetPlayer) then
            set destX = GetRectCenterX(gg_rct_SentinelRevivalPoint)
            set destY = GetRectCenterY(gg_rct_SentinelRevivalPoint)
        else
            set destX = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
            set destY = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
        endif

        if IsUnitType(target, UNIT_TYPE_HERO) and targetPlayer != GetOwningPlayer(caster) then
            // 共享 HY 键 80（禁止传送状态）与 139（玩家禁用帮助）
            if LoadBoolean(HY, GetHandleId(target), 80) then
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n036'))
            elseif LoadBoolean(HY, GetHandleId(targetPlayer), 139) == false then
                call StartHeroTeleport(target, destX, destY, level)
            else
                call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n038'))
            endif
        elseif target == caster then
            set g = AllocationGroup(141)
            set TempUnit = caster
            call GroupEnumUnitsOfPlayer(g, GetOwningPlayer(caster), Condition(function OwnCreepFilter))
            loop
                set first = FirstOfGroup(g)
                exitwhen first == null
                call StartUnitRecallToCaster(caster, first)
                call GroupRemoveUnit(g, first)
            endloop
            call DeallocateGroup(g)
            set g = null
        else
            call SetUnitX(target, destX)
            call SetUnitY(target, destY)
        endif

        set targetPlayer = null
        set target = null
        set caster = null
    endfunction

    private function DealTestOfFaithDamage takes unit caster, unit target returns nothing
        local integer level = GetUnitAbilityLevel(caster, 'A0LV')
        local integer damage = 0

        if level == 4 then
            set damage = GetRandomInt(275, 400)
        elseif level == 3 then
            set damage = GetRandomInt(225, 300)
        elseif level == 2 then
            set damage = GetRandomInt(125, 200)
        elseif level == 1 then
            set damage = GetRandomInt(75, 150)
        endif

        call UnitDamageTargetEx(caster, target, 3, damage)
        call CommonTextTag(I2S(damage), 1, target, 0.023, 255, 255, 0, 216)
    endfunction

    private function TestOfFaithDamageOnDelay takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)

        call DealTestOfFaithDamage(LoadUnitHandle(HY, h, HY_KEY_CASTER), LoadUnitHandle(HY, h, HY_KEY_TARGET))
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)

        set t = null
    endfunction

    function TestOfFaithOnSpellEffect takes nothing returns nothing
        local timer t
        local integer h

        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            set t = CreateTimer()
            set h = GetHandleId(t)
            call TimerStart(t, 0, false, function TestOfFaithDamageOnDelay)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, GetTriggerUnit())
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, GetSpellTargetUnit())
            set t = null
        endif
    endfunction

    function TestOfFaithOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()

        if GetUnitAbilityLevel(owner, 'A2MC') == 0 then
            call UnitAddPermanentAbility(owner, 'A2MC')
        endif
        call SetUnitAbilityLevel(owner, 'A2MC', GetUnitAbilityLevel(owner, 'A0LV'))

        set owner = null
    endfunction

endscope
