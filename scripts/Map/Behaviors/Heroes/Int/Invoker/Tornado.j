
scope Tornado

    globals
        constant integer SKILL_INDEX_TORNADO = GetHeroSKillIndexBySlot(HERO_INDEX_INVOKER_WEX, 2)

        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_MAX_TICKS = 6
        private constant integer HY_KEY_TORNADO_DUMMY = 19
        private constant integer HY_KEY_HIT_GROUP = 22
        private constant integer HY_KEY_END_X = 66
        private constant integer HY_KEY_END_Y = 67
        private constant integer HY_KEY_ANGLE = 137

        private group enumHitGroup = null
        private integer enumLevel = 0
    endglobals

    private function ApplyCyclone takes unit tornadoDummy, unit target, integer level returns nothing
        local unit cycloneDummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local unit damageDummy = CreateUnit(GetOwningPlayer(tornadoDummy), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        call UnitAddAbility(cycloneDummy, 'A0XK')
        call SetUnitAbilityLevel(cycloneDummy, 'A0XK', level)
        call UnitAddAbility(cycloneDummy, 'A3G2')
        call SetUnitAbilityLevel(cycloneDummy, 'A3G2', level)
        call SaveUnitHandle(HY, GetHandleId(cycloneDummy), 0, tornadoDummy)
        call FJO(target, cycloneDummy)
        call IOX(damageDummy, target, 1, 60. + level * 60., .8 + .3 * level)
        set cycloneDummy = null
        set damageDummy = null
    endfunction

    private function OnEnumApply takes nothing returns nothing
        if IsUnitInGroup(GetEnumUnit(), enumHitGroup) == false then
            call GroupAddUnit(enumHitGroup, GetEnumUnit())
            call ApplyCyclone(TempUnit, GetEnumUnit(), enumLevel)
        endif
    endfunction

    private function OnMoveTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit tornadoDummy = LoadUnitHandle(HY, h, HY_KEY_TORNADO_DUMMY)
        local real endX = LoadReal(HY, h, HY_KEY_END_X)
        local real endY = LoadReal(HY, h, HY_KEY_END_Y)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local real x = GetUnitX(tornadoDummy) + 25 * Cos(angle)
        local real y = GetUnitY(tornadoDummy) + 25 * Sin(angle)
        local group enumGroup = AllocationGroup(337)
        local real remDist = GetDistanceBetween(x, y, endX, endY)
        if remDist <= 30 then
            set x = endX
            set y = endY
        endif
        call SetUnitX(tornadoDummy, CoordinateX50(x))
        call SetUnitY(tornadoDummy, CoordinateX50(y))
        set TempUnit = tornadoDummy
        set enumHitGroup = hitGroup
        set enumLevel = level
        call GroupEnumUnitsInArea(enumGroup, x, y, 200, Condition(function FilterLivingEnemyNonStructureNonWard))
        call ForGroup(enumGroup, function OnEnumApply)
        call DeallocateGroup(enumGroup)
        if remDist <= 30 or GetTriggerEvalCount(trig) > LoadInteger(HY, h, HY_KEY_MAX_TICKS) then
            call DeallocateGroup(hitGroup)
            call KillUnit(tornadoDummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set tornadoDummy = null
        set hitGroup = null
        set enumGroup = null
        return false
    endfunction

    // 强袭飓风
    function TornadoOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'Z608')
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local real angle = Atan2(y - GetUnitY(caster), x - GetUnitX(caster))
        local unit tornadoDummy
        if GetUnitTypeId(caster) == 'e00E' then
            if GetRandomInt(0, 1) == 1 then
                set angle = angle + GetRandomReal(0, bj_PI / 4)
            else
                set angle = angle - GetRandomReal(0, bj_PI / 4)
            endif
        endif
        set x = GetUnitX(caster)
        set y = GetUnitY(caster)
        set tornadoDummy = CreateUnit(GetOwningPlayer(caster), 'n01U', x, y, angle * bj_RADTODEG)
        call TriggerRegisterTimerEvent(trig, .025, true)
        call TriggerAddCondition(trig, Condition(function OnMoveTick))
        call SaveUnitHandle(HY, h, HY_KEY_TORNADO_DUMMY, tornadoDummy)
        call SaveReal(HY, h, HY_KEY_END_X, x + (750 + 500. * level + GetUnitCastRangeBonus(caster)) * Cos(angle))
        call SaveReal(HY, h, HY_KEY_END_Y, y + (750 + 500. * level + GetUnitCastRangeBonus(caster)) * Sin(angle))
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_MAX_TICKS, R2I((750 + 500. * level + GetUnitCastRangeBonus(caster)) / 25))
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(338))
        set trig = null
        set caster = null
        set tornadoDummy = null
    endfunction

endscope
