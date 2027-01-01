scope GlobalSilence

    globals
        private constant integer GLOBAL_SILENCE_ABILITY_ID = 'A0L3'
        private constant integer GLOBAL_SILENCE_UPGRADED_ABILITY_ID = 'A2QC'
        private constant integer GLOBAL_SILENCE_DUMMY_ABILITY_ID = 'A0L2'
    endglobals

    private function OnRestoreVolume takes nothing returns boolean
        local player casterPlayer = LoadPlayerHandle(HY, GetHandleId(GetTriggeringTrigger()), 0)

        call RemoveSavedHandle(HY, GetHandleId(GetTriggeringTrigger()), 0)
        call DestroyTrigger(GetTriggeringTrigger())
        if IsPlayerEnemy(casterPlayer, LocalPlayer) then
            call VolumeGroupReset()
        endif

        set casterPlayer = null
        return false
    endfunction

    private function IsValidScepterCurseTarget takes nothing returns boolean
        return IsUnitMagicImmune(GetFilterUnit()) == false and IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) and IsUnitEnemy(GetTriggerUnit(), GetOwningPlayer(GetFilterUnit())) and IsAliveNotStrucNotWard(GetFilterUnit()) and IsNotAncientOrBear(GetFilterUnit())
    endfunction

    private function ApplyScepterCurse takes nothing returns nothing
        local group g = AllocationGroup(256)

        call GroupEnumUnitsInRange(g, 0, 0, 9999, Condition(function IsValidScepterCurseTarget))
        call CurseOfTheSilentApplyToGroup(g, 4)
        call DeallocateGroup(g)

        set g = null
    endfunction

    function GlobalSilenceOnSpellEffect takes nothing returns nothing
        local location loc = GetUnitLoc(GetTriggerUnit())
        local trigger t = CreateTrigger()
        local integer level = GetUnitAbilityLevel(GetTriggerUnit(), GLOBAL_SILENCE_ABILITY_ID)

        if level == 0 then
            set level = 1 + GetUnitAbilityLevel(GetTriggerUnit(), GLOBAL_SILENCE_UPGRADED_ABILITY_ID)
            call ApplyScepterCurse()
        endif
        call TriggerRegisterTimerEvent(t, level + 3, false)
        call SavePlayerHandle(HY, GetHandleId(t), 0, GetTriggerPlayer())
        call TriggerAddCondition(t, Condition(function OnRestoreVolume))

        set bj_lastCreatedUnit = CreateUnit(GetTriggerPlayer(), 'e00E', GetUnitX(GetTriggerUnit()), GetUnitY(GetTriggerUnit()), 0)
        call ShowUnit(bj_lastCreatedUnit, false)
        call UnitApplyTimedLife(bj_lastCreatedUnit, 'BTLF', 5)
        call UnitAddAbility(bj_lastCreatedUnit, GLOBAL_SILENCE_DUMMY_ABILITY_ID)
        call SetUnitAbilityLevel(bj_lastCreatedUnit, GLOBAL_SILENCE_DUMMY_ABILITY_ID, level)
        call IssuePointOrderByIdLoc(bj_lastCreatedUnit, 852592, loc)

        if IsPlayerEnemy(LocalPlayer, GetTriggerPlayer()) then
            call VolumeGroupSetVolume(SOUND_VOLUMEGROUP_UNITSOUNDS, .0)
            call VolumeGroupSetVolume(SOUND_VOLUMEGROUP_COMBAT, .0)
            call VolumeGroupSetVolume(SOUND_VOLUMEGROUP_SPELLS, .0)
            call VolumeGroupSetVolume(SOUND_VOLUMEGROUP_MUSIC, .0)
        endif
        call RemoveLocation(loc)

        set t = null
        set loc = null
    endfunction

endscope
