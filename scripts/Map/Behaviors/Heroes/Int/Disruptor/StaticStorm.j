scope StaticStorm

    globals
        private constant integer STATIC_STORM_ABILITY_ID = 'A1U6'
        private constant integer STATIC_STORM_UPGRADED_ABILITY_ID = 'A30N'
        private constant integer STATIC_STORM_BUFF_ID = 'B0DL'

        private constant integer HY_KEY_HAS_SCEPTER = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_SILENCE_DUMMY = 19
        private constant integer HY_KEY_STORM_DUMMY = 45

        private unit enumCaster = null
        private real enumDamage = 0.
        private boolean enumHasScepter = false
    endglobals

    private function MuteTargetItems takes unit target returns nothing
        call BWR(target, STATIC_STORM_BUFF_ID, 8)
    endfunction

    private function OnEnumStormTarget takes nothing returns nothing
        local unit target = GetEnumUnit()

        call UnitDamageTargetEx(enumCaster, target, 1, enumDamage)
        call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\Purge_NoBirth.mdx", target, "origin"))
        if enumHasScepter and GetUnitAbilityLevel(target, 'QINV') == 0 and GetUnitAbilityLevel(target, 'AInv') > 0 and IsUnitType(target, UNIT_TYPE_HERO) then
            call MuteTargetItems(target)
        endif

        set target = null
    endfunction

    private function OnStormTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit stormDummy = LoadUnitHandle(HY, h, HY_KEY_STORM_DUMMY)
        local unit silenceDummy = LoadUnitHandle(HY, h, HY_KEY_SILENCE_DUMMY)
        local group g
        local integer count = GetTriggerEvalCount(t)
        local boolean hasScepter = LoadBoolean(HY, h, HY_KEY_HAS_SCEPTER)
        local integer maxTicks = 20

        if hasScepter then
            set maxTicks = 28
        endif
        if count > maxTicks then
            call StopSound(snd_StaticStormLoop, false, true)
            call KillUnit(stormDummy)
            call ShowUnit(stormDummy, false)
            call KillUnit(silenceDummy)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set g = AllocationGroup(445)
            set TempUnit = caster
            set enumCaster = caster
            set enumDamage = .25 * (150 + 50 * level) * (count / 20.)
            set enumHasScepter = hasScepter
            call GroupEnumUnitsInArea(g, GetUnitX(stormDummy), GetUnitY(stormDummy), 450, Condition(function FilterLivingEnemyNonStructureNonWard))
            call ForGroup(g, function OnEnumStormTarget)
            call DeallocateGroup(g)
            set enumCaster = null
            set g = null
        endif

        set t = null
        set caster = null
        set stormDummy = null
        set silenceDummy = null
        return false
    endfunction

    function StaticStormOnSpellEffect takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit caster = GetTriggerUnit()
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()
        local unit stormDummy = CreateUnit(GetOwningPlayer(caster), 'h0CK', tx, ty, 0)
        local integer level = GetUnitAbilityLevel(caster, STATIC_STORM_ABILITY_ID) + GetUnitAbilityLevel(caster, STATIC_STORM_UPGRADED_ABILITY_ID)
        local unit silenceDummy = CreateUnit(GetOwningPlayer(caster), 'e00E', tx, ty, 0)

        call SetSoundVolume(snd_StaticStormLoop, 200)
        call StartSound(snd_StaticStormLoop)
        call SetSoundPosition(snd_StaticStormLoop, tx, ty, 100)
        if IsPlayerScourge(GetOwningPlayer(caster)) then
            call UnitAddPermanentAbility(silenceDummy, 'A1U5')
            if GetSpellAbilityId() == STATIC_STORM_UPGRADED_ABILITY_ID then
                call SetUnitAbilityLevel(silenceDummy, 'A1U5', 2)
            endif
        else
            call UnitAddPermanentAbility(silenceDummy, 'A1U4')
            if GetSpellAbilityId() == STATIC_STORM_UPGRADED_ABILITY_ID then
                call SetUnitAbilityLevel(silenceDummy, 'A1U4', 2)
            endif
        endif
        call IssuePointOrderById(silenceDummy, 852473, tx, ty)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_STORM_DUMMY, stormDummy)
        call SaveUnitHandle(HY, h, HY_KEY_SILENCE_DUMMY, silenceDummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveBoolean(HY, h, HY_KEY_HAS_SCEPTER, GetSpellAbilityId() == STATIC_STORM_UPGRADED_ABILITY_ID)
        call TriggerRegisterTimerEvent(t, .25, true)
        call TriggerAddCondition(t, Condition(function OnStormTick))

        set t = null
        set caster = null
        set silenceDummy = null
        set stormDummy = null
    endfunction

endscope
