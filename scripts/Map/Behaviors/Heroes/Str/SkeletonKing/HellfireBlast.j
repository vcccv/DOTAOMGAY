scope HellfireBlast

    //***************************************************************************
    //*
    //*  冥火暴击
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_HELLFIRE_BLAST = GetHeroSKillIndexBySlot(HERO_INDEX_SKELETON_KING, 1)

        private constant integer HY_KEY_DUMMY = 0
        private constant integer HY_KEY_CASTER = 1
        private constant integer HY_KEY_LEVEL_REAL = 0
        private constant integer HY_KEY_IS_REFLECTED = 0

        private constant integer HY_KEY_BURN_CASTER = 2
        private constant integer HY_KEY_BURN_LEVEL = 5
        private constant integer HY_KEY_BURN_TARGET = 17
        private constant integer HY_KEY_BURN_FX = 32
    endglobals

    private function OnBurnTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_BURN_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_BURN_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_BURN_LEVEL)
        local real damage

        if level == 1 then
            set damage = 15
        elseif level == 2 then
            set damage = 30
        elseif level == 3 then
            set damage = 40
        elseif level == 4 then
            set damage = 50
        endif

        if GetTriggerEvalCount(trig) == 3 or GetTriggerEvalCount(trig) == 4 then
            call UnitDamageTargetEx(caster, target, 1, damage)
        endif
        if GetTriggerEvalCount(trig) == 4 then
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_BURN_FX))
            call UnitRemoveAbility(target, 'A1VS')
            call UnitRemoveAbility(target, 'B0DN')
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        set caster = null
        set target = null
        return false
    endfunction

    private function ApplyBurn takes unit caster, unit target, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call TriggerRegisterTimerEvent(trig, 1, true)
        call TriggerAddCondition(trig, Condition(function OnBurnTick))
        call SaveUnitHandle(HY, h, HY_KEY_BURN_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_BURN_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_BURN_LEVEL, level)
        call SaveEffectHandle(HY, h, HY_KEY_BURN_FX, AddSpecialEffectTarget("Environment\\LargeBuildingFire\\LargeBuildingFire1.mdl", target, "chest"))
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(target), 'A1VS', false)
        call UnitAddPermanentAbility(target, 'A1VS')

        set trig = null
    endfunction

    private function OnMissileHit takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster
        local unit target
        local real levelReal

        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == LoadUnitHandle(HY, h, HY_KEY_DUMMY) then
                set caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
                set target = GetTriggerUnit()
                set levelReal = LoadReal(HY, h, HY_KEY_LEVEL_REAL)

                if GetUnitAbilityLevel(target, 'A3E9') == 1 and IsUnitMagicImmune(caster) == false and LoadBoolean(HY, h, HY_KEY_IS_REFLECTED) == false then
                    call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, target)
                    call SaveUnitHandle(OtherHashTable2, 'A3E9', 1, caster)
                    call SaveInteger(OtherHashTable2, 'A3E9', 0, R2I(levelReal))
                    call ExecuteFunc("HellfireBlastOnEchoShellReflect")
                endif

                call CommonUnitAddStun(target, 2., false)
                call UnitDamageTargetEx(caster, target, 1, 50 * levelReal)
                call ApplyBurn(caster, target, R2I(levelReal))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)

                set caster = null
                set target = null
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set trig = null
        return false
    endfunction

    private function Launch takes unit caster, unit target, integer level, boolean isReflected returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(caster), GetUnitY(caster), 0)

        call UnitAddAbility(dummy, 'A42G')
        call B0R(dummy, target, 852095)
        call TriggerRegisterTimerEvent(trig, 5, false)
        call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
        call TriggerAddCondition(trig, Condition(function OnMissileHit))
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_LEVEL_REAL, level)
        call SaveBoolean(HY, h, HY_KEY_IS_REFLECTED, isReflected)

        set trig = null
        set dummy = null
    endfunction

    function HellfireBlastOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()

        if not UnitHasSpellShield(target) then
            call Launch(caster, target, GetUnitAbilityLevel(caster, GetSpellAbilityId()), false)
        endif

        set caster = null
        set target = null
    endfunction

    function HellfireBlastOnEchoShellReflect takes nothing returns nothing
        local unit caster = LoadUnitHandle(OtherHashTable2, 'A3E9', 0)
        local unit target = LoadUnitHandle(OtherHashTable2, 'A3E9', 1)
        local integer level = LoadInteger(OtherHashTable2, 'A3E9', 0)

        call PlayLotusReflectEffect(caster)
        if UnitHasSpellShield(target) == false then
            call Launch(caster, target, level, true)
        endif
        call FlushChildHashtable(OtherHashTable2, 'A3E9')

        set caster = null
        set target = null
    endfunction

    function HellfireBlastOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()

        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Items\\AIfb\\AIfbSpecialArt.mdl", caster, GetHeroWeaponAttachPointName(caster)))
        set caster = null
    endfunction

endscope
