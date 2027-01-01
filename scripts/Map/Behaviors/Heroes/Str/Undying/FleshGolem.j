scope FleshGolem

    globals
        private constant integer FLESH_GOLEM_ABILITY_ID = 'QM03'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_END_TIME = 30
        private constant integer HY_KEY_TRACKED_GROUP = 30
        private constant integer HY_KEY_SCEPTER_FLAG = 273
        private constant integer HY_KEY_RANGE_TRIG = 274
        private constant integer HY_KEY_MAIN_TRIG = 275

        private group activeGolems = CreateGroup()
    endglobals

    function FleshGolemOnSoulHit takes nothing returns nothing
    endfunction

    private function OnEndMorphFlagTimer takes nothing returns nothing
        local timer t = GetExpiredTimer()
        call SaveBoolean(ObjectHashTable, LoadInteger(ObjectHashTable, GetHandleId(t), 0), FLESH_GOLEM_ABILITY_ID, false)
        call DestroyTimerAndFlushHT_P(t)
        set t = null
    endfunction

    private function MarkRecentMorphEnd takes unit caster returns nothing
        local timer t = CreateTimer()
        local integer h = GetHandleId(caster)
        call SaveBoolean(ObjectHashTable, h, FLESH_GOLEM_ABILITY_ID, true)
        call SaveInteger(ObjectHashTable, GetHandleId(t), 0, h)
        call TimerStart(t, .25, false, function OnEndMorphFlagTimer)
        set t = null
    endfunction

    private function UpdatePlagueAura takes unit caster, group trackedGroup returns nothing
    endfunction

    private function OnDeallocateGroupTimer takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local group trackedGroup = LoadGroupHandle(HY, h, 0)

        call UpdatePlagueAura(null, trackedGroup)
        call DeallocateGroup(trackedGroup)
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)

        set t = null
        set trackedGroup = null
    endfunction

    private function ScheduleGroupCleanup takes group trackedGroup returns nothing
        local timer t = CreateTimer()
        call TimerStart(t, .0, false, function OnDeallocateGroupTimer)
        call SaveGroupHandle(HY, GetHandleId(t), 0, trackedGroup)
        set t = null
    endfunction

    private function OnGolemEvent takes nothing returns boolean
        local trigger mainTrig = GetTriggeringTrigger()
        local integer mainH = GetHandleId(mainTrig)
        local trigger rangeTrig = LoadTriggerHandle(HY, mainH, HY_KEY_RANGE_TRIG)
        local integer rangeH = GetHandleId(rangeTrig)
        local unit caster = LoadUnitHandle(HY, mainH, HY_KEY_CASTER)
        local real endTime = LoadReal(HY, mainH, HY_KEY_END_TIME)

        if (GetTriggerEventId() == EVENT_UNIT_DEATH and GetTriggerUnit() == caster) or (GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED and GetGameTime() > endTime) then
            call MarkRecentMorphEnd(caster)
            call ScheduleGroupCleanup(LoadGroupHandle(HY, mainH, HY_KEY_TRACKED_GROUP))
            call FlushChildHashtable(HY, rangeH)
            call FlushChildHashtable(HY, mainH)
            call DestroyTrigger(rangeTrig)
            call DestroyTrigger(mainTrig)
        elseif GetTriggerEventId() == EVENT_GAME_TIMER_EXPIRED then
            call UpdatePlagueAura(caster, LoadGroupHandle(HY, mainH, HY_KEY_TRACKED_GROUP))
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
        elseif GetTriggerEventId() == EVENT_UNIT_DEATH then
            if IsUnitIllusion(GetDyingUnit()) == false then
                call LaunchMissileDummyById(GetDyingUnit(), caster, 'h07Y', "FleshGolemOnSoulHit", 9999, false, true)
            endif
        endif

        set mainTrig = null
        set rangeTrig = null
        set caster = null
        return false
    endfunction

    private function OnUnitEnterAura takes nothing returns boolean
        local trigger rangeTrig = GetTriggeringTrigger()
        local integer rangeH = GetHandleId(rangeTrig)
        local trigger mainTrig = LoadTriggerHandle(HY, rangeH, HY_KEY_MAIN_TRIG)
        local integer mainH = GetHandleId(mainTrig)
        local unit candidate = GetTriggerUnit()
        local unit caster = LoadUnitHandle(HY, rangeH, HY_KEY_CASTER)

        if IsUnitEnemy(caster, GetOwningPlayer(candidate)) and IsUnitType(candidate, UNIT_TYPE_STRUCTURE) == false and not IsUnitWard(candidate) then
            if LoadBoolean(HY, mainH, GetHandleId(candidate)) == false then
                call GroupAddUnit(LoadGroupHandle(HY, mainH, HY_KEY_TRACKED_GROUP), candidate)
                call TriggerRegisterUnitEvent(mainTrig, candidate, EVENT_UNIT_DEATH)
                call TriggerRegisterTimerEvent(mainTrig, .1, true)
                call SaveBoolean(HY, mainH, GetHandleId(candidate), true)
            endif
        endif

        set rangeTrig = null
        set mainTrig = null
        set candidate = null
        set caster = null
        return false
    endfunction

    private function StartFleshGolem takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger rangeTrig = CreateTrigger()
        local integer rangeH = GetHandleId(rangeTrig)
        local trigger mainTrig = CreateTrigger()
        local integer mainH = GetHandleId(mainTrig)

        call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'A17A', false)
        call TriggerRegisterUnitInRange(rangeTrig, caster, 750, null)
        call TriggerAddCondition(rangeTrig, Condition(function OnUnitEnterAura))
        call SaveTriggerHandle(HY, rangeH, HY_KEY_MAIN_TRIG, mainTrig)
        call SaveUnitHandle(HY, rangeH, HY_KEY_CASTER, caster)
        call TriggerRegisterTimerEvent(mainTrig, 30, false)
        call SaveReal(HY, mainH, HY_KEY_END_TIME, GetGameTime() + 30.)
        call TriggerRegisterUnitEvent(mainTrig, caster, EVENT_UNIT_DEATH)
        call TriggerAddCondition(mainTrig, Condition(function OnGolemEvent))
        call SaveTriggerHandle(HY, mainH, HY_KEY_RANGE_TRIG, rangeTrig)
        call SaveUnitHandle(HY, mainH, HY_KEY_CASTER, caster)
        call SaveBoolean(HY, mainH, HY_KEY_SCEPTER_FLAG, false)
        call SaveGroupHandle(HY, mainH, HY_KEY_TRACKED_GROUP, AllocationGroup(326))

        set caster = null
        set rangeTrig = null
        set mainTrig = null
    endfunction

    function FleshGolemOnSpellEffect takes nothing returns nothing
        if GetUnitTypeId(GetTriggerUnit()) != 'H07I' then
            call StartFleshGolem()
            call GroupAddUnit(activeGolems, GetTriggerUnit())
        else
            call GroupRemoveUnit(activeGolems, GetTriggerUnit())
        endif
        if GetUnitAbilityLevel(GetTriggerUnit(), 'QINV') == 1 then
            call UnitRemoveAbility(GetTriggerUnit(), 'QINV')
        endif
    endfunction

endscope
