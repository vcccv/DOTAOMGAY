scope FatalBonds

    globals
        private constant integer FATAL_BONDS_ABILITY_ID = 'A0J5'
        private constant integer FATAL_BONDS_BUFF_ABILITY_ID = 'A0P2'

        private constant integer HY_KEY_CASTER = 14
        private constant integer HY_KEY_BOND_GROUP = 220
        private constant integer HY_KEY_BOND_COUNT = 245
        private constant integer HY_KEY_PRIMARY_TARGET = 246

        private unit enumFromUnit = null
        private unit enumBestTarget = null
        private real enumBestDist = 0.
    endglobals

    private function OnEnumAddBondBuff takes nothing returns nothing
        call UnitAddPermanentAbility(GetEnumUnit(), FATAL_BONDS_BUFF_ABILITY_ID)
    endfunction

    private function OnEnumRemoveBondBuff takes nothing returns nothing
        call UnitRemoveAbility(GetEnumUnit(), FATAL_BONDS_BUFF_ABILITY_ID)
    endfunction

    private function DrawBondLightning takes unit fromUnit, unit toUnit returns nothing
        if fromUnit != null and toUnit != null then
            call ALX("CLPB", GetUnitX(fromUnit), GetUnitY(fromUnit), GetUnitX(toUnit), GetUnitY(toUnit), .7, .1, .9, 1, .3)
        endif
    endfunction

    private function OnEnumShareDamage takes nothing returns nothing
        local unit caster = LoadUnitHandle(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_CASTER)
        local real sharedDamage = .2 * GetEventDamage()

        set sharedDamage = RMinBJ(sharedDamage, GetWidgetLife(GetTriggerUnit()))
        if GetWidgetLife(GetEnumUnit()) > 1 and GetEnumUnit() != GetTriggerUnit() then
            if GetWidgetLife(GetEnumUnit()) < sharedDamage then
                call UnitDamageTargetEx(caster, GetEnumUnit(), 3, sharedDamage)
            else
                call B5X(GetEnumUnit(), sharedDamage)
            endif
        endif

        set caster = null
    endfunction

    private function OnBondEvent takes nothing returns nothing
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local group bondGroup = LoadGroupHandle(HY, h, HY_KEY_BOND_GROUP)

        if GetTriggerEventId() != EVENT_UNIT_DAMAGED then
            call ForGroup(bondGroup, function OnEnumRemoveBondBuff)
            call FlushChildHashtable(HY, h)
            call DeallocateGroup(bondGroup)
            call DestroyTrigger(t)
        elseif GetEventDamage() > 10 and GetEventDamage() < 6000 and FK then
            call DisableTrigger(t)
            call ForGroup(bondGroup, function OnEnumShareDamage)
            call EnableTrigger(t)
        endif

        set t = null
        set bondGroup = null
    endfunction

    private function IsValidBondTarget takes nothing returns boolean
        return IsUnitEnemy(GetFilterUnit(), GetOwningPlayer(GetTriggerUnit())) and IsUnitVisibleToPlayer(GetFilterUnit(), GetOwningPlayer(GetTriggerUnit())) and IsUnitType(GetFilterUnit(), UNIT_TYPE_STRUCTURE) == false and not IsUnitWard(GetFilterUnit()) and IsUnitDeath(GetFilterUnit()) == false
    endfunction

    private function OnEnumPickNearest takes nothing returns nothing
        local real dist = GetUnitDistanceEx(GetEnumUnit(), enumFromUnit)
        if dist < enumBestDist then
            set enumBestDist = dist
            set enumBestTarget = GetEnumUnit()
        endif
    endfunction

    function FatalBondsOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local group searchGroup = AllocationGroup(411)
        local integer level = GetUnitAbilityLevel(caster, FATAL_BONDS_ABILITY_ID)
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer i = 2
        local group bondGroup = AllocationGroup(412)
        local unit array bondedUnits
        local string effectPath = "Abilities\\Spells\\Undead\\Curse\\CurseTarget.mdl"

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call DrawBondLightning(caster, target)
        call AttachEffectUntilDeathOrTimeout(effectPath, target, "overhead", 25)
        set bondedUnits[1] = target
        call SaveUnitHandle(HY, h, HY_KEY_PRIMARY_TARGET, bondedUnits[1])
        call TriggerRegisterUnitEvent(t, bondedUnits[1], EVENT_UNIT_DAMAGED)
        call GroupEnumUnitsInArea(searchGroup, GetUnitX(target), GetUnitY(target), 700, Condition(function IsValidBondTarget))
        call GroupRemoveUnit(searchGroup, target)
        call GroupAddUnit(bondGroup, target)
        call SaveGroupHandle(HY, h, HY_KEY_BOND_GROUP, bondGroup)

        loop
        exitwhen i > 1 + 2 * level or FirstOfGroup(searchGroup) == null
            set enumBestDist = 9999
            set enumFromUnit = bondedUnits[i - 1]
            set enumBestTarget = null
            call ForGroup(searchGroup, function OnEnumPickNearest)
            if enumBestTarget != null then
                set bondedUnits[i] = enumBestTarget
                call DrawBondLightning(bondedUnits[i - 1], bondedUnits[i])
                call TriggerRegisterUnitEvent(t, bondedUnits[i], EVENT_UNIT_DAMAGED)
                call GroupAddUnit(bondGroup, bondedUnits[i])
                call GroupRemoveUnit(searchGroup, bondedUnits[i])
                call AttachEffectUntilDeathOrTimeout(effectPath, bondedUnits[i], "overhead", 25)
                set i = i + 1
            else
            exitwhen true
            endif
        endloop

        set enumFromUnit = null
        set enumBestTarget = null
        call SaveInteger(HY, h, HY_KEY_BOND_COUNT, i - 1)
        call ForGroup(bondGroup, function OnEnumAddBondBuff)
        call TriggerRegisterTimerEvent(t, 25, false)
        call TriggerAddAction(t, function OnBondEvent)
        call DeallocateGroup(searchGroup)

        set searchGroup = null
        set t = null
        set caster = null
        set target = null
        set bondGroup = null
    endfunction

endscope
