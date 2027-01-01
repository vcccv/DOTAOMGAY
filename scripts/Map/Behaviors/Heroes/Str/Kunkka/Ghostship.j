
scope Ghostship

    globals
        constant integer SKILL_INDEX_GHOSTSHIP = GetHeroSKillIndexBySlot(HERO_INDEX_KUNKKA, 4)

        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_HAS_SCEPTER = 5
        private constant integer HY_KEY_MAX_TICKS = 6
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_SHIP_DUMMY = 45
        private constant integer HY_KEY_CASTER_PLAYER = 54
        private constant integer HY_KEY_START_X = 66
        private constant integer HY_KEY_START_Y = 67
        private constant integer HY_KEY_DELAY_TRIG = 135
        private constant integer HY_KEY_DAMAGE_ENTRIES = 136
        private constant integer HY_KEY_WATER_DUMMY = 186
        private constant integer HY_KEY_BUFFED_GROUP = 187
        private constant integer HY_KEY_RUM_DURATION = 188
        private constant integer HY_KEY_DAMAGE_BASE = 1200
        private constant integer HY_KEY_SOURCE_PLAYER_BASE = 1300

        private group enumBuffedGroup = null
        private unit enumShipDummy = null
        private integer enumLevel = 0
    endglobals

    // 朗姆酒延迟扣血结算（非致命，最低扣至 1 HP）
    private function OnRumDotTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer idx = 1
        local player srcPlayer
        local real storedDmg
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer entryCount = LoadInteger(HY, h, HY_KEY_DAMAGE_ENTRIES)
        local integer duration = LoadInteger(HY, h, HY_KEY_RUM_DURATION)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetTriggerEvalCount(trig) > duration then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            loop
            exitwhen idx > entryCount
                set srcPlayer = LoadPlayerHandle(HY, h, HY_KEY_SOURCE_PLAYER_BASE + idx)
                set storedDmg = LoadReal(HY, h, HY_KEY_DAMAGE_BASE + idx)
                if srcPlayer == null then
                    set idx = entryCount
                else
                    call SetWidgetLife(target, RMaxBJ(1, GetWidgetLife(target) - storedDmg / duration))
                endif
                set idx = idx + 1
            endloop
        endif
        set trig = null
        set srcPlayer = null
        set target = null
        return false
    endfunction

    // 朗姆酒减伤期间记录 50% 延迟伤害
    private function OnRumRecordDamage takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local trigger dotTrig = LoadTriggerHandle(HY, h, HY_KEY_DELAY_TRIG)
        local integer idx = GetTriggerEvalCount(trig)
        if GetTriggerEventId() != EVENT_UNIT_DAMAGED then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call TriggerRegisterTimerEvent(dotTrig, 1, true)
            call TriggerAddCondition(dotTrig, Condition(function OnRumDotTick))
            call UnitRemoveAbility(target, 'B09U')
        elseif FK then
            set h = GetHandleId(dotTrig)
            call SavePlayerHandle(HY, h, HY_KEY_SOURCE_PLAYER_BASE + idx, GetOwningPlayer(GetEventDamageSource()))
            call SaveReal(HY, h, HY_KEY_DAMAGE_BASE + idx, .5 * GetEventDamage() * 1.)
            call SaveInteger(HY, h, HY_KEY_DAMAGE_ENTRIES, idx)
        endif
        set trig = null
        set target = null
        set dotTrig = null
        return false
    endfunction

    private function OnApplyRumBuff takes nothing returns nothing
        local unit shipDummy = enumShipDummy
        local unit target = GetEnumUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local integer duration = 10
        local trigger dotTrig = CreateTrigger()
        call UnitAddAbilityToTimed(target, 'A12D', 1, duration, 'B09U')
        call TriggerRegisterTimerEvent(trig, duration + .01, false)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnRumRecordDamage))
        call SavePlayerHandle(HY, h, HY_KEY_CASTER_PLAYER, GetOwningPlayer(shipDummy))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveTriggerHandle(HY, h, HY_KEY_DELAY_TRIG, dotTrig)
        call SaveUnitHandle(HY, GetHandleId(dotTrig), HY_KEY_TARGET, target)
        call SaveInteger(HY, GetHandleId(dotTrig), HY_KEY_RUM_DURATION, duration)
        set shipDummy = null
        set target = null
        set trig = null
        set dotTrig = null
    endfunction

    private function IsAllyHeroRumFilter takes nothing returns boolean
        if IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(TempUnit, GetOwningPlayer(GetFilterUnit())) == false and IsAliveNotStrucNotWard(GetFilterUnit()) and IsNotAncientOrBear(GetFilterUnit()) and IsUnitInGroup(GetFilterUnit(), enumBuffedGroup) == false then
            call GroupAddUnit(enumBuffedGroup, GetFilterUnit())
            return true
        endif
        return false
    endfunction

    private function OnCrashEnumApply takes nothing returns nothing
        local unit shipDummy = enumShipDummy
        local unit target = GetEnumUnit()
        local integer level = enumLevel
        local unit dummy = CreateUnit(GetOwningPlayer(shipDummy), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        call UnitAddPermanentAbility(dummy, 'A13X')
        call IssueTargetOrderById(dummy, 852095, target)
        call UnitDamageTargetEx(shipDummy, target, 1, 300 + 100 * level)
        set shipDummy = null
        set target = null
        set dummy = null
    endfunction

    private function IsScepterDragFilter takes nothing returns boolean
        return (IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) or IsUnitIllusion(GetFilterUnit())) and DCX()
    endfunction

    private function OnShipMoveTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit shipDummy = LoadUnitHandle(HY, h, HY_KEY_SHIP_DUMMY)
        local unit waterDummy
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real tx = LoadReal(HY, h, HY_KEY_START_X)
        local real ty = LoadReal(HY, h, HY_KEY_START_Y)
        local integer count = GetTriggerEvalCount(trig)
        local real nx = CoordinateX50(tx + 13.33 * count * Cos(angle))
        local real ny = CoordinateY50(ty + 13.33 * count * Sin(angle))
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group buffedGroup = LoadGroupHandle(HY, h, HY_KEY_BUFFED_GROUP)
        local group g
        local group dragGroup
        local unit iter
        local boolean hasScepter = LoadBoolean(HY, h, HY_KEY_HAS_SCEPTER)
        local integer waterEndTick
        if not hasScepter then
            if count < 19 then
                call SetUnitVertexColor(shipDummy, 255, 255, 255, 5 + count * 10)
                set waterDummy = LoadUnitHandle(HY, h, HY_KEY_WATER_DUMMY)
                call SetUnitVertexColor(waterDummy, 255, 255, 255, 5 + count * 10)
            elseif count < 125 then
                call SetUnitVertexColor(shipDummy, 255, 255, 255, 190)
            endif
        else
            if count < 10 then
                call SetUnitVertexColor(shipDummy, 255, 255, 255, 5 + count * 20)
                call SetUnitVertexColor(LoadUnitHandle(HY, h, HY_KEY_WATER_DUMMY), 255, 255, 255, 5 + count * 20)
            elseif count < 62 then
                call SetUnitVertexColor(shipDummy, 255, 255, 255, 190)
            endif
        endif
        set g = AllocationGroup(123)
        set enumBuffedGroup = buffedGroup
        set TempUnit = shipDummy
        set enumShipDummy = shipDummy
        set enumLevel = level
        call GroupEnumUnitsInArea(g, GetUnitX(shipDummy), GetUnitY(shipDummy), 425, Condition(function IsAllyHeroRumFilter))
        call ForGroup(g, function OnApplyRumBuff)
        call DeallocateGroup(g)
        call SetUnitX(shipDummy, nx)
        call SetUnitY(shipDummy, ny)
        if hasScepter then
            set dragGroup = AllocationGroup(124)
            set waterEndTick = 70
            call GroupEnumUnitsInArea(dragGroup, nx, ny, 225, Condition(function IsScepterDragFilter))
            loop
                set iter = FirstOfGroup(dragGroup)
                exitwhen iter == null
                call SetUnitX(iter, nx)
                call SetUnitY(iter, ny)
                call GroupRemoveUnit(dragGroup, iter)
            endloop
            call DeallocateGroup(dragGroup)
            if ModuloInteger(count, 10) == 1 then
                call KillTreeByCircle(nx, ny, 325)
            endif
        else
            set waterEndTick = 140
        endif
        if count == waterEndTick then
            set waterDummy = LoadUnitHandle(HY, h, HY_KEY_WATER_DUMMY)
            call KillUnit(waterDummy)
        elseif count < waterEndTick then
            set waterDummy = LoadUnitHandle(HY, h, HY_KEY_WATER_DUMMY)
            call SetUnitX(waterDummy, nx)
            call SetUnitY(waterDummy, ny)
        endif
        if count == LoadInteger(HY, h, HY_KEY_MAX_TICKS) then
            set g = AllocationGroup(125)
            set TempUnit = shipDummy
            call GroupEnumUnitsInArea(g, nx, ny, 425, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function OnCrashEnumApply)
            call DeallocateGroup(g)
            call KillUnit(shipDummy)
            call DeallocateGroup(buffedGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set shipDummy = null
        set waterDummy = null
        set buffedGroup = null
        set g = null
        set dragGroup = null
        set iter = null
        return false
    endfunction

    // 幽灵船
    function GhostshipOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local real x0 = GetSpellTargetX()
        local real y0 = GetSpellTargetY()
        local real angle
        local real startX
        local real startY
        local real crashX
        local real crashY
        local trigger trig
        local integer h
        local integer level
        local unit shipDummy
        local unit waterDummy
        local string crashFx = ""
        local integer shipTypeId = 'h06U'
        local boolean hasScepter = GetSpellAbilityId() == 'Z31K'
        local integer maxTicks = 150
        if GetRandomInt(0, 5) == 0 then
            set shipTypeId = 'h0DJ'
        endif
        if IsPlayerAlly(GetOwningPlayer(caster), LocalPlayer) or IsPlayerObserverEx(LocalPlayer) then
            set crashFx = "war3mapImported\\Whirlpool.mdx"
        endif
        if x0 == GetUnitX(caster) and y0 == GetUnitY(caster) then
            set x0 = x0 + 50 * Cos(GetUnitFacing(caster) * bj_DEGTORAD)
            set y0 = y0 + 50 * Sin(GetUnitFacing(caster) * bj_DEGTORAD)
        endif
        set angle = Atan2(y0 - sy, x0 - sx)
        if hasScepter then
            set startX = sx
            set startY = sy
            set maxTicks = maxTicks / 2
        else
            set startX = sx - 1000 * Cos(angle)
            set startY = sy - 1000 * Sin(angle)
        endif
        set crashX = sx + 1000 * Cos(angle)
        set crashY = sy + 1000 * Sin(angle)
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        set level = GetUnitAbilityLevel(caster, 'A11K') + GetUnitAbilityLevel(caster, 'Z31K')
        set shipDummy = CreateUnit(GetOwningPlayer(caster), shipTypeId, startX, startY, angle * bj_RADTODEG)
        set waterDummy = CreateUnit(GetOwningPlayer(caster), 'h06V', startX, startY, angle * bj_RADTODEG)
        call SetUnitVertexColor(shipDummy, 255, 255, 255, 0)
        call SetUnitPathing(shipDummy, false)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveUnitHandle(HY, h, HY_KEY_SHIP_DUMMY, shipDummy)
        call SaveUnitHandle(HY, h, HY_KEY_WATER_DUMMY, waterDummy)
        call SaveReal(HY, h, HY_KEY_START_X, startX * 1.)
        call SaveReal(HY, h, HY_KEY_START_Y, startY * 1.)
        call SaveGroupHandle(HY, h, HY_KEY_BUFFED_GROUP, AllocationGroup(126))
        call SaveBoolean(HY, h, HY_KEY_HAS_SCEPTER, hasScepter)
        call SaveInteger(HY, h, HY_KEY_MAX_TICKS, maxTicks)
        call DestroyEffect(AddSpecialEffect(crashFx, CoordinateX50(crashX), CoordinateY50(crashY)))
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerAddCondition(trig, Condition(function OnShipMoveTick))
        set caster = null
        set trig = null
        set shipDummy = null
        set waterDummy = null
    endfunction

endscope
