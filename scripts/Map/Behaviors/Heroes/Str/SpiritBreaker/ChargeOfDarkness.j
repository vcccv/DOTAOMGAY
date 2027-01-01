scope ChargeOfDarkness

    globals
        private constant integer CHARGE_ABILITY_ID = 'A1P8'
        private constant integer TARGET_VISION_ABILITY_ID = 'A315'

        private constant integer HT_KEY_CASTER = 0
        private constant integer HT_KEY_LEVEL = 0
        private constant integer HT_KEY_SPEED = 0
        private constant integer HT_KEY_TARGET = 1
        private constant integer HT_KEY_HIT_GROUP = 2
        private constant integer HT_KEY_CASTER_FX = 3
        private constant integer HT_KEY_TARGET_FX1 = 4
        private constant integer HT_KEY_TARGET_FX2 = 5
    endglobals

    private function FindNextTargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local unit caster = Temp__ArrayUnit[0]
        local real x1
        local real y1
        local real x2
        local real y2
        local real dist

        if IsUnitEnemy(caster, GetOwningPlayer(candidate)) and IsUnitType(candidate, UNIT_TYPE_STRUCTURE) == false and not IsUnitWard(candidate) and IsUnitVisibleToPlayer(candidate, GetOwningPlayer(caster)) and UnitAlive(candidate) and (IsUnitType(candidate, UNIT_TYPE_ANCIENT) == false or DRX(candidate)) and IsUnitMagicImmune(candidate) == false then
            set caster = Temp__ArrayUnit[2]
            set x1 = GetWidgetX(caster)
            set y1 = GetWidgetY(caster)
            set x2 = GetWidgetX(candidate)
            set y2 = GetWidgetY(candidate)
            set dist = SquareRoot((x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2))
            if Temp__ArrayReal[0] > dist then
                set Temp__ArrayUnit[1] = candidate
                set Temp__ArrayReal[0] = dist
            endif
        endif

        set candidate = null
        set caster = null
        return false
    endfunction

    private function RetargetDeadTarget takes unit caster, unit deadTarget, integer h returns boolean
        local string effectPath = ""

        set Temp__ArrayUnit[0] = caster
        set Temp__ArrayUnit[1] = null
        set Temp__ArrayUnit[2] = deadTarget
        set Temp__ArrayReal[0] = 99999.
        call GroupEnumUnitsInArea(AK, GetWidgetX(deadTarget), GetWidgetY(deadTarget), 4000, Condition(function FindNextTargetFilter))
        if Temp__ArrayUnit[1] == null then
            call IssueImmediateOrderById(caster, 851972)
            return true
        endif
        if Temp__ArrayUnit[1] != null then
            call UnitAddPermanentAbility(Temp__ArrayUnit[1], TARGET_VISION_ABILITY_ID)
            call GHX(Temp__ArrayUnit[1], caster, TARGET_VISION_ABILITY_ID)
            call SaveUnitHandle(ObjectHashTable, GetHandleId(caster), StringHash("ChargedUnit"), Temp__ArrayUnit[1])
        endif
        if IsPlayerAlly(LocalPlayer, GetOwningPlayer(caster)) or IsPlayerObserverEx(LocalPlayer) then
            set effectPath = "Abilities\\Spells\\Other\\HowlOfTerror\\HowlTarget.mdl"
        endif
        call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, HT_KEY_TARGET_FX2))
        call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, HT_KEY_TARGET_FX1))
        call SaveEffectHandle(ObjectHashTable, h, HT_KEY_TARGET_FX1, AddSpecialEffectTarget(effectPath, Temp__ArrayUnit[1], "overhead"))
        call SaveEffectHandle(ObjectHashTable, h, HT_KEY_TARGET_FX2, AddSpecialEffectTarget(effectPath, Temp__ArrayUnit[1], "overhead"))
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, Temp__ArrayUnit[1])
        call UnitRemoveAbility(Temp__ArrayUnit[2], TARGET_VISION_ABILITY_ID)
        return false
    endfunction

    private function CleanupCharge takes timer t, unit caster, unit target, integer h returns nothing
        call SetUnitTimeScale(caster, 1)
        call SetUnitPathing(caster, true)
        call SetUnitAnimation(caster, "stand")
        call SetUnitVertexColorEx(caster, -1, -1, -1, 255)
        if LoadUnitHandle(ObjectHashTable, GetHandleId(caster), StringHash("ChargedUnit")) != null then
            call UnitRemoveAbility(LoadUnitHandle(ObjectHashTable, GetHandleId(caster), StringHash("ChargedUnit")), TARGET_VISION_ABILITY_ID)
        endif
        call UnitRemoveAbility(target, TARGET_VISION_ABILITY_ID)
        call SaveBoolean(ObjectHashTable, GetHandleId(caster), CHARGE_ABILITY_ID, false)
        call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, HT_KEY_TARGET_FX2))
        call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, HT_KEY_TARGET_FX1))
        call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, HT_KEY_CASTER_FX))
        call DeallocateGroup(LoadGroupHandle(ObjectHashTable, h, HT_KEY_HIT_GROUP))
        call DestroyTimerAndFlushHT_P(t)
    endfunction

    private function BashPathUnitsFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local unit caster = Temp__ArrayUnit[0]
        local group hitGroup = LoadGroupHandle(ObjectHashTable, XK[0], HT_KEY_HIT_GROUP)

        if IsUnitEnemy(caster, GetOwningPlayer(candidate)) and IsUnitInGroup(candidate, hitGroup) == false and candidate != Temp__ArrayUnit[1] and IsUnitType(candidate, UNIT_TYPE_STRUCTURE) == false and not IsUnitWard(candidate) and UnitAlive(candidate) and (IsUnitType(candidate, UNIT_TYPE_ANCIENT) == false or DRX(candidate)) then
            call GroupAddUnit(hitGroup, candidate)
            call GreaterBashApply(caster, candidate, false, 3)
        endif

        set candidate = null
        set caster = null
        set hitGroup = null
        return false
    endfunction

    private function OnChargeTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(ObjectHashTable, h, HT_KEY_CASTER)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_TARGET)
        local real x1 = GetWidgetX(caster)
        local real y1 = GetWidgetY(caster)
        local real dist
        local real angle
        local real speed
        local real x2
        local real y2
        local integer level

        if LoadBoolean(ObjectHashTable, GetHandleId(caster), CHARGE_ABILITY_ID) == false or (IsUnitDeath(target) and RetargetDeadTarget(caster, target, h)) then
            call CleanupCharge(t, caster, target, h)
            set t = null
            set target = null
            set caster = null
            return
        endif

        set x2 = GetWidgetX(target)
        set y2 = GetWidgetY(target)
        set speed = LoadReal(ObjectHashTable, h, HT_KEY_SPEED)
        set dist = SquareRoot((x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2))
        if 100 > dist then
            set level = LoadInteger(ObjectHashTable, h, HT_KEY_LEVEL)
            call CleanupCharge(t, caster, target, h)
            call IssueTargetOrderById(caster, 851983, target)
            call SetUnitAnimation(caster, "attack")
            call GreaterBashApply(caster, target, true, 3)
            call CommonUnitAddStun(target, (.4 * level) + .8, false)
            set t = null
            set target = null
            set caster = null
            return
        endif

        set angle = Atan2(y2 - y1, x2 - x1)
        set XK[0] = h
        set x2 = x1 + speed * Cos(angle)
        set y2 = y1 + speed * Sin(angle)
        set Temp__ArrayUnit[0] = caster
        set Temp__ArrayUnit[1] = target
        call SetUnitFacing(caster, angle * bj_RADTODEG)
        call SetUnitX(caster, x2)
        call SetUnitY(caster, y2)
        call GroupEnumUnitsInArea(AK, x2, y2, 300, Condition(function BashPathUnitsFilter))

        set t = null
        set target = null
        set caster = null
    endfunction

    function ChargeOfDarknessOnEndCast takes nothing returns nothing
        local unit target = LoadUnitHandle(ObjectHashTable, GetHandleId(GetTriggerUnit()), StringHash("ChargedUnit"))
        call SaveBoolean(ObjectHashTable, GetHandleId(GetTriggerUnit()), CHARGE_ABILITY_ID, false)
        call UnitRemoveAbility(target, TARGET_VISION_ABILITY_ID)
        set target = null
    endfunction

    private function StartCharge takes unit caster, integer level returns nothing
        local timer t = CreateTimer()
        local unit target = GetSpellTargetUnit()
        local integer h = GetHandleId(t)
        local integer casterH = GetHandleId(caster)
        local string effectPath = ""

        if IsPlayerAlly(LocalPlayer, GetOwningPlayer(caster)) or IsPlayerObserverEx(LocalPlayer) then
            set effectPath = "Abilities\\Spells\\Other\\HowlOfTerror\\HowlTarget.mdl"
            call PingMinimapEx(GetWidgetX(target), GetWidgetY(target), 2, 255, 255, 255, false)
        endif
        call SetUnitPathing(caster, false)
        call SetUnitTimeScale(caster, 2.5)
        call SetUnitAnimationByIndex(caster, LoadInteger(ObjectHashTable, GetUnitTypeId(caster), CHARGE_ABILITY_ID))
        call SetUnitVertexColorEx(caster, -1, -1, -1, 100)
        call UnitAddPermanentAbility(target, TARGET_VISION_ABILITY_ID)
        call GHX(target, caster, TARGET_VISION_ABILITY_ID)
        call SaveBoolean(ObjectHashTable, casterH, CHARGE_ABILITY_ID, true)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_CASTER, caster)
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_TARGET, target)
        call SaveUnitHandle(ObjectHashTable, casterH, StringHash("ChargedUnit"), target)
        call SaveGroupHandle(ObjectHashTable, h, HT_KEY_HIT_GROUP, AllocationGroup(396))
        call SaveEffectHandle(ObjectHashTable, h, HT_KEY_CASTER_FX, AddSpecialEffectTarget("war3mapImported\\ShockwaveMissilePurple.mdx", caster, "origin"))
        call SaveEffectHandle(ObjectHashTable, h, HT_KEY_TARGET_FX1, AddSpecialEffectTarget(effectPath, target, "overhead"))
        call SaveEffectHandle(ObjectHashTable, h, HT_KEY_TARGET_FX2, AddSpecialEffectTarget(effectPath, target, "overhead"))
        call SaveInteger(ObjectHashTable, h, HT_KEY_LEVEL, level)
        call SaveReal(ObjectHashTable, h, HT_KEY_SPEED, level * 1.25 + 13.75)
        call TimerStart(t, .025, true, function OnChargeTick)

        set target = null
        set t = null
    endfunction

    function ChargeOfDarknessOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, CHARGE_ABILITY_ID)

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call StartCharge(caster, level)
        endif

        set caster = null
    endfunction

    function ChargeOfDarknessOnLearn takes nothing returns nothing
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(GetTriggerUnit()), 'A179', false)
    endfunction

endscope
