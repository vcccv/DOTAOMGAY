scope Hookshot

    globals
        private constant integer HOOKSHOT_ABILITY_ID = 'A0Z8'
        private constant integer HOOKSHOT_UPGRADED_ABILITY_ID = 'A1CV'
        private constant integer HOOKSHOT_STUN_ABILITY_ID = 'A0Z9'

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_SAVED_LEVEL = 5
        private constant integer HY_KEY_REEL_TRIG = 11
        private constant integer HY_KEY_MAX_LINKS = 12
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_HAS_SCEPTER = 15
        private constant integer HY_KEY_HIT_GROUP = 16
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_LINK_COUNT = 18
        private constant integer HY_KEY_REEL_STUN = 19
        private constant integer HY_KEY_LINK_BASE = 700
    endglobals

    private function StunHookTarget takes unit caster, unit target returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local integer level = GetUnitAbilityLevel(caster, HOOKSHOT_ABILITY_ID)

        if level == 0 then
            set level = GetUnitAbilityLevel(caster, HOOKSHOT_UPGRADED_ABILITY_ID)
        endif
        call UnitAddPermanentAbility(dummy, HOOKSHOT_STUN_ABILITY_ID)
        call SetUnitAbilityLevel(dummy, HOOKSHOT_STUN_ABILITY_ID, level)
        call IssueTargetOrderById(dummy, 852095, target)

        set dummy = null
    endfunction

    private function OnEnumStunTarget takes nothing returns nothing
        if IsUnitInGroup(GetEnumUnit(), DK) == false then
            call GroupAddUnit(DK, GetEnumUnit())
            call StunHookTarget(TempUnit, GetEnumUnit())
        endif
    endfunction

    private function OnReelTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer totalLinks = LoadInteger(HY, h, HY_KEY_LINK_COUNT)
        local integer count = GetTriggerEvalCount(t)
        local unit chainLink
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group g
        local real radius = 200

        if target == null then
            set chainLink = LoadUnitHandle(HY, h, HY_KEY_LINK_BASE + totalLinks + 1 - count)
            call RemoveUnit(chainLink)
        else
            set chainLink = LoadUnitHandle(HY, h, HY_KEY_LINK_BASE + count)
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            endif
            call SetUnitX(caster, GetUnitX(chainLink))
            call SetUnitY(caster, GetUnitY(chainLink))
            call RemoveUnit(chainLink)
            if count == totalLinks then
                set radius = 225
            endif
            set g = AllocationGroup(150)
            set TempUnit = caster
            set DK = hitGroup
            call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), radius, Condition(function DMX))
            call ForGroup(g, function OnEnumStunTarget)
            call DeallocateGroup(g)
        endif
        if count == totalLinks then
            if target != null and LoadBoolean(HY, h, HY_KEY_REEL_STUN) then
                call UnitDecStunCount(target)
            endif
            call KillTreeByCircle(GetUnitX(caster), GetUnitY(caster), 100)
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set caster = null
        set target = null
        set chainLink = null
        set hitGroup = null
        set g = null
        return false
    endfunction

    private function OnExtendTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local integer maxLinks = LoadInteger(HY, h, HY_KEY_MAX_LINKS)
        local integer count = GetTriggerEvalCount(t)
        local real x = GetUnitX(caster) + count * 50 * Cos(angle * bj_DEGTORAD)
        local real y = GetUnitY(caster) + count * 50 * Sin(angle * bj_DEGTORAD)
        local unit chainLink
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local trigger reelTrig = LoadTriggerHandle(HY, h, HY_KEY_REEL_TRIG)
        local integer reelH = GetHandleId(reelTrig)
        local group g = AllocationGroup(151)
        local unit target = null
        local integer unitId = 'u00V'
        local real radius = 125

        if count == 1 then
            set radius = 100
        endif
        set TempUnit = caster
        call GroupEnumUnitsInArea(g, x, y, radius, Condition(function DNX))
        call GroupRemoveUnit(g, caster)
        set target = GroupPickRandomUnit(g)
        call DeallocateGroup(g)

        if target != null or count == maxLinks or count == maxLinks - 1 or count == maxLinks - 2 then
            set unitId = 'u00U'
        endif
        set chainLink = CreateUnit(GetOwningPlayer(caster), unitId, x, y, angle)
        call SaveUnitHandle(HY, reelH, HY_KEY_LINK_BASE + count, chainLink)

        if target != null then
            if GetOwningPlayer(target) == NeutralCreepPlayer or LoadInteger(HY, GetHandleId(target), 4259) == 1 then
                set target = null
            endif
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            if target != null and IsUnitAlly(target, GetOwningPlayer(caster)) == false then
                call SaveBoolean(HY, reelH, HY_KEY_REEL_STUN, true)
                call UnitIncStunCount(target)
            endif
            call TriggerRegisterTimerEvent(reelTrig, .5 / maxLinks, true)
            call TriggerAddCondition(reelTrig, Condition(function OnReelTick))
            call SaveInteger(HY, reelH, HY_KEY_LINK_COUNT, count)
            call SaveInteger(HY, reelH, HY_KEY_LEVEL, level)
            call SaveUnitHandle(HY, reelH, HY_KEY_TARGET, target)
            call SaveUnitHandle(HY, reelH, HY_KEY_CASTER, caster)
            call SaveGroupHandle(HY, reelH, HY_KEY_HIT_GROUP, AllocationGroup(152))
        elseif count > maxLinks then
            set target = null
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call TriggerRegisterTimerEvent(reelTrig, .5 / maxLinks, true)
            call TriggerAddCondition(reelTrig, Condition(function OnReelTick))
            call SaveInteger(HY, reelH, HY_KEY_LINK_COUNT, count)
            call SaveInteger(HY, reelH, HY_KEY_LEVEL, level)
            call SaveUnitHandle(HY, reelH, HY_KEY_TARGET, target)
            call SaveUnitHandle(HY, reelH, HY_KEY_CASTER, caster)
            call SaveGroupHandle(HY, reelH, HY_KEY_HIT_GROUP, AllocationGroup(153))
        endif

        set t = null
        set caster = null
        set chainLink = null
        set reelTrig = null
        set g = null
        set target = null
        return false
    endfunction

    function HookshotOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local real angle = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), GetSpellTargetX(), GetSpellTargetY())
        local integer level = GetUnitAbilityLevel(caster, HOOKSHOT_ABILITY_ID)
        local integer maxDist
        local integer maxLinks
        local boolean hasScepter = false
        local trigger reelTrig = CreateTrigger()

        if level == 0 then
            set level = GetUnitAbilityLevel(caster, HOOKSHOT_UPGRADED_ABILITY_ID)
            set hasScepter = true
        endif
        set maxDist = 1500 + 500 * level + R2I(GetUnitCastRangeBonus(caster))
        set maxLinks = maxDist / 50
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_SAVED_LEVEL, level)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_MAX_LINKS, maxLinks)
        call SaveTriggerHandle(HY, h, HY_KEY_REEL_TRIG, reelTrig)
        call SaveBoolean(HY, h, HY_KEY_HAS_SCEPTER, hasScepter)
        call TriggerRegisterTimerEvent(t, .5 / maxLinks, true)
        call TriggerAddCondition(t, Condition(function OnExtendTick))
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))

        set t = null
        set caster = null
        set reelTrig = null
    endfunction

endscope
