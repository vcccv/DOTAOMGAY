scope SpikedCarapace

    globals
        private constant integer SPIKED_CARAPACE_ABILITY_ID = 'A2KO'

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_EXTEND_COUNT = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_FX_1 = 3
        private constant integer HY_KEY_FX_2 = 4
        private constant integer HY_KEY_FX_3 = 5
        private constant integer HY_KEY_FX_4 = 6
        private constant integer HY_KEY_REFLECTED_GROUP = 7
    endglobals

    private function CleanupSpikedCarapace takes trigger trig, unit caster, integer h returns nothing
        call RemoveSavedHandle(HY, GetHandleId(caster), SPIKED_CARAPACE_ABILITY_ID)
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_1))
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_2))
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_3))
        call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_4))
        call DeallocateGroup(LoadGroupHandle(HY, h, HY_KEY_REFLECTED_GROUP))
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
    endfunction

    private function OnCarapaceEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit attacker

        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamage() > 0 and IsPlayerEnemy(GetOwningPlayer(GetEventDamageSource()), GetOwningPlayer(caster)) and FK and IsUnitInGroup(PlayerHeroes[GetPlayerId(GetOwningPlayer(GetEventDamageSource()))], LoadGroupHandle(HY, h, HY_KEY_REFLECTED_GROUP)) == false then
                if IsPlayerValid(GetOwningPlayer(GetEventDamageSource())) and IsDamageValidForProcessing(GetEventDamage()) then
                    call SetUnitToReduceDamage(caster, GetEventDamage())
                    if IsUnitWard(GetEventDamageSource()) or IsUnitDummy(GetEventDamageSource()) then
                        set attacker = PlayerHeroes[GetPlayerId(GetOwningPlayer(GetEventDamageSource()))]
                    else
                        set attacker = GetEventDamageSource()
                    endif
                    call GroupAddUnit(LoadGroupHandle(HY, h, HY_KEY_REFLECTED_GROUP), attacker)
                    if UnitAlive(attacker) then
                        call CommonUnitAddStun(attacker, .6 * LoadInteger(HY, h, HY_KEY_LEVEL), false)
                        call UnitDamageTargetEx(caster, attacker, 3, GetEventDamage())
                    endif
                endif
            endif
        elseif LoadInteger(HY, h, HY_KEY_EXTEND_COUNT) == 0 then
            call CleanupSpikedCarapace(t, caster, h)
        else
            call SaveInteger(HY, h, HY_KEY_EXTEND_COUNT, LoadInteger(HY, h, HY_KEY_EXTEND_COUNT) - 1)
        endif

        set t = null
        set caster = null
        set attacker = null
        return false
    endfunction

    function SpikedCarapaceOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger t
        local integer h

        if HaveSavedHandle(HY, GetHandleId(caster), SPIKED_CARAPACE_ABILITY_ID) then
            set t = LoadTriggerHandle(HY, GetHandleId(caster), SPIKED_CARAPACE_ABILITY_ID)
            set h = GetHandleId(t)
            call GroupClear(LoadGroupHandle(HY, h, HY_KEY_REFLECTED_GROUP))
            call TriggerRegisterTimerEvent(t, 2.25, false)
            call SaveInteger(HY, h, HY_KEY_EXTEND_COUNT, LoadInteger(HY, h, HY_KEY_EXTEND_COUNT) + 1)
        else
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterTimerEvent(t, 2.25, false)
            call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_DAMAGED)
            call TriggerAddCondition(t, Condition(function OnCarapaceEvent))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
            call SaveGroupHandle(HY, h, HY_KEY_REFLECTED_GROUP, AllocationGroup(368))
            call SaveEffectHandle(HY, h, HY_KEY_FX_1, AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ThornyShield\\ThornyShieldTargetChestLeft.mdl", caster, "chest,left"))
            call SaveEffectHandle(HY, h, HY_KEY_FX_2, AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ThornyShield\\ThornyShieldTargetChestRight.mdl", caster, "chest,right"))
            call SaveEffectHandle(HY, h, HY_KEY_FX_3, AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ThornyShield\\ThornyShieldTargetChestMountLeft.mdl", caster, "mount,left"))
            call SaveEffectHandle(HY, h, HY_KEY_FX_4, AddSpecialEffectTarget("Abilities\\Spells\\Undead\\ThornyShield\\ThornyShieldTargetChestMountRight.mdl", caster, "mount,right"))
            call SaveTriggerHandle(HY, GetHandleId(caster), SPIKED_CARAPACE_ABILITY_ID, t)
        endif

        set caster = null
        set t = null
    endfunction

endscope
