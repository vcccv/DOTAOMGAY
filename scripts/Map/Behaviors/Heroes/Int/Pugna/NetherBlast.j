scope NetherBlast

    globals
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET_X = 6
        private constant integer HY_KEY_TARGET_Y = 7

        private unit enumCaster = null
        private integer enumLevel = 0
    endglobals

    private function IsValidTarget takes nothing returns boolean
        return IsUnitEnemy(enumCaster, GetOwningPlayer(GetFilterUnit())) and IsUnitDeath(GetFilterUnit()) == false and not IsUnitWard(GetFilterUnit())
    endfunction

    private function OnEnumDamageTarget takes nothing returns nothing
        local unit target = GetEnumUnit()
        local real damage = 25 + 75 * enumLevel

        if IsUnitType(target, UNIT_TYPE_STRUCTURE) then
            call UnitDamageTargetEx(enumCaster, target, 1, damage * .5)
        else
            call UnitDamageTargetEx(enumCaster, target, 1, damage)
        endif

        set target = null
    endfunction

    private function OnBlastDetonate takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real x = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real y = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local group g = AllocationGroup(232)

        set enumCaster = caster
        set enumLevel = LoadInteger(HY, h, HY_KEY_LEVEL)
        call GroupEnumUnitsInArea(g, x, y, 400, Condition(function IsValidTarget))
        call ForGroup(g, function OnEnumDamageTarget)
        call DeallocateGroup(g)
        call PauseTimer(t)
        call FlushChildHashtable(HY, h)
        call DestroyTimer(t)

        set enumCaster = null
        set g = null
        set caster = null
        set t = null
    endfunction

    function NetherBlastOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', x, y, 0)
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)

        call UnitAddAbility(dummy, 'AHbz')
        call IssuePointOrderById(dummy, 852089, x, y)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_TARGET_X, x)
        call SaveReal(HY, h, HY_KEY_TARGET_Y, y)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        if GetUnitTypeId(caster) != 'e00E' then
            call TimerStart(t, .9, false, function OnBlastDetonate)
        else
            call TimerStart(t, .0, false, function OnBlastDetonate)
        endif

        set dummy = null
        set caster = null
        set t = null
    endfunction

endscope
