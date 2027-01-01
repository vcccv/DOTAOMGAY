scope PoisonNova

    globals
        private constant integer HY_KEY_CASTER = 0
        private constant integer HY_KEY_OWNER_HERO = 1
        private constant integer HY_KEY_TARGET = 2
        private constant integer HY_KEY_DAMAGE = 0
        private constant integer HY_KEY_REMAIN_TICKS = 0
        private constant integer HY_KEY_WAVE_GROUP = 1
        private constant integer HY_KEY_ORIGIN_X = 1
        private constant integer HY_KEY_ORIGIN_Y = 2
        private constant integer HY_KEY_IS_UPGRADED = 0

        private group s_hitGroup = null
    endglobals

    private function DealNonLethalDamage takes unit caster, unit target, real damage returns nothing
        if GetWidgetLife(target) > damage then
            call UnitDamageTargetEx(caster, target, 1, damage)
        else
            call UnitDamageTargetEx(caster, target, 1, RMaxBJ(GetWidgetLife(target) - 1, 0))
        endif
    endfunction

    private function OnDamageTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer remainTicks = LoadInteger(HY, h, HY_KEY_REMAIN_TICKS)
        local unit ownerHero
        if IsUnitDeath(target) or remainTicks < 1 or GetUnitAbilityLevel(target, 'A42O') == 0 then
            call RemoveSavedHandle(ObjectHashTable, GetHandleId(target), 'A0A6')
            call FlushChildHashtable(HY, h)
            call PauseTimer(tm)
            call DestroyTimer(tm)
            call UnitRemoveAbility(target, 'A42O')
            call UnitRemoveAbility(target, 'B028')
        else
            set caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
            set ownerHero = LoadUnitHandle(HY, h, HY_KEY_OWNER_HERO)
            if IsUnitDeath(caster) and caster != ownerHero then
                set caster = ownerHero
            endif
            call DealNonLethalDamage(caster, target, LoadReal(HY, h, HY_KEY_DAMAGE))
            call SaveInteger(HY, h, HY_KEY_REMAIN_TICKS, remainTicks - 1)
        endif
        set ownerHero = null
        set caster = null
        set target = null
        set tm = null
    endfunction

    private function ApplyPoisonNova takes unit caster, unit target, real damage, real duration, boolean isUpgraded returns nothing
        local timer tm
        local integer h
        local integer targetHandle = GetHandleId(target)
        if HaveSavedHandle(ObjectHashTable, targetHandle, 'A0A6') then
            set tm = LoadTimerHandle(ObjectHashTable, targetHandle, 'A0A6')
            set h = GetHandleId(tm)
            call SaveInteger(HY, h, HY_KEY_REMAIN_TICKS, R2I(duration))
        else
            set tm = CreateTimer()
            set h = GetHandleId(tm)
            call TimerStart(tm, 1, true, function OnDamageTick)
            call SaveReal(HY, h, HY_KEY_DAMAGE, damage)
            call SaveInteger(HY, h, HY_KEY_REMAIN_TICKS, R2I(duration))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
            call SaveUnitHandle(HY, h, HY_KEY_OWNER_HERO, PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))])
            call SaveTimerHandle(ObjectHashTable, targetHandle, 'A0A6', tm)
            call UnitAddPermanentAbility(target, 'A42O')
            if isUpgraded and IsUnitType(target, UNIT_TYPE_HERO) then
                call CXR(target, duration)
            endif
        endif
        set tm = null
    endfunction

    private function TargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsAliveNotStrucNotWard(candidate) and IsUnitEnemy(candidate, GetOwningPlayer(TempUnit)) and IsUnitInGroup(candidate, s_hitGroup) == false and IsUnitType(candidate, UNIT_TYPE_MECHANICAL) == false
        set candidate = null
        return ok
    endfunction

    private function OnWaveUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_WAVE_GROUP)
        local group enumGroup = AllocationGroup(407)
        local integer count = GetTriggerEvalCount(trig)
        local unit first
        if count > 23 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call DeallocateGroup(hitGroup)
        else
            set TempUnit = caster
            set s_hitGroup = hitGroup
            call GroupEnumUnitsInArea(enumGroup, LoadReal(HY, h, HY_KEY_ORIGIN_X), LoadReal(HY, h, HY_KEY_ORIGIN_Y), 25 * count + 255, Condition(function TargetFilter))
            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call GroupAddUnit(hitGroup, first)
                call ApplyPoisonNova(caster, first, LoadReal(HY, h, HY_KEY_DAMAGE), 16, LoadBoolean(HY, h, HY_KEY_IS_UPGRADED))
                call GroupRemoveUnit(enumGroup, first)
            endloop
        endif
        call DeallocateGroup(enumGroup)
        set caster = null
        set first = null
        set trig = null
        set enumGroup = null
        set hitGroup = null
        return false
    endfunction

    function PoisonNovaOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local boolean isUpgraded = GetSpellAbilityId() == 'A0A6'
        local real damage
        local integer i = 1
        local unit dummy
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        loop
            exitwhen i > 18
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e017', x, y, 0)
            call IssuePointOrderById(dummy, 851986, x + 675 * Cos(i * 20 * bj_DEGTORAD), y + 675 * Sin(i * 20 * bj_DEGTORAD))
            call UnitApplyTimedLife(dummy, 'BTLF', 1.15)
            set i = i + 1
        endloop
        if isUpgraded then
            set damage = 35 + 25 * level
        else
            set damage = 5 + 25 * level
        endif
        call SetUnitAnimation(caster, "attack")
        call TriggerRegisterTimerEvent(trig, .05, true)
        call TriggerAddCondition(trig, Condition(function OnWaveUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveGroupHandle(HY, h, HY_KEY_WAVE_GROUP, AllocationGroup(408))
        call SaveReal(HY, h, HY_KEY_DAMAGE, damage)
        call SaveReal(HY, h, HY_KEY_ORIGIN_X, x)
        call SaveReal(HY, h, HY_KEY_ORIGIN_Y, y)
        call SaveBoolean(HY, h, HY_KEY_IS_UPGRADED, isUpgraded)
        set trig = null
        set caster = null
        set dummy = null
    endfunction

endscope
