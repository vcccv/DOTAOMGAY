scope Glimpse

    globals
        private constant integer HY_KEY_DEST_X = 6
        private constant integer HY_KEY_DEST_Y = 7
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_MISSILE = 45
        private constant integer HY_KEY_TAIL_FX_1 = 175
        private constant integer HY_KEY_TAIL_FX_2 = 176
        private constant integer HY_KEY_STEP_SPEED = 671

        private constant integer HY_KEY_HISTORY_X_BASE = 7400
        private constant integer HY_KEY_HISTORY_Y_BASE = 7500
    endglobals

    private function OnTravelTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit missile = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local real destX = LoadReal(HY, h, HY_KEY_DEST_X)
        local real destY = LoadReal(HY, h, HY_KEY_DEST_Y)
        local real x = GetUnitX(missile)
        local real y = GetUnitY(missile)
        local real angle = AngleBetweenXY(x, y, destX, destY)
        local real dist = GetDistanceBetween(x, y, destX, destY)
        local real speed = LoadReal(HY, h, HY_KEY_STEP_SPEED)

        call SetUnitFacing(missile, angle)
        set x = x + speed * Cos(angle * bj_DEGTORAD)
        set y = y + speed * Sin(angle * bj_DEGTORAD)
        call SetUnitX(missile, x)
        call SetUnitY(missile, y)

        if dist < 40 then
            call KillUnit(missile)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TAIL_FX_1))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TAIL_FX_2))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call StartTimedUnitFlag(target, 4411, 1)
            call SetUnitPosition(target, destX, destY)
            call PanCameraToTimedForPlayer(GetOwningPlayer(target), destX, destY, 0)
        elseif IsUnitMagicImmune(target) then
            call KillUnit(missile)
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TAIL_FX_1))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_TAIL_FX_2))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set target = null
        set missile = null
        return false
    endfunction

    private function StartGlimpse takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local real destX = LoadReal(HY, GetHandleId(target), HY_KEY_HISTORY_X_BASE)
        local real destY = LoadReal(HY, GetHandleId(target), HY_KEY_HISTORY_Y_BASE)
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit missile = CreateUnit(GetOwningPlayer(caster), 'h0C6', GetUnitX(target), GetUnitY(target), 0)
        local real dist = GetDistanceBetween(destX, destY, GetUnitX(target), GetUnitY(target))
        local real speed = .02 * RMaxBJ(dist / 1.8, 600)

        call TriggerAddCondition(t, Condition(function OnTravelTick))
        call TriggerRegisterTimerEvent(t, .02, true)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missile)
        call SaveReal(HY, h, HY_KEY_DEST_X, destX * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_Y, destY * 1.)
        call SaveReal(HY, h, HY_KEY_STEP_SPEED, speed * 1.)
        call SaveEffectHandle(HY, h, HY_KEY_TAIL_FX_1, AddSpecialEffectTarget("effects\\Lightning_Ball_Tail_FX.mdx", target, "overhead"))
        call SaveEffectHandle(HY, h, HY_KEY_TAIL_FX_2, AddSpecialEffect("effects\\Lightning_Ball_Tail_FX.mdx", destX, destY))
        call TriggerEvaluate(t)

        set caster = null
        set target = null
        set missile = null
        set t = null
    endfunction

    function GlimpseOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            if IsUnitIllusion(GetSpellTargetUnit()) then
                call KillUnit(GetSpellTargetUnit())
            else
                call StartGlimpse()
            endif
        endif
    endfunction

    private function OnEnumRecordPosition takes nothing returns nothing
        local unit hero = GetEnumUnit()
        local integer h = GetHandleId(hero)
        local integer i = 1

        loop
        exitwhen i > 14
            call SaveReal(HY, h, HY_KEY_HISTORY_X_BASE + i - 1, LoadReal(HY, h, HY_KEY_HISTORY_X_BASE + i) * 1.)
            call SaveReal(HY, h, HY_KEY_HISTORY_Y_BASE + i - 1, LoadReal(HY, h, HY_KEY_HISTORY_Y_BASE + i) * 1.)
            set i = i + 1
        endloop
        call SaveReal(HY, h, HY_KEY_HISTORY_X_BASE + 14, GetUnitX(hero) * 1.)
        call SaveReal(HY, h, HY_KEY_HISTORY_Y_BASE + 14, GetUnitY(hero) * 1.)

        set hero = null
    endfunction

    private function OnHistoryPollTick takes nothing returns boolean
        local group g = AllocationGroup(443)
        call GroupEnumUnitsInRange(g, 0, 0, 99999, Condition(function FEX))
        call ForGroup(g, function OnEnumRecordPosition)
        call DeallocateGroup(g)
        set g = null
        return false
    endfunction

    function GlimpseOnHeroInit takes nothing returns nothing
        local trigger t = CreateTrigger()
        call TriggerRegisterTimerEvent(t, .25, true)
        call TriggerAddCondition(t, Condition(function OnHistoryPollTick))
        set t = null
    endfunction

endscope
