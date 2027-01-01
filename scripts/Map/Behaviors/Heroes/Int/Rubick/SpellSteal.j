scope SpellSteal

    //***************************************************************************
    //*
    //*  技能窃取
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_SPELL_STEAL = GetHeroSKillIndexBySlot(HERO_INDEX_RUBICK, 4)

        private integer array UnstealableAbilities
        private integer UnstealableAbilityCount = 0

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_WARNED_FLAG = 34
        private constant integer HY_KEY_LAST_CAST_TIME = 411
        private constant integer HY_KEY_STOLEN_ABILITY = 704
        private constant integer HY_KEY_LAST_SPELL_ID = 705
        private constant integer HY_KEY_SHADOW_DATA = 710
        private constant integer HY_KEY_LAST_SPELL_LEVEL = 712
        private constant integer HY_KEY_ELAPSED_SINCE_CAST = 713
    endglobals

    private function SpellStealCleanupOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer abilityId = LoadInteger(HY, h, HY_KEY_STOLEN_ABILITY)
        local integer elapsed = LoadInteger(HY, h, HY_KEY_ELAPSED_SINCE_CAST)

        if abilityId == LoadInteger(HY, GetHandleId(caster), HY_KEY_STOLEN_ABILITY) then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        elseif GetTriggerEvalCount(t) > (15 - elapsed) and UnitAlive(caster) then
            call UnitRemoveAbility(caster, abilityId)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set caster = null
        return false
    endfunction

    // 开计时器，多少秒后删除旧窃取技能
    private function ScheduleRemoveStolenAbility takes unit caster, integer abilityId, real lastCastTime returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)

        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerAddCondition(t, Condition(function SpellStealCleanupOnTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_STOLEN_ABILITY, abilityId)
        call SaveInteger(HY, GetHandleId(caster), HY_KEY_STOLEN_ABILITY, -1)
        call SaveInteger(HY, h, HY_KEY_ELAPSED_SINCE_CAST, R2I(GetGameTime() - lastCastTime))

        set t = null
    endfunction

    private function SpellStealDurationOnEvent takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer abilityId = LoadInteger(HY, h, HY_KEY_STOLEN_ABILITY)
        local integer warned = LoadInteger(HY, h, HY_KEY_WARNED_FLAG)
        local real lastCastTime = LoadReal(HY, h, HY_KEY_LAST_CAST_TIME)

        if GetTriggerEventId() != EVENT_UNIT_SPELL_EFFECT and GetTriggerEventId() != EVENT_WIDGET_DEATH then
            if warned == 0 then
                call SaveInteger(HY, h, HY_KEY_WARNED_FLAG, 1)
                call DisplayTimedTextToPlayer(GetOwningPlayer(caster), 0, 0, 10, "|c00ff0303" + GetObjectName('n0LW') + "|r")
            else
                call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), abilityId, false)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
                call ScheduleRemoveStolenAbility(caster, abilityId, lastCastTime)
            endif
        elseif GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT then
            if GetSpellAbilityId() == 'A27H' or GetSpellAbilityId() == 'A30J' then
                if LoadInteger(HY, GetHandleId(GetSpellTargetUnit()), HY_KEY_LAST_SPELL_ID) != abilityId then
                    call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), abilityId, false)
                    call ScheduleRemoveStolenAbility(caster, abilityId, lastCastTime)
                endif
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            elseif GetSpellAbilityId() == abilityId then
                call SaveReal(HY, h, HY_KEY_LAST_CAST_TIME, GetGameTime() * 1.)
            endif
        elseif GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), abilityId, false)
            call ScheduleRemoveStolenAbility(caster, abilityId, lastCastTime)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        set caster = null
        return false
    endfunction

    private function HandleSpecialStolenAbility takes unit caster, integer abilityId, integer level returns nothing
        if abilityId == 'A2O2' then
            set TempUnit = caster
            call ExecuteFunc("PrecisionAuraOnStealStart")
        endif
    endfunction

    function SpellStealMissileOnHit takes nothing returns nothing
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer stealId = LoadInteger(HY, h, HY_KEY_STOLEN_ABILITY)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local real duration = 60 * (2 + IMaxBJ(GetUnitAbilityLevel(caster, 'A27H'), GetUnitAbilityLevel(caster, 'A30J')))
        local integer pid = GetPlayerId(GetOwningPlayer(caster))
        local boolean success = GetUnitAbilityLevel(caster, stealId) == 0 or stealId == LoadInteger(HY, GetHandleId(caster), HY_KEY_STOLEN_ABILITY)
        local integer i = 1
        local integer subAbilityOwnerIndex = SubAbility(SubAbility.GetIndexById(stealId)).ownerIndex

        call PlaySoundAtPosition(snd_SpellStealTarget, GetUnitX(caster), GetUnitY(caster))

        // 如果自己已经有这个技能或其父技能，则偷窃失败
        loop
            exitwhen i > 4 + ExtraSkillsCount or not success
            if HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i]] == stealId then
                set success = false
            endif
            if HeroSkill_SpecialId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i]] == stealId then
                set success = false
            endif
            if subAbilityOwnerIndex == PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i] then
                set success = false
            endif
            set i = i + 1
        endloop

        if success and UnitAlive(caster) then
            if LoadInteger(HY, GetHandleId(target), HY_KEY_SHADOW_DATA) > 0 then
                call SaveInteger(HY, GetHandleId(caster), HY_KEY_SHADOW_DATA, LoadInteger(HY, GetHandleId(target), HY_KEY_SHADOW_DATA))
            endif

            call CommonTextTag(GetObjectName(stealId), 3.5, caster, 0.024, 170, 0, 255, 216)
            call SaveInteger(HY, GetHandleId(caster), HY_KEY_STOLEN_ABILITY, stealId)
            call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), stealId, true)
            call UnitAddPermanentAbility(caster, stealId)
            call SetUnitAbilityLevel(caster, stealId, level)
            call HandleSpecialStolenAbility(caster, stealId, level)

            set t = CreateTrigger()
            set h = GetHandleId(t)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveInteger(HY, h, HY_KEY_WARNED_FLAG, 0)
            call SaveInteger(HY, h, HY_KEY_STOLEN_ABILITY, stealId)
            call TriggerRegisterUnitEvent(t, caster, EVENT_UNIT_SPELL_EFFECT)
            call TriggerRegisterTimerEvent(t, duration, false)
            call TriggerRegisterDeathEvent(t, caster)
            call TriggerRegisterTimerEvent(t, duration - 20, false)
            call TriggerAddCondition(t, Condition(function SpellStealDurationOnEvent))
        else
            call CommonTextTag("窃取失败 ;(", 3.5, caster, 0.024, 170, 0, 255, 216)
        endif

        set t = null
        set caster = null
        set target = null
    endfunction

    private function LaunchSpellStealMissile takes unit caster, unit target, integer stealId, integer level returns nothing
        local trigger t = LaunchMissileDummyById(target, caster, 'h0DB', "SpellStealMissileOnHit", 900, false, true)
        local integer h = GetHandleId(t)

        call PlaySoundAtPosition(snd_SpellStealMissileLaunch, GetUnitX(target), GetUnitY(target))
        call CommonTextTag(GetObjectName(stealId), 3.75, target, 0.024, 170, 0, 255, 216)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_STOLEN_ABILITY, stealId)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)

        set t = null
    endfunction

    private function CastSpellSteal takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer stealId = LoadInteger(HY, GetHandleId(target), HY_KEY_LAST_SPELL_ID)
        local boolean hasScepter = GetSpellAbilityId() == 'A30J'
        local integer upgradeIndex

        if stealId != 0 then
            set upgradeIndex = GetSkillScepterUpgradeIndexById(stealId)
            if hasScepter then
                if upgradeIndex > 0 and ScepterUpgrade_UpgradedId[upgradeIndex] > 0 then
                    set stealId = ScepterUpgrade_UpgradedId[upgradeIndex]
                endif
            else
                if upgradeIndex > 0 and ScepterUpgrade_BaseId[upgradeIndex] > 0 then
                    set stealId = ScepterUpgrade_BaseId[upgradeIndex]
                endif
            endif
            call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\Nebula.mdx", target, "origin"))
            call LaunchSpellStealMissile(caster, target, stealId, LoadInteger(HY, GetHandleId(target), HY_KEY_LAST_SPELL_LEVEL))
        endif

        set caster = null
        set target = null
    endfunction

    function SpellStealOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call CastSpellSteal()
        endif
    endfunction

    private function AddUnstealableAbility takes integer abilityId returns nothing
        set UnstealableAbilities[UnstealableAbilityCount] = abilityId
        set UnstealableAbilityCount = UnstealableAbilityCount + 1
    endfunction

    private function IsUnstealableAbility takes integer abilityId returns boolean
        local integer i = 0
        if IsNotItemAbility(abilityId) == false then
            return true
        endif
        loop
            exitwhen i == UnstealableAbilityCount
            if abilityId == UnstealableAbilities[i] then
                return true
            endif
            set i = i + 1
        endloop
        return false
    endfunction

    // 不能窃取的技能黑名单
    private function InitUnstealableAbilityList takes nothing returns nothing
        call AddUnstealableAbility('QB0L')
        call AddUnstealableAbility('A0A5')
        call AddUnstealableAbility('A0AG')
        call AddUnstealableAbility('A0BG')
        call AddUnstealableAbility('A0DY')
        call AddUnstealableAbility('A0ES')
        call AddUnstealableAbility('A0FH')
        call AddUnstealableAbility('A0GC')
        call AddUnstealableAbility('A0NS')
        call AddUnstealableAbility('A0Q5')
        call AddUnstealableAbility('A0TE')
        call AddUnstealableAbility('A0TK')
        call AddUnstealableAbility('A0WP')
        call AddUnstealableAbility('A0WQ')
        call AddUnstealableAbility('A03G')
        call AddUnstealableAbility('A03J')
        call AddUnstealableAbility('A04J')
        call AddUnstealableAbility('A04M')
        call AddUnstealableAbility('A04N')
        call AddUnstealableAbility('A073')
        call AddUnstealableAbility('A1C0')
        call AddUnstealableAbility('A1DA')
        call AddUnstealableAbility('A1EA')
        call AddUnstealableAbility('A1FQ')
        call AddUnstealableAbility('A1MN')
        call AddUnstealableAbility('A1NA')
        call AddUnstealableAbility('A1NH')
        call AddUnstealableAbility('A1RI')
        call AddUnstealableAbility('A1S9')
        call AddUnstealableAbility('A1T8')
        call AddUnstealableAbility('A1TU')
        call AddUnstealableAbility('A1TX')
        call AddUnstealableAbility('A1VG')
        call AddUnstealableAbility('A1VU')
        call AddUnstealableAbility('A1WF')
        call AddUnstealableAbility('A1WO')
        call AddUnstealableAbility('A1Z2')
        call AddUnstealableAbility('A1Z3')
        call AddUnstealableAbility('A2FX')
        call AddUnstealableAbility('A2JL')
        call AddUnstealableAbility('A2JO')
        call AddUnstealableAbility('A2JP')
        call AddUnstealableAbility('A2JQ')
        call AddUnstealableAbility('A2JR')
        call AddUnstealableAbility('A2K9')
        call AddUnstealableAbility('A2KE')
        call AddUnstealableAbility('A2KH')
        call AddUnstealableAbility('A10R')
        call AddUnstealableAbility('A11T')
        call AddUnstealableAbility('A20N')
        call AddUnstealableAbility('A21H')
        call AddUnstealableAbility('A21J')
        call AddUnstealableAbility('A24A')
        call AddUnstealableAbility('A24B')
        call AddUnstealableAbility('A24E')
        call AddUnstealableAbility('A27F')
        call AddUnstealableAbility('A27G')
        call AddUnstealableAbility('A27H')
        call AddUnstealableAbility('A27X')
        call AddUnstealableAbility('A28F')
        call AddUnstealableAbility('A28Q')
        call AddUnstealableAbility('A30J')
        call AddUnstealableAbility('A32D')
        call AddUnstealableAbility('A43D')
        call AddUnstealableAbility('A43P')
        call AddUnstealableAbility('A121')
        call AddUnstealableAbility('A205')
        call AddUnstealableAbility('A229')
        call AddUnstealableAbility('A418')
        call AddUnstealableAbility('ANcr')
        call AddUnstealableAbility('QB0K')
        call AddUnstealableAbility('QB03')
        call AddUnstealableAbility('QM00')
        call AddUnstealableAbility('QM01')
        call AddUnstealableAbility('QM02')
        call AddUnstealableAbility('QM03')
        call AddUnstealableAbility('QM04')
        call AddUnstealableAbility('Z234')
    endfunction

    private function SpellStealRecordCastOnEvent takes nothing returns boolean
        local unit caster = GetTriggerUnit()
        local integer abilityId = GetSpellAbilityId()
        local integer h

        if IsUnitType(caster, UNIT_TYPE_HERO) and IsUnstealableAbility(abilityId) == false and not IsUnitWard(caster) then
            set h = GetHandleId(caster)
            call SaveInteger(HY, h, HY_KEY_LAST_SPELL_ID, abilityId)
            call SaveInteger(HY, h, HY_KEY_LAST_SPELL_LEVEL, GetUnitAbilityLevel(caster, abilityId))
        endif

        set caster = null
        return false
    endfunction

    function SpellStealOnHeroInit takes nothing returns nothing
        local trigger t = CreateTrigger()

        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(t, Condition(function SpellStealRecordCastOnEvent))
        call InitUnstealableAbilityList()

        set t = null
    endfunction

endscope
