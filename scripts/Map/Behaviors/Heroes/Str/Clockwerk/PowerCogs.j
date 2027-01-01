scope PowerCogs

    globals
        private constant integer POWER_COGS_ABILITY_ID = 'A0Z5'
        private constant integer COG_UNIT_ID = 'u00S'
        private constant integer COG_DEATH_DUMMY_ID = 'u00W'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_CENTER_X = 6
        private constant integer HY_KEY_CENTER_Y = 7
        private constant integer HY_KEY_ANGLE = 13
        private constant integer HY_KEY_OWNER = 14
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_REVEAL_PLAYER = 54
        private constant integer HY_KEY_DURATION = 57
        private constant integer HY_KEY_RADIUS = 138
        private constant integer HY_KEY_ENEMY_PLAYER = 154
        private constant integer HY_KEY_WAS_VISIBLE = 155
        private constant integer HY_KEY_COG_USED = 156
        private constant integer HY_KEY_COG_BASE = 1100

        // Shared HY keys on pushed targets
        private constant integer HY_KEY_TARGET_SHOCKED = 4260
        private constant integer HY_KEY_TARGET_IMMOBILE = 4261

        private integer enumTriggerHandle = 0
        private unit tempCog
    endglobals

    private function IsMinOf4 takes real val, real d1, real d2, real d3 returns boolean
        return val <= d1 and val <= d2 and val <= d3
    endfunction

    private function ComputeKnockbackAngle takes unit target, real x, real y, real radius returns real
        local real x2 = GetUnitX(target)
        local real y2 = GetUnitY(target)
        local real distLeft = GetDistanceBetween(x - radius, y, x2, y2)
        local real distRight = GetDistanceBetween(x + radius, y, x2, y2)
        local real distTop = GetDistanceBetween(x, y + radius, x2, y2)
        local real distBottom = GetDistanceBetween(x, y - radius, x2, y2)

        if IsMinOf4(distLeft, distRight, distBottom, distTop) then
            return 180.
        elseif IsMinOf4(distRight, distLeft, distBottom, distTop) then
            return .0
        elseif IsMinOf4(distBottom, distRight, distLeft, distTop) then
            return 270.
        endif
        return 90.
    endfunction

    private function IsMinOf8 takes real val, real d1, real d2, real d3, real d4, real d5, real d6, real d7 returns boolean
        return val <= d1 and val <= d2 and val <= d3 and val <= d4 and val <= d5 and val <= d6 and val <= d7
    endfunction

    private function FindNearestCog takes unit target, integer h returns unit
        local real x1 = GetUnitX(target)
        local real y1 = GetUnitY(target)
        local unit cog1 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 1)
        local unit cog2 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 2)
        local unit cog3 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 3)
        local unit cog4 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 4)
        local unit cog5 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 5)
        local unit cog6 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 6)
        local unit cog7 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 7)
        local unit cog8 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 8)
        local real d1 = GetDistanceBetween(x1, y1, GetUnitX(cog1), GetUnitY(cog1))
        local real d2 = GetDistanceBetween(x1, y1, GetUnitX(cog2), GetUnitY(cog2))
        local real d3 = GetDistanceBetween(x1, y1, GetUnitX(cog3), GetUnitY(cog3))
        local real d4 = GetDistanceBetween(x1, y1, GetUnitX(cog4), GetUnitY(cog4))
        local real d5 = GetDistanceBetween(x1, y1, GetUnitX(cog5), GetUnitY(cog5))
        local real d6 = GetDistanceBetween(x1, y1, GetUnitX(cog6), GetUnitY(cog6))
        local real d7 = GetDistanceBetween(x1, y1, GetUnitX(cog7), GetUnitY(cog7))
        local real d8 = GetDistanceBetween(x1, y1, GetUnitX(cog8), GetUnitY(cog8))

        if IsMinOf8(d1, d2, d3, d4, d5, d6, d7, d8) then
            set tempCog = cog1
        elseif IsMinOf8(d2, d1, d3, d4, d5, d6, d7, d8) then
            set tempCog = cog2
        elseif IsMinOf8(d3, d2, d1, d4, d5, d6, d7, d8) then
            set tempCog = cog3
        elseif IsMinOf8(d4, d2, d3, d1, d5, d6, d7, d8) then
            set tempCog = cog4
        elseif IsMinOf8(d5, d2, d3, d4, d1, d6, d7, d8) then
            set tempCog = cog5
        elseif IsMinOf8(d6, d2, d3, d4, d5, d1, d7, d8) then
            set tempCog = cog6
        elseif IsMinOf8(d7, d2, d3, d4, d5, d6, d1, d8) then
            set tempCog = cog7
        elseif IsMinOf8(d8, d2, d3, d4, d5, d6, d7, d1) then
            set tempCog = cog8
        else
            set tempCog = null
        endif
        set cog1 = null
        set cog2 = null
        set cog3 = null
        set cog4 = null
        set cog5 = null
        set cog6 = null
        set cog7 = null
        set cog8 = null
        return tempCog
    endfunction

    private function OnShockKnockbackTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real angle = LoadReal(HY, h, HY_KEY_ANGLE)
        local real x = GetUnitX(target)
        local real y = GetUnitY(target)
        local real step = 7.5
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer shockAmount = 40 + 40 * level

        if GetTriggerEvalCount(t) > 34 then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call SaveInteger(HY, GetHandleId(target), HY_KEY_TARGET_SHOCKED, 2)
            call UnitDamageTargetEx(caster, target, 1, shockAmount)
            call SetUnitState(target, UNIT_STATE_MANA, RMaxBJ(GetUnitState(target, UNIT_STATE_MANA) - shockAmount, 0))
        else
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\ManaFlare\\ManaFlareBoltImpact.mdl", x, y))
            call KillTreeByCircle(x, y, 150)
            if (LoadInteger(HY, GetHandleId(target), HY_KEY_TARGET_IMMOBILE) == 1) == false then
                call SetUnitPosition(target, x + step * Cos(angle * bj_DEGTORAD), y + step * Sin(angle * bj_DEGTORAD))
            endif
        endif

        set t = null
        set caster = null
        set target = null
        return false
    endfunction

    private function ApplyCogShock takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit target = GetEnumUnit()
        local real x = TempReal1
        local real y = TempReal2
        local real radius = TempReal3
        local real angle = ComputeKnockbackAngle(target, x, y, radius)
        local real x2 = GetWidgetX(target)
        local real y2 = GetWidgetY(target)
        local real pushDist = radius - SquareRoot((x - x2) * (x - x2) + (y - y2) * (y - y2)) + 100

        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\ManaFlare\\ManaFlareBoltImpact.mdl", target, "chest"))
        call SaveInteger(HY, GetHandleId(target), HY_KEY_TARGET_SHOCKED, 1)
        if pushDist > 0 then
            call SetUnitX(target, x2 + pushDist * Cos(angle * bj_DEGTORAD))
            call SetUnitY(target, y2 + pushDist * Sin(angle * bj_DEGTORAD))
        endif
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_ANGLE, angle * 1.)
        call SaveInteger(HY, h, HY_KEY_LEVEL, Q2)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, TempUnit)
        call TriggerRegisterTimerEvent(t, .025, true)
        call TriggerAddCondition(t, Condition(function OnShockKnockbackTick))

        set t = null
        set target = null
    endfunction

    private function ConsumeNearestCogCharge takes unit target, integer h returns boolean
        local unit cog = FindNearestCog(target, h)
        local boolean available = true

        if IsUnitDeath(cog) or LoadInteger(HY, GetHandleId(cog), HY_KEY_COG_USED) == 1 then
            set available = false
        endif
        call SaveInteger(HY, GetHandleId(cog), HY_KEY_COG_USED, 1)
        call SetUnitVertexColor(cog, 25, 25, 25, 175)

        set cog = null
        return available
    endfunction

    private function OnEnumOuterEnemy takes nothing returns nothing
        local unit candidate = GetEnumUnit()
        if GetUnitState(candidate, UNIT_STATE_MANA) > 0 and IsUnitInGroup(candidate, DK) == false and (LoadInteger(HY, GetHandleId(candidate), HY_KEY_TARGET_SHOCKED) == 1) == false and ConsumeNearestCogCharge(candidate, enumTriggerHandle) then
            call SaveInteger(HY, GetHandleId(candidate), HY_KEY_TARGET_SHOCKED, 1)
            call GroupAddUnit(EK, candidate)
        endif
        set candidate = null
    endfunction

    private function CheckOuterShockRing takes trigger t, unit caster, real x, real y, real radius, integer level returns nothing
        local integer h = GetHandleId(t)
        local real ringPad = 200
        local rect innerRect = Rect(x - radius, y - radius, x + radius, y + radius)
        local rect outerRect = Rect(x - radius - ringPad, y - radius - ringPad, x + radius + ringPad, y + radius + ringPad)
        local group innerGroup = AllocationGroup(146)
        local group outerGroup = AllocationGroup(147)
        local group shockGroup = AllocationGroup(148)

        set TempUnit = caster
        call GroupEnumUnitsInRect(innerGroup, innerRect, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
        call GroupEnumUnitsInRect(outerGroup, outerRect, Condition(function FilterNonMagicImmuneEnemyNotAncientOrBear))
        set DK = innerGroup
        set EK = shockGroup
        set TempReal1 = x
        set TempReal2 = y
        set TempReal3 = radius
        set enumTriggerHandle = h
        call ForGroup(outerGroup, function OnEnumOuterEnemy)
        set Q2 = level
        call ForGroup(shockGroup, function ApplyCogShock)
        call DeallocateGroup(innerGroup)
        call DeallocateGroup(outerGroup)
        call DeallocateGroup(shockGroup)
        call RemoveRect(innerRect)
        call RemoveRect(outerRect)

        set innerGroup = null
        set outerGroup = null
        set shockGroup = null
        set innerRect = null
        set outerRect = null
    endfunction

    private function OnFogRevealCleanup takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local real x = LoadReal(HY, h, HY_KEY_CENTER_X)
        local real y = LoadReal(HY, h, HY_KEY_CENTER_Y)
        local player enemyPlayer = LoadPlayerHandle(HY, h, HY_KEY_REVEAL_PLAYER)
        local boolean wasVisible = LoadBoolean(HY, h, HY_KEY_WAS_VISIBLE)

        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)
        if wasVisible then
            call CreateFogModifierTimedForPlayer(enemyPlayer, .2, x, y, 500)
        endif

        set t = null
        set enemyPlayer = null
        return false
    endfunction

    private function SpawnCogDeathDummy takes unit cog returns nothing
        local real x = GetUnitX(cog)
        local real y = GetUnitY(cog)
        local player ownerPlayer = GetOwningPlayer(cog)
        local unit dummy = CreateUnit(ownerPlayer, COG_DEATH_DUMMY_ID, x, y, 0)

        call KillUnit(dummy)

        set ownerPlayer = null
        set dummy = null
    endfunction

    private function DestroyAllCogs takes integer h, real x, real y, boolean wasVisible, player enemyPlayer returns nothing
        local unit cog1 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 1)
        local unit cog2 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 2)
        local unit cog3 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 3)
        local unit cog4 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 4)
        local unit cog5 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 5)
        local unit cog6 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 6)
        local unit cog7 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 7)
        local unit cog8 = LoadUnitHandle(HY, h, HY_KEY_COG_BASE + 8)
        local trigger t = CreateTrigger()

        call TriggerRegisterTimerEvent(t, .1, false)
        call TriggerAddCondition(t, Condition(function OnFogRevealCleanup))
        call SaveReal(HY, GetHandleId(t), HY_KEY_CENTER_X, x * 1.)
        call SaveReal(HY, GetHandleId(t), HY_KEY_CENTER_Y, y * 1.)
        call SavePlayerHandle(HY, GetHandleId(t), HY_KEY_REVEAL_PLAYER, enemyPlayer)
        call SaveBoolean(HY, GetHandleId(t), HY_KEY_WAS_VISIBLE, wasVisible)

        call SpawnCogDeathDummy(cog1)
        call RemoveUnit(cog1)
        call SpawnCogDeathDummy(cog2)
        call RemoveUnit(cog2)
        call SpawnCogDeathDummy(cog3)
        call RemoveUnit(cog3)
        call SpawnCogDeathDummy(cog4)
        call RemoveUnit(cog4)
        call SpawnCogDeathDummy(cog5)
        call RemoveUnit(cog5)
        call SpawnCogDeathDummy(cog6)
        call RemoveUnit(cog6)
        call SpawnCogDeathDummy(cog7)
        call RemoveUnit(cog7)
        call SpawnCogDeathDummy(cog8)
        call RemoveUnit(cog8)

        set t = null
        set cog1 = null
        set cog2 = null
        set cog3 = null
        set cog4 = null
        set cog5 = null
        set cog6 = null
        set cog7 = null
        set cog8 = null
    endfunction

    private function RegisterCog takes unit cog, integer h, integer idx, player enemyPlayer returns nothing
        if IsUnitVisibleToPlayer(cog, enemyPlayer) then
            call SaveBoolean(HY, h, HY_KEY_WAS_VISIBLE, true)
        endif
        call SaveUnitHandle(HY, h, HY_KEY_COG_BASE + idx, cog)
    endfunction

    private function OnCogsTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local real duration = LoadReal(HY, h, HY_KEY_DURATION)
        local integer count = GetTriggerEvalCount(t)

        if count > R2I(duration * 10) then
            call DestroyAllCogs(h, LoadReal(HY, h, HY_KEY_CENTER_X), LoadReal(HY, h, HY_KEY_CENTER_Y), LoadBoolean(HY, h, HY_KEY_WAS_VISIBLE), LoadPlayerHandle(HY, h, HY_KEY_ENEMY_PLAYER))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call CheckOuterShockRing(t, LoadUnitHandle(HY, h, HY_KEY_OWNER), LoadReal(HY, h, HY_KEY_CENTER_X), LoadReal(HY, h, HY_KEY_CENTER_Y), LoadReal(HY, h, HY_KEY_RADIUS), LoadInteger(HY, h, HY_KEY_LEVEL))
        endif

        set t = null
        return false
    endfunction

    private function PullUnitToCenter takes nothing returns nothing
        call SetUnitX(GetEnumUnit(), GetUnitX(TempUnit))
        call SetUnitY(GetEnumUnit(), GetUnitY(TempUnit))
    endfunction

    private function OnDeployCogs takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_OWNER)
        local integer level = GetUnitAbilityLevel(caster, POWER_COGS_ABILITY_ID)
        local real x1 = R2I(GetUnitX(caster)) - ModuloInteger(R2I(GetUnitX(caster)), 64)
        local real y1 = R2I(GetUnitY(caster)) - ModuloInteger(R2I(GetUnitY(caster)), 64)
        local real x2
        local real y2
        local real radius = 128
        local unit cog
        local real duration = 4 + level
        local group g
        local rect searchRect
        local player enemyPlayer
        local real cogLife = 3

        if level < 4 then
            set cogLife = 2
        endif
        if IsPlayerSentinel(GetOwningPlayer(caster)) then
            set enemyPlayer = ScourgePlayers[0]
        else
            set enemyPlayer = SentinelPlayers[0]
        endif
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set t = CreateTrigger()
        set h = GetHandleId(t)
        call SaveBoolean(HY, h, HY_KEY_WAS_VISIBLE, false)
        set g = AllocationGroup(149)
        set radius = radius + 110
        set searchRect = Rect(x1 - radius, y1 - radius, x1 + radius, y1 + radius)
        set radius = radius - 110
        set TempUnit = caster
        call GroupEnumUnitsInRect(g, searchRect, Condition(function D7X))
        call RemoveRect(searchRect)

        set x2 = x1 + radius
        set y2 = y1
        set cog = CreateUnit(GetOwningPlayer(caster), COG_UNIT_ID, x2, y2, 0)
        call SetWidgetLife(cog, cogLife)
        call SetUnitPosition(cog, x2, y2)
        call RegisterCog(cog, h, 1, enemyPlayer)

        set x2 = x1 + radius
        set y2 = y1 + radius
        set cog = CreateUnit(GetOwningPlayer(caster), COG_UNIT_ID, x2, y2, 0)
        call SetUnitPosition(cog, x2, y2)
        call SetWidgetLife(cog, cogLife)
        call RegisterCog(cog, h, 2, enemyPlayer)

        set x2 = x1
        set y2 = y1 + radius
        set cog = CreateUnit(GetOwningPlayer(caster), COG_UNIT_ID, x2, y2, 0)
        call SetUnitPosition(cog, x2, y2)
        call SetWidgetLife(cog, cogLife)
        call RegisterCog(cog, h, 3, enemyPlayer)

        set x2 = x1 - radius
        set y2 = y1 + radius
        set cog = CreateUnit(GetOwningPlayer(caster), COG_UNIT_ID, x2, y2, 0)
        call SetUnitPosition(cog, x2, y2)
        call SetWidgetLife(cog, cogLife)
        call RegisterCog(cog, h, 4, enemyPlayer)

        set x2 = x1 - radius
        set y2 = y1
        set cog = CreateUnit(GetOwningPlayer(caster), COG_UNIT_ID, x2, y2, 0)
        call SetUnitPosition(cog, x2, y2)
        call SetWidgetLife(cog, cogLife)
        call RegisterCog(cog, h, 5, enemyPlayer)

        set x2 = x1 - radius
        set y2 = y1 - radius
        set cog = CreateUnit(GetOwningPlayer(caster), COG_UNIT_ID, x2, y2, 0)
        call SetUnitPosition(cog, x2, y2)
        call SetWidgetLife(cog, cogLife)
        call RegisterCog(cog, h, 6, enemyPlayer)

        set x2 = x1
        set y2 = y1 - radius
        set cog = CreateUnit(GetOwningPlayer(caster), COG_UNIT_ID, x2, y2, 0)
        call SetUnitPosition(cog, x2, y2)
        call SetWidgetLife(cog, cogLife)
        call RegisterCog(cog, h, 7, enemyPlayer)

        set x2 = x1 + radius
        set y2 = y1 - radius
        set cog = CreateUnit(GetOwningPlayer(caster), COG_UNIT_ID, x2, y2, 0)
        call SetUnitPosition(cog, x2, y2)
        call SetWidgetLife(cog, cogLife)
        call RegisterCog(cog, h, 8, enemyPlayer)

        call TriggerRegisterTimerEvent(t, .1, true)
        call TriggerAddCondition(t, Condition(function OnCogsTick))
        call SaveReal(HY, h, HY_KEY_DURATION, duration * 1.)
        call SaveReal(HY, h, HY_KEY_CENTER_X, x1 * 1.)
        call SaveReal(HY, h, HY_KEY_CENTER_Y, y1 * 1.)
        call SaveReal(HY, h, HY_KEY_RADIUS, radius * 1.)
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, caster)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SavePlayerHandle(HY, h, HY_KEY_ENEMY_PLAYER, enemyPlayer)
        call ForGroup(g, function PullUnitToCenter)
        call DeallocateGroup(g)

        set t = null
        set g = null
        set caster = null
        set cog = null
        set searchRect = null
        set enemyPlayer = null
        return false
    endfunction

    function PowerCogsOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()

        call TriggerRegisterTimerEvent(t, .1, false)
        call TriggerAddCondition(t, Condition(function OnDeployCogs))
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, caster)

        set t = null
        set caster = null
    endfunction

endscope
