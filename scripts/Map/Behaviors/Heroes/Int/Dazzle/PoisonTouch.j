scope PoisonTouch

    globals
        private constant integer POISON_TOUCH_ABILITY_ID = 'A0NQ'
        private constant integer POISON_TOUCH_SLOW_ABILITY_ID = 'A0NJ'
        private constant integer POISON_TOUCH_DEBUFF_ABILITY_ID = 'A0OW'
        private constant integer LOTUS_ORB_ABILITY_ID = 'A3E9'

        private constant integer HY_KEY_IS_REFLECTED = 0
        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_MISSILE_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_DUMMY = 19
    endglobals

    private function ApplyPoisonSlow takes unit caster, unit target, integer slowLevel returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(target), 'e00E', GetUnitX(target), GetUnitY(target), 0)

        call UnitAddPermanentAbility(dummy, POISON_TOUCH_SLOW_ABILITY_ID)
        call SetUnitAbilityLevel(dummy, POISON_TOUCH_SLOW_ABILITY_ID, slowLevel)
        call IssueTargetOrderById(dummy, 852075, target)
        call UnitRemoveAbility(dummy, POISON_TOUCH_SLOW_ABILITY_ID)

        set dummy = null
    endfunction

    private function OnPoisonTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer count = GetTriggerEvalCount(t)
        local real damage = 8 + 6 * level
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)

        if GetUnitAbilityLevel(target, POISON_TOUCH_DEBUFF_ABILITY_ID) == 0 or count > 6 then
            call UnitRemoveAbility(target, POISON_TOUCH_DEBUFF_ABILITY_ID)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            call UnitDamageTargetEx(dummy, target, 2, damage)
            if level == 1 then
                if count <= 3 then
                    call ApplyPoisonSlow(caster, target, 1)
                endif
            elseif level == 2 then
                if count <= 2 then
                    call ApplyPoisonSlow(caster, target, 1)
                elseif count == 3 then
                    call ApplyPoisonSlow(caster, target, 2)
                endif
            elseif level == 3 then
                if count <= 3 then
                    call ApplyPoisonSlow(caster, target, count)
                endif
            else
                if count < 3 then
                    call ApplyPoisonSlow(caster, target, count)
                elseif count == 3 then
                    call CommonUnitAddStun(target, 1., false)
                endif
            endif
        endif

        set dummy = null
        set caster = null
        set target = null
        set t = null
        return false
    endfunction

    function PoisonTouchOnMissileHit takes nothing returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit dummy = CreateUnit(GetOwningPlayer(TempUnit), 'e00E', GetUnitX(MissileHitTargetUnit), GetUnitY(MissileHitTargetUnit), 0)

        call TriggerRegisterTimerEvent(t, 1, true)
        call TriggerAddCondition(t, Condition(function OnPoisonTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, TempUnit)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, MissileHitTargetUnit)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveInteger(HY, h, HY_KEY_LEVEL, LoadInteger(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_MISSILE_LEVEL))
        call UnitAddPermanentAbility(MissileHitTargetUnit, POISON_TOUCH_DEBUFF_ABILITY_ID)

        if GetUnitAbilityLevel(MissileHitTargetUnit, LOTUS_ORB_ABILITY_ID) == 1 and LoadBoolean(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_IS_REFLECTED) == false and IsUnitMagicImmune(MissileHitTargetUnit) == false then
            call SaveUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0, MissileHitTargetUnit)
            call SaveUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 1, TempUnit)
            call SaveInteger(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0, LoadInteger(HY, GetHandleId(GetTriggeringTrigger()), HY_KEY_MISSILE_LEVEL))
            call ExecuteFunc("PoisonTouchOnLotusReflect")
        endif
        call TriggerEvaluate(t)

        set dummy = null
        set t = null
    endfunction

    private function LaunchPoisonTouch takes unit caster, unit target, integer level, boolean isReflected returns nothing
        local trigger t = LaunchMissileDummyById(caster, target, 'e00E', "PoisonTouchOnMissileHit", 1300, true, true)
        call SaveInteger(HY, GetHandleId(t), HY_KEY_MISSILE_LEVEL, level)
        call SaveBoolean(HY, GetHandleId(t), HY_KEY_IS_REFLECTED, isReflected)
        set t = null
    endfunction

    function PoisonTouchOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, POISON_TOUCH_ABILITY_ID)

        if UnitHasSpellShield(target) == false then
            call LaunchPoisonTouch(caster, target, level, false)
        endif

        set caster = null
        set target = null
    endfunction

    function PoisonTouchOnLotusReflect takes nothing returns nothing
        local unit reflector = LoadUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0)
        local unit target = LoadUnitHandle(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 1)
        local integer level = LoadInteger(OtherHashTable2, LOTUS_ORB_ABILITY_ID, 0)

        call PlayLotusReflectEffect(reflector)
        if UnitHasSpellShield(target) == false then
            call LaunchPoisonTouch(reflector, target, level, true)
        endif

        set reflector = null
        set target = null
    endfunction

    function PoisonTouchOnHeroInit takes nothing returns nothing
        call AddAbilityIDToPreloadQueue(POISON_TOUCH_SLOW_ABILITY_ID)
    endfunction

endscope
