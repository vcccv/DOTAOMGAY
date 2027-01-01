scope Overgrowth

    //***************************************************************************
    //*
    //*  疯狂生长 / 丛林之眼
    //*
    //***************************************************************************
    #define EYES_IN_THE_FOREST_ABILITY_ID 'A01V'

    globals
        constant integer SKILL_INDEX_OVERGROWTH = GetHeroSKillIndexBySlot(HERO_INDEX_TREANT_PROTECTOR, 4)

        private constant integer HY_KEY_EYE_PLAYER_H = 0
        private constant integer HY_KEY_EYE_SLOT = 1
        private constant integer HY_KEY_EYE_DUMMY = 2
        private constant integer HY_KEY_EYE_SPLAT = 3

        private constant integer HY_KEY_DOT_COUNT = -1
        private constant integer HY_KEY_DOT_TICKS = 0
        private constant integer HY_KEY_DOT_CASTER = 0
    endglobals

    function OvergrowthOnGetScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        if not UnitAddPermanentAbility(owner, EYES_IN_THE_FOREST_ABILITY_ID) then
            call UnitEnableAbility(owner, EYES_IN_THE_FOREST_ABILITY_ID, true)
        endif
        set owner = null
    endfunction

    function OvergrowthOnLostScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        call UnitDisableAbility(owner, EYES_IN_THE_FOREST_ABILITY_ID, true)
        set owner = null
    endfunction

    private function OnEyeUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer playerH
        local integer i
        local integer count
        local integer movedTriggerH
        local unit eyeDummy = LoadUnitHandle(HY, h, HY_KEY_EYE_DUMMY)

        if GetTriggerEventId() != EVENT_GAME_TIMER_EXPIRED then
            set playerH = LoadInteger(HY, h, HY_KEY_EYE_PLAYER_H)
            set i = LoadInteger(HY, h, HY_KEY_EYE_SLOT)
            set count = LoadInteger(HY, playerH, 'EinF')
            // 树和维护它的触发器编号分类型存放。用末尾的树补位时同步更新其槽位。
            if i < count then
                set movedTriggerH = LoadInteger(HY, playerH, 'EinF' + count)
                call SaveDestructableHandle(HY, playerH, 'EinF' + i, LoadDestructableHandle(HY, playerH, 'EinF' + count))
                call SaveInteger(HY, playerH, 'EinF' + i, movedTriggerH)
                call SaveInteger(HY, movedTriggerH, HY_KEY_EYE_SLOT, i)
            endif
            call RemoveSavedHandle(HY, playerH, 'EinF' + count)
            call RemoveSavedInteger(HY, playerH, 'EinF' + count)
            call SaveInteger(HY, playerH, 'EinF', count - 1)
            call DestroyUbersplat(LoadUbersplatHandle(HY, h, HY_KEY_EYE_SPLAT))
            call KillUnit(eyeDummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call SetUbersplatRenderAlways(LoadUbersplatHandle(HY, h, HY_KEY_EYE_SPLAT), IsPlayerAlly(LocalPlayer, GetOwningPlayer(eyeDummy)) or IsPlayerObserverEx(LocalPlayer) or IsUnitVisibleToPlayer(eyeDummy, LocalPlayer))
        endif

        set trig = null
        set eyeDummy = null
        return false
    endfunction

    function EyesInTheForestOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer playerH = GetHandleId(GetOwningPlayer(caster))
        local destructable tree = GetSpellTargetDestructable()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer count = LoadInteger(HY, playerH, 'EinF')
        local unit eyeDummy = CreateUnit(GetOwningPlayer(caster), 'ewsp', GetDestructableX(tree), GetDestructableY(tree), 0)
        local ubersplat splat = CreateUbersplat(GetUnitX(eyeDummy), GetUnitY(eyeDummy), "EINF", 255, 255, 255, 40, false, false)
        local unit dummyCaster = CreateUnit(GetOwningPlayer(eyeDummy), 'e00E', GetUnitX(eyeDummy), GetUnitY(eyeDummy), 0)

        call UnitAddPermanentAbility(dummyCaster, 'A44T')
        call IssueTargetOrderById(dummyCaster, 852069, eyeDummy)
        set dummyCaster = null

        call SetUnitPathing(eyeDummy, false)
        call SetUnitX(eyeDummy, GetDestructableX(tree))
        call SetUnitY(eyeDummy, GetDestructableY(tree))
        call UnitRemoveType(eyeDummy, UNIT_TYPE_PEON)
        call PauseUnit(eyeDummy, true)

        call TriggerRegisterDeathEvent(trig, tree)
        call TriggerRegisterTimerEvent(trig, .5, true)
        call TriggerAddCondition(trig, Condition(function OnEyeUpdate))

        call SaveDestructableHandle(HY, playerH, 'EinF' + count + 1, tree)
        call SaveInteger(HY, playerH, 'EinF' + count + 1, h)
        call SaveInteger(HY, playerH, 'EinF', count + 1)
        call SaveInteger(HY, h, HY_KEY_EYE_PLAYER_H, playerH)
        call SaveInteger(HY, h, HY_KEY_EYE_SLOT, count + 1)
        call SaveUnitHandle(HY, h, HY_KEY_EYE_DUMMY, eyeDummy)
        call SaveUbersplatHandle(HY, h, HY_KEY_EYE_SPLAT, splat)

        set splat = null
        set eyeDummy = null
        set trig = null
        set tree = null
        set caster = null
    endfunction

    private function TargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean valid = IsUnitType(candidate, UNIT_TYPE_STRUCTURE) == false and IsUnitEnemy(candidate, GetOwningPlayer(GetTriggerUnit())) and IsUnitDeath(candidate) == false

        set candidate = null
        return valid
    endfunction

    private function EntangleTargetEnum takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetEnumUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e022', GetUnitX(target), GetUnitY(target), 270)

        call UnitAddPermanentAbility(dummy, 'A06T')
        call SetUnitAbilityLevel(dummy, 'A06T', GetUnitAbilityLevel(caster, 'A07Z') + GetUnitAbilityLevel(caster, 'A44S'))
        call UnitRemoveAbility(target, 'B0ER')
        call IssueTargetOrderById(dummy, 852171, target)

        set caster = null
        set target = null
        set dummy = null
    endfunction

    private function OnScepterDamageTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local unit target
        local integer h = GetHandleId(tm)
        local integer i = 1
        local integer ticks = LoadInteger(HY, h, HY_KEY_DOT_TICKS)
        local boolean hasTargets = false
        local integer maxIdx = LoadInteger(HY, h, HY_KEY_DOT_COUNT)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_DOT_CASTER)

        loop
            exitwhen i > maxIdx
            if HaveSavedHandle(HY, h, i) then
                set target = LoadUnitHandle(HY, h, i)
                if UnitAlive(target) and GetUnitAbilityLevel(target, 'B0ER') > 0 then
                    call UnitDamageTargetEx(caster, target, 1, 175)
                endif
                if ticks < 10 and UnitAlive(target) and GetUnitAbilityLevel(target, 'B0ER') > 0 then
                    set hasTargets = true
                else
                    call RemoveSavedBoolean(HY, LoadInteger(HY, h, i), 'B0ER')
                    call RemoveSavedHandle(HY, h, i)
                endif
            endif
            set i = i + 1
        endloop

        if not hasTargets then
            call PauseTimer(tm)
            call FlushChildHashtable(HY, h)
            call DestroyTimer(tm)
        else
            call SaveInteger(HY, h, HY_KEY_DOT_TICKS, ticks + 1)
            if ticks == 0 then
                call TimerStart(tm, 1, true, function OnScepterDamageTick)
            endif
        endif

        set tm = null
        set target = null
        set caster = null
    endfunction

    private function StartScepterDamage takes unit caster, group targets returns nothing
        local timer tm
        local unit first
        local integer h
        local integer targetH
        local integer i = 1

        if FirstOfGroup(targets) == null then
            return
        endif
        set tm = CreateTimer()
        set h = GetHandleId(tm)
        loop
            set first = FirstOfGroup(targets)
            exitwhen first == null
            set targetH = GetHandleId(first)
            if GetUnitAbilityLevel(first, 'B0ER') == 0 and LoadBoolean(HY, targetH, 'B0ER') == false then
                call SaveUnitHandle(HY, h, i, first)
                call SaveInteger(HY, h, i, targetH)
                call SaveBoolean(HY, targetH, 'B0ER', true)
                set i = i + 1
            endif
            call GroupRemoveUnit(targets, first)
        endloop

        if i > 1 then
            call SaveUnitHandle(HY, h, HY_KEY_DOT_CASTER, caster)
            call SaveInteger(HY, h, HY_KEY_DOT_COUNT, i - 1)
            call TimerStart(tm, 0, false, function OnScepterDamageTick)
        else
            call DestroyTimer(tm)
        endif

        set tm = null
        set first = null
    endfunction

    function OvergrowthOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local group g = AllocationGroup(250)
        local boolean isUpgraded = GetSpellAbilityId() != 'A07Z'
        local integer playerH = GetHandleId(GetOwningPlayer(caster))
        local group eyeEnumGroup
        local group scepterGroup
        local integer i
        local integer eyeCount
        local destructable tree
        local boolean hasRearm = IsUnitHaveRearmAbility(caster)

        call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 675, Condition(function TargetFilter))
        if isUpgraded then
            set eyeEnumGroup = AllocationGroup(251)
            set scepterGroup = AllocationGroup(252)
            set i = 0
            set eyeCount = LoadInteger(HY, playerH, 'EinF')
            loop
                set i = i + 1
                exitwhen i > eyeCount
                set tree = LoadDestructableHandle(HY, playerH, 'EinF' + i)
                if hasRearm == false or GetDistanceBetween(GetUnitX(caster), GetUnitY(caster), GetDestructableX(tree), GetDestructableY(tree)) < 3000 then
                    call GroupEnumUnitsInArea(eyeEnumGroup, GetDestructableX(tree), GetDestructableY(tree), 700, Condition(function TargetFilter))
                    call GroupAddGroup(eyeEnumGroup, g)
                    call GroupAddGroup(eyeEnumGroup, scepterGroup)
                endif
            endloop
            call StartScepterDamage(caster, scepterGroup)
            call DeallocateGroup(scepterGroup)
            call DeallocateGroup(eyeEnumGroup)
        endif

        call ForGroup(g, function EntangleTargetEnum)
        call DeallocateGroup(g)

        set caster = null
        set g = null
        set eyeEnumGroup = null
        set scepterGroup = null
        set tree = null
    endfunction

endscope
