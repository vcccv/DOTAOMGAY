scope PsionicTrap

    globals
        constant integer SKILL_INDEX_PSIONIC_TRAP = GetHeroSKillIndexBySlot(HERO_INDEX_TEMPLAR_ASSASSIN, 4)
        constant integer TEMPLAR_ASSASSIN_TRAP_ABILITY_ID = 'A0RQ'
        private constant integer CHARGE_TIMER_KEY = 'A0RP'
    endglobals

    function PsionicTrapOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif
        call UnitAddPermanentAbility(owner, TEMPLAR_ASSASSIN_TRAP_ABILITY_ID)
        set owner = null
    endfunction

    function PsionicTrapOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif
        call UnitRemoveAbility(owner, TEMPLAR_ASSASSIN_TRAP_ABILITY_ID)
        set owner = null
    endfunction

    private function OnTrapChargeTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer charge = LoadInteger(ObjectHashTable, h, 0)
        local integer trapH = LoadInteger(ObjectHashTable, h, 1)
        if LoadTimerHandle(ObjectHashTable, trapH, CHARGE_TIMER_KEY) != tm then
            call DestroyTimerAndFlushHT_P(tm)
            set tm = null
            return
        endif
        if not IsUnitDeath(LoadUnitHandle(ObjectHashTable, h, 0)) then
            set charge = charge + 1
            call SaveInteger(ObjectHashTable, h, 0, charge)
            call SaveInteger(ObjectHashTable, trapH, 1, charge)
            if charge < 4 then
                set tm = null
                return
            endif
        endif
        call RemoveSavedHandle(ObjectHashTable, trapH, CHARGE_TIMER_KEY)
        call DestroyTimerAndFlushHT_P(tm)
        set tm = null
    endfunction

    // 引爆、被击毁和超限替换共用清理。仅回收该陷阱保存的载体，不搜索附近的其他光环。
    private function RemoveTrap takes unit trapUnit returns nothing
        local integer h = GetHandleId(trapUnit)
        local unit aura = LoadUnitHandle(ObjectHashTable, h, 1)
        local timer tm = LoadTimerHandle(ObjectHashTable, h, CHARGE_TIMER_KEY)
        call RemoveSavedHandle(ObjectHashTable, h, 0)
        call RemoveSavedHandle(ObjectHashTable, h, 1)
        call RemoveSavedInteger(ObjectHashTable, h, 0)
        call RemoveSavedInteger(ObjectHashTable, h, 1)
        call RemoveSavedInteger(ObjectHashTable, h, 2)
        if tm != null then
            call RemoveSavedHandle(ObjectHashTable, h, CHARGE_TIMER_KEY)
            call DestroyTimerAndFlushHT_P(tm)
        endif
        if GetUnitTypeId(aura) == 'e01V' then
            call RemoveUnit(aura)
        endif
        call RemoveUnit(trapUnit)
        set aura = null
        set tm = null
    endfunction

    private function DetonateTrap takes unit trapUnit returns nothing
        local integer h = GetHandleId(trapUnit)
        local integer slowId = 'A510' + LoadInteger(ObjectHashTable, h, 1)
        local unit owner = LoadUnitHandle(ObjectHashTable, h, 0)
        local unit target
        local group targets
        local real x = GetWidgetX(trapUnit)
        local real y = GetWidgetY(trapUnit)
        if owner == null then
            return
        endif
        // 先解除引爆入口，伤害回调重入时不能再次触发同一个陷阱。
        call RemoveSavedHandle(ObjectHashTable, h, 0)
        set owner = PlayerHeroes[GetPlayerId(GetOwningPlayer(owner))]
        set targets = AllocationGroup(172)
        call GroupEnumUnitsInArea(targets, x, y, 400, null)
        loop
            set target = FirstOfGroup(targets)
            exitwhen target == null
            call GroupRemoveUnit(targets, target)
            if UnitAlive(target) and IsUnitEnemy(trapUnit, GetOwningPlayer(target)) and not IsUnitWard(target) and not IsUnitType(target, UNIT_TYPE_STRUCTURE) and (not IsUnitType(target, UNIT_TYPE_ANCIENT) or DRX(target)) then
                call UnitAddAbilityLevel1ToTimed(target, slowId, 'B08M', 5)
                call UnitDamageTargetEx(owner, target, 3, 75)
            endif
        endloop
        call DeallocateGroup(targets)
        call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Items\\TomeOfRetraining\\TomeOfRetrainingCaster.mdl", x, y))
        call RemoveTrap(trapUnit)
        set targets = null
        set owner = null
    endfunction

    private function FindNearestTrapFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local real dist
        local real dx
        local real dy
        if GetUnitTypeId(candidate) == 'e020' and GetWidgetLife(candidate) > .405 and HaveSavedHandle(ObjectHashTable, GetHandleId(candidate), 0) then
            set dx = GetWidgetX(candidate) - Temp__ArrayReal[1]
            set dy = GetWidgetY(candidate) - Temp__ArrayReal[2]
            set dist = SquareRoot(dx * dx + dy * dy)
            if Temp__ArrayReal[0] > dist then
                set Temp__ArrayUnit[0] = candidate
                set Temp__ArrayReal[0] = dist
            endif
        endif
        set candidate = null
        return false
    endfunction

    private function FindOldestTrapFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local integer trapSeq
        if GetUnitTypeId(candidate) == 'e020' and GetWidgetLife(candidate) > .405 and HaveSavedHandle(ObjectHashTable, GetHandleId(candidate), 0) then
            set trapSeq = LoadInteger(ObjectHashTable, GetHandleId(candidate), 2)
            if XK[0] == 0 or XK[1] > trapSeq then
                set XK[1] = trapSeq
                set Temp__ArrayUnit[0] = candidate
            endif
            set XK[0] = XK[0] + 1
        endif
        set candidate = null
        return false
    endfunction

    private function EnforceTrapLimit takes player ownerPlayer, integer maxTraps returns nothing
        set XK[0] = 0
        call GroupEnumUnitsOfPlayer(AK, ownerPlayer, Condition(function FindOldestTrapFilter))
        if XK[0] > maxTraps then
            call RemoveTrap(Temp__ArrayUnit[0])
        endif
        set Temp__ArrayUnit[0] = null
    endfunction

    function PsionicTrapDetonateOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit trapUnit = caster
        if GetUnitTypeId(caster) != 'e020' then
            set Temp__ArrayUnit[0] = null
            set Temp__ArrayReal[0] = 99999
            set Temp__ArrayReal[1] = GetWidgetX(caster)
            set Temp__ArrayReal[2] = GetWidgetY(caster)
            call GroupEnumUnitsOfPlayer(AK, GetOwningPlayer(caster), Condition(function FindNearestTrapFilter))
            set trapUnit = Temp__ArrayUnit[0]
            set Temp__ArrayUnit[0] = null
        endif
        if trapUnit != null then
            call DetonateTrap(trapUnit)
        endif
        set trapUnit = null
        set caster = null
    endfunction

    function PsionicTrapOnUnitDeath takes nothing returns nothing
        if GetUnitTypeId(UEDyingUnit) == 'e020' then
            call DetonateTrap(UEDyingUnit)
        endif
    endfunction

    function PsionicTrapOnInitializer takes nothing returns nothing
        call RegisterUnitDeathMethod("PsionicTrapOnUnitDeath")
    endfunction

    function PsionicTrapOnSpellEffect takes nothing returns nothing
        local timer tm
        local unit caster = GetTriggerUnit()
        local player casterPlayer = GetOwningPlayer(caster)
        local unit trapUnit = CreateUnit(casterPlayer, 'e020', GetSpellTargetX(), GetSpellTargetY(), 0)
        local integer casterH = GetHandleId(caster)
        local integer trapSeq = LoadInteger(ObjectHashTable, casterH, 'A0RP')
        local integer maxTraps = 2 + 3 * (GetUnitAbilityLevel(caster, 'A0RP') + GetUnitAbilityLevel(caster, 'A449'))
        local boolean hasScepter = GetUnitAbilityLevel(caster, 'A449') > 0
        local integer trapH
        local integer tmH
        local unit visualDummy
        call SaveInteger(ObjectHashTable, casterH, 'A0RP', trapSeq + 1)
        set trapH = GetHandleId(trapUnit)
        call SaveUnitHandle(ObjectHashTable, trapH, 0, caster)
        call SaveInteger(ObjectHashTable, trapH, 0, 0)
        call SaveInteger(ObjectHashTable, trapH, 1, 0)
        call SaveInteger(ObjectHashTable, trapH, 2, trapSeq)
        call TriggerRegisterUnitEvent(UnitEventMainTrig, trapUnit, EVENT_UNIT_SPELL_EFFECT)
        call W1E(trapUnit)
        if hasScepter then
            call SaveInteger(ObjectHashTable, trapH, 1, 4)
            set visualDummy = CreateUnit(casterPlayer, 'e01V', GetSpellTargetX(), GetSpellTargetY(), 0)
            call UnitAddAbility(visualDummy, 'A44B')
            call SaveUnitHandle(ObjectHashTable, trapH, 1, visualDummy)
            set visualDummy = null
        else
            set tm = CreateTimer()
            set tmH = GetHandleId(tm)
            call SaveInteger(ObjectHashTable, tmH, 0, 0)
            call SaveInteger(ObjectHashTable, tmH, 1, trapH)
            call SaveUnitHandle(ObjectHashTable, tmH, 0, trapUnit)
            call SaveTimerHandle(ObjectHashTable, trapH, CHARGE_TIMER_KEY, tm)
            call TimerStart(tm, 1, true, function OnTrapChargeTick)
            set tm = null
        endif
        call EnforceTrapLimit(casterPlayer, maxTraps)
        set trapUnit = null
        set casterPlayer = null
        set caster = null
    endfunction

endscope
