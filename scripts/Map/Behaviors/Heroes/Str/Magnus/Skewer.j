scope Skewer

    //***************************************************************************
    //*
    //*  獠牙冲刺
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SKEWER = GetHeroSKillIndexBySlot(HERO_INDEX_MAGNUS, 3)

        private constant integer SKEWER_ABILITY_ID = 'A1RD'
        private constant integer SKEWER_SLOW_ABILITY_ID = 'A1Q5'
        private constant integer SKEWER_SLOW_BUFF_ID = 'B0CX'

        private constant integer HY_KEY_DRAG_GROUP = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CUR_X = 6
        private constant integer HY_KEY_CUR_Y = 7
        private constant integer HY_KEY_REMAINING = 12
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_DEST_X = 47
        private constant integer HY_KEY_DEST_Y = 48
        private constant integer HY_KEY_EFFECT = 175
    endglobals

    private function OnMoveUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real curX = LoadReal(HY, h, HY_KEY_CUR_X)
        local real curY = LoadReal(HY, h, HY_KEY_CUR_Y)
        local real remaining = LoadReal(HY, h, HY_KEY_REMAINING)
        local real nextX = curX
        local real nextY = curY
        local group g
        local group dragGroup = LoadGroupHandle(HY, h, HY_KEY_DRAG_GROUP)
        local unit first
        local real area = 150.
        local integer i
        local integer size

        if GetTriggerEventId() != EVENT_WIDGET_DEATH then
            if remaining <= 19. then
                set nextX = LoadReal(HY, h, HY_KEY_DEST_X)
                set nextY = LoadReal(HY, h, HY_KEY_DEST_Y)
                set remaining = 0.
            else
                set nextX = CoordinateX75(curX + 19. * Cos(angle))
                set nextY = CoordinateY75(curY + 19. * Sin(angle))
                set remaining = remaining - 19.
                call SaveReal(HY, h, HY_KEY_REMAINING, remaining)
            endif
            call SetUnitX(caster, nextX)
            call SetUnitY(caster, nextY)
            call SetUnitFacing(caster, angle * bj_RADTODEG)
            call SaveReal(HY, h, HY_KEY_CUR_X, nextX * 1.)
            call SaveReal(HY, h, HY_KEY_CUR_Y, nextY * 1.)

            if ModuloInteger(GetTriggerEvalCount(trig), 4) == 0 then
                call DestroyEffect(AddSpecialEffect("Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", nextX, nextY))
            endif
            if GetTriggerEvalCount(trig) == 2 then
                call SetUnitAnimationByIndex(caster, 3)
            endif

            set g = AllocationGroup(358)
            call GroupEnumUnitsInRange(g, nextX, nextY, area + MAX_UNIT_COLLISION, null)
            loop
                set first = FirstOfGroup(g)
                exitwhen first == null
                call GroupRemoveUnit(g, first)

                if IsUnitInRangeXY(first, nextX, nextY, area) and first != Roshan and UnitAlive(first) and not IsUnitInGroup(first, dragGroup) and IsUnitEnemy(caster, GetOwningPlayer(first)) and IsHeroUnitId(GetUnitTypeId(first)) then
                    call GroupAddUnit(dragGroup, first)
                    call UnitIncStunCount(first)
                    call UnitIncNoPathingCount(first)
                endif
            endloop

            set i = 1
            set size = MHGroup_GetSize(dragGroup)
            loop
                exitwhen i > size
                set first = MHGroup_GetUnit(dragGroup, i)
                if UnitAlive(first) then
                    call SetUnitPosition(first, nextX, nextY)
                endif
                set i = i + 1
            endloop

            call DeallocateGroup(g)

            if ModuloInteger(GetTriggerEvalCount(trig), 3) == 0 then
                call KillTreeByCircle(nextX, nextY, 200)
            endif
        endif

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or remaining <= 0. then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_EFFECT))
            call SetUnitAnimationByIndex(caster, 0)
            call SetUnitTimeScale(caster, 1.)
            call UnitDecStunCount(caster)
            call UnitDecNoPathingCount(caster)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)

            set i = 1
            set size = MHGroup_GetSize(dragGroup)
            loop
                exitwhen i > size
                set first = MHGroup_GetUnit(dragGroup, i)
                call UnitDecStunCount(first)
                call UnitDecNoPathingCount(first)
                call UnitDamageTargetEx(caster, first, 1, 70 * level)
                call UnitAddAbilityToTimed(first, SKEWER_SLOW_ABILITY_ID, 1, 2.5, SKEWER_SLOW_BUFF_ID)
                call KillTreeByCircle(GetUnitX(first), GetUnitY(first), 300.)
                set i = i + 1
            endloop

            call DeallocateGroup(dragGroup)
            call KillTreeByCircle(nextX, nextY, 375.)
        endif

        set trig = null
        set caster = null
        set first = null
        set g = null
        set dragGroup = null
        return false
    endfunction

    function SkewerOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real tx = CoordinateX75(GetSpellTargetX())
        local real ty = CoordinateY75(GetSpellTargetY())
        local unit caster = GetTriggerUnit()
        local real sx = GetUnitX(caster)
        local real sy = GetUnitY(caster)
        local integer level = GetUnitAbilityLevel(caster, SKEWER_ABILITY_ID)
        local real angle = AngleBetweenXY(sx, sy, tx, ty) * bj_DEGTORAD
        local real distance = level * 150. + 600. + GetUnitCastRangeBonus(caster)

        if GetDistanceBetween(sx, sy, tx, ty) > distance then
            set tx = CoordinateX75(sx + distance * Cos(angle))
            set ty = CoordinateY75(sy + distance * Sin(angle))
        endif

        call UnitIncStunCountSafe(caster)
        call UnitIncNoPathingCount(caster)
        call SetUnitAnimationByIndex(caster, 3)
        call SetUnitTimeScale(caster, 1.5)

        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerAddCondition(trig, Condition(function OnMoveUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_DEST_X, tx * 1.)
        call SaveReal(HY, h, HY_KEY_DEST_Y, ty * 1.)
        call SaveGroupHandle(HY, h, HY_KEY_DRAG_GROUP, AllocationGroup(359))
        call SaveReal(HY, h, HY_KEY_CUR_X, sx * 1.)
        call SaveReal(HY, h, HY_KEY_CUR_Y, sy * 1.)
        call SaveReal(HY, h, HY_KEY_ANGLE, Atan2(ty - sy, tx - sx) * 1.)
        call SaveReal(HY, h, HY_KEY_REMAINING, GetDistanceBetween(sx, sy, tx, ty))
        call SaveEffectHandle(HY, h, HY_KEY_EFFECT, AddSpecialEffectTarget("war3mapImported\\SkewerTuskGlow_1.mdx", caster, "head"))

        set trig = null
        set caster = null
    endfunction

endscope
