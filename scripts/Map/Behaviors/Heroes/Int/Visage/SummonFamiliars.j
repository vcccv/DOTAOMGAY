scope SummonFamiliars

    //***************************************************************************
    //*
    //*  召唤佣兽
    //*
    //***************************************************************************
    globals
        private key FAMILIAR_ATTACK_DAMAGE_BONUS

        private constant integer HY_KEY_FAMILIAR = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_ELAPSED_SEC = 28
        private constant integer HY_KEY_DAMAGE_CHARGES = 194
    endglobals

    private function IsStoneFormFamiliar takes unit candidate returns boolean
        local integer unitTypeId = GetUnitTypeId(candidate)
        return unitTypeId == 'u017' or unitTypeId == 'u019' or unitTypeId == 'u018' or unitTypeId == 'u01A' or unitTypeId == 'u01B' or unitTypeId == 'u01C' or unitTypeId == 'u01U' or unitTypeId == 'u01V' or unitTypeId == 'u01W'
    endfunction

    private function ApplyFamiliarHitDamage takes nothing returns nothing
        local real life = GetWidgetLife(DETarget)
        local real damage = 2500

        if IsUnitType(DESource, UNIT_TYPE_HERO) then
            set damage = 10000
        elseif IsUnitType(DESource, UNIT_TYPE_STRUCTURE) then
            set damage = 5000
        endif

        if life > damage + 100.5 then
            call SetWidgetLife(DETarget, life - damage + GetEventDamage())
        else
            call UnitDamageTargetEx(DESource, DETarget, 2, 9999999)
        endif
    endfunction

    function FamiliarOnAttackedDamage takes nothing returns nothing
        if IsUnitFamiliarById(GetUnitTypeId(DETarget)) then
            call ApplyFamiliarHitDamage()
        endif
    endfunction

    private function OnStoneFormCast takes nothing returns nothing
        local integer level
        local unit familiar = GetTriggerUnit()
        local unit dummy

        if IsStoneFormFamiliar(familiar) then
            set familiar = null
            return
        endif

        set dummy = CreateUnit(GetOwningPlayer(familiar), 'e00E', GetUnitX(familiar), GetUnitY(familiar), 0)
        if GetUnitTypeId(familiar) == 'u014' or GetUnitTypeId(familiar) == 'u01D' or GetUnitTypeId(familiar) == 'u01R' then
            set level = 1
        elseif GetUnitTypeId(familiar) == 'u015' or GetUnitTypeId(familiar) == 'u01E' or GetUnitTypeId(familiar) == 'u01S' then
            set level = 2
        else
            set level = 3
        endif

        call UnitAddPermanentAbility(dummy, 'A1NF')
        call SetUnitAbilityLevel(dummy, 'A1NF', level)
        call IssueImmediateOrderById(dummy, 852127)

        set familiar = null
        set dummy = null
    endfunction

    private function FamiliarAddAttack takes unit familiar, integer charges, integer level returns nothing
        local integer damagePerCharge = 0
        local integer bonus

        if familiar == null then
            return
        endif

        set bonus = Table[GetHandleId(familiar)].integer[FAMILIAR_ATTACK_DAMAGE_BONUS]
        call UnitSubStateBonus(familiar, bonus, UNIT_BONUS_ATTACK_DAMAGE)
        if level == 1 then
            set damagePerCharge = 8
        elseif level == 2 then
            set damagePerCharge = 14
        elseif level == 3 then
            set damagePerCharge = 22
        endif
        set bonus = charges * damagePerCharge
        set Table[GetHandleId(familiar)].integer[FAMILIAR_ATTACK_DAMAGE_BONUS] = bonus
        call UnitAddStateBonus(familiar, bonus, UNIT_BONUS_ATTACK_DAMAGE)
    endfunction

    private function FamiliarOnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit familiar = LoadUnitHandle(HY, h, HY_KEY_FAMILIAR)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer elapsed = LoadInteger(HY, h, HY_KEY_ELAPSED_SEC)
        local integer charges = LoadInteger(HY, h, HY_KEY_DAMAGE_CHARGES)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED then
            if GetAttacker() == familiar then
                set charges = IMaxBJ(charges - 1, 0)
                call SaveInteger(HY, h, HY_KEY_DAMAGE_CHARGES, charges)
                call FamiliarAddAttack(familiar, charges, level)
            endif
        else
            set elapsed = elapsed + 1
            call SaveInteger(HY, h, HY_KEY_ELAPSED_SEC, elapsed)
            if ModuloInteger(elapsed, 15) == 0 then
                set charges = IMinBJ(charges + 1, 7)
                call SaveInteger(HY, h, HY_KEY_DAMAGE_CHARGES, charges)
            endif
            if IsStoneFormFamiliar(familiar) then
                set charges = 7
                call SaveInteger(HY, h, HY_KEY_DAMAGE_CHARGES, charges)
            endif
            call FamiliarAddAttack(familiar, charges, level)
            if IsStoneFormFamiliar(familiar) then
                call SetWidgetLife(familiar, GetWidgetLife(familiar) + 31.25 + 18.75 * level)
            endif
        endif

        set t = null
        set familiar = null
        return false
    endfunction

    private function KillExistingFamiliarsFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local integer unitTypeId = GetUnitTypeId(candidate)

        if unitTypeId == 'u014' or unitTypeId == 'u015' or unitTypeId == 'u016' or unitTypeId == 'u01D' or unitTypeId == 'u01E' or unitTypeId == 'u01F' or unitTypeId == 'u01R' or unitTypeId == 'u01S' or unitTypeId == 'u01T' or IsStoneFormFamiliar(candidate) then
            call KillUnit(candidate)
        endif

        set candidate = null
        return false
    endfunction

    function FamiliarsOnSpellEffect takes nothing returns nothing
        local group g = AllocationGroup(409)
        local unit caster = GetTriggerUnit()
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local integer level = GetUnitAbilityLevel(caster, 'A1NE')
        local unit familiar1 = null
        local unit familiar2 = null
        local unit familiar3 = null
        local trigger t
        local integer h
        local boolean isUpgraded = false
        local integer synergyLevel

        call GroupEnumUnitsOfPlayer(g, GetOwningPlayer(caster), Condition(function KillExistingFamiliarsFilter))
        call DeallocateGroup(g)

        if level == 0 then
            set level = GetUnitAbilityLevel(caster, 'A2IG')
            set isUpgraded = true
        endif

        if level == 1 then
            set familiar1 = CreateUnit(GetOwningPlayer(caster), 'u014', x + 75, y + 75, GetUnitFacing(caster))
            set familiar2 = CreateUnit(GetOwningPlayer(caster), 'u01D', x - 75, y - 75, GetUnitFacing(caster))
        elseif level == 2 then
            set familiar1 = CreateUnit(GetOwningPlayer(caster), 'u015', x + 75, y + 75, GetUnitFacing(caster))
            set familiar2 = CreateUnit(GetOwningPlayer(caster), 'u01E', x - 75, y - 75, GetUnitFacing(caster))
        elseif level == 3 then
            set familiar1 = CreateUnit(GetOwningPlayer(caster), 'u016', x + 75, y + 75, GetUnitFacing(caster))
            set familiar2 = CreateUnit(GetOwningPlayer(caster), 'u01F', x - 75, y - 75, GetUnitFacing(caster))
        endif

        set synergyLevel = GetUnitAbilityLevel(caster, 'A0A8')
        call SelectUnitAddForPlayer(familiar1, GetOwningPlayer(caster))
        call SelectUnitAddForPlayer(familiar2, GetOwningPlayer(caster))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\RaiseSkeletonWarrior\\RaiseSkeleton.mdl", familiar1, "origin"))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\RaiseSkeletonWarrior\\RaiseSkeleton.mdl", familiar2, "origin"))

        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerRegisterDeathEvent(t, familiar1)
        call TriggerAddCondition(t, Condition(function FamiliarOnEvent))
        call SaveUnitHandle(HY, h, HY_KEY_FAMILIAR, familiar1)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_ELAPSED_SEC, 0)
        call SaveInteger(HY, h, HY_KEY_DAMAGE_CHARGES, 7)
        call FamiliarAddAttack(familiar1, 7, level)

        set t = CreateTrigger()
        set h = GetHandleId(t)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerRegisterDeathEvent(t, familiar2)
        call TriggerAddCondition(t, Condition(function FamiliarOnEvent))
        call SaveUnitHandle(HY, h, HY_KEY_FAMILIAR, familiar2)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_ELAPSED_SEC, 0)
        call SaveInteger(HY, h, HY_KEY_DAMAGE_CHARGES, 7)
        call FamiliarAddAttack(familiar2, 7, level)

        if isUpgraded then
            if level == 1 then
                set familiar3 = CreateUnit(GetOwningPlayer(caster), 'u01R', x + 75, y, GetUnitFacing(caster))
            elseif level == 2 then
                set familiar3 = CreateUnit(GetOwningPlayer(caster), 'u01S', x + 75, y, GetUnitFacing(caster))
            elseif level == 3 then
                set familiar3 = CreateUnit(GetOwningPlayer(caster), 'u01T', x + 75, y, GetUnitFacing(caster))
            endif
            call SelectUnitAddForPlayer(familiar3, GetOwningPlayer(caster))
            call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Undead\\RaiseSkeletonWarrior\\RaiseSkeleton.mdl", familiar3, "origin"))
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ATTACKED)
            call TriggerRegisterTimerEvent(t, 1, true)
            call TriggerRegisterDeathEvent(t, familiar3)
            call TriggerAddCondition(t, Condition(function FamiliarOnEvent))
            call SaveUnitHandle(HY, h, HY_KEY_FAMILIAR, familiar3)
            call SaveInteger(HY, h, HY_KEY_LEVEL, level)
            call SaveInteger(HY, h, HY_KEY_ELAPSED_SEC, 0)
            call SaveInteger(HY, h, HY_KEY_DAMAGE_CHARGES, 7)
            call FamiliarAddAttack(familiar3, 7, level)
        endif

        if synergyLevel > 0 then
            call RGX(familiar1, synergyLevel)
            call RGX(familiar2, synergyLevel)
            call RGX(familiar3, synergyLevel)
        endif

        set g = null
        set caster = null
        set familiar1 = null
        set familiar2 = null
        set familiar3 = null
        set t = null
    endfunction

    private function FamiliarsStoneFormCondition takes nothing returns boolean
        local integer abilityId = GetSpellAbilityId()
        if abilityId == 'A1NB' or abilityId == 'A1NC' or abilityId == 'A1ND' or abilityId == 'A1NL' or abilityId == 'A1NM' or abilityId == 'A1NN' or abilityId == 'A2IZ' or abilityId == 'A2J0' or abilityId == 'A2J1' then
            call OnStoneFormCast()
        endif
        return false
    endfunction

    function FamiliarsOnHeroInit takes nothing returns nothing
        local trigger t = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(t, Condition(function FamiliarsStoneFormCondition))
        set t = null
    endfunction

endscope
