scope FlakCannon

    globals
        constant integer SKILL_INDEX_FLAKCANNON = GetHeroSKillIndexBySlot(HERO_INDEX_GYROCOPTER, 3)
        constant integer FLAKCANNON_UPGRADE_ABILITY_ID = 'A3UR'

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_ATTACK_COUNT = 34
        private constant integer HY_KEY_PARENT_HANDLE = 375
    endglobals

    //***************************************************************************
    //*
    //*  高射火炮主动攻击计数
    //*
    //***************************************************************************
    private function OnAttackHit takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer parentH = LoadInteger(HY, h, HY_KEY_PARENT_HANDLE)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer count
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == caster and (GetEventDamage() > 20 or IsUnitType(GetTriggerUnit(), UNIT_TYPE_STRUCTURE)) and FK then
                set count = LoadInteger(HY, parentH, HY_KEY_ATTACK_COUNT)
                if count > 0 then
                    call SaveInteger(HY, parentH, HY_KEY_ATTACK_COUNT, count + 1)
                endif
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    private function OnWaitHexEnd takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        if IsUnitHexed(caster) == false then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call UnitRemoveAbility(caster, 'A237')
            call UnitAddAbility(caster, 'A22B')
            call UnitRemoveAbility(caster, 'A22B')
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    private function RestoreNormalAttack takes unit caster returns nothing
        local trigger trig
        local integer h
        if IsUnitHexed(caster) == false then
            call UnitRemoveAbility(caster, 'A237')
            call UnitAddAbility(caster, 'A22B')
            call UnitRemoveAbility(caster, 'A22B')
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call TriggerRegisterTimerEvent(trig, .1, true)
            call TriggerAddCondition(trig, Condition(function OnWaitHexEnd))
            set trig = null
        endif
    endfunction

    private function OnAttackOrExpire takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer count = LoadInteger(HY, h, HY_KEY_ATTACK_COUNT)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer parentH = h
        local trigger hitTrig
        local integer hitH
        if GetTriggerEventId() == EVENT_PLAYER_UNIT_ATTACKED then
            if IsUnitIllusion(GetAttacker()) and GetUnitAbilityLevel(GetAttacker(), 'A1TW') > 0 then
                call RestoreNormalAttack(GetAttacker())
                call UnitRemoveAbility(GetAttacker(), 'A1TW')
            endif
            if GetAttacker() == caster then
                set count = count + 1
                if count > 3 + level then
                    call UnitRemoveAbility(caster, 'A1TW')
                    call UnitRemoveAbility(caster, 'B0DJ')
                    call RestoreNormalAttack(caster)
                    call FlushChildHashtable(HY, h)
                    call DestroyTrigger(trig)
                else
                    set hitTrig = CreateTrigger()
                    set hitH = GetHandleId(hitTrig)
                    call TriggerRegisterUnitEvent(hitTrig, GetTriggerUnit(), EVENT_UNIT_DAMAGED)
                    call TriggerRegisterTimerEvent(hitTrig, 2, false)
                    call TriggerAddCondition(hitTrig, Condition(function OnAttackHit))
                    call SaveUnitHandle(HY, hitH, HY_KEY_CASTER, caster)
                    call SaveInteger(HY, hitH, HY_KEY_PARENT_HANDLE, parentH)
                    set hitTrig = null
                endif
            endif
        else
            call UnitRemoveAbility(caster, 'A1TW')
            call UnitRemoveAbility(caster, 'B0DJ')
            call RestoreNormalAttack(caster)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set trig = null
        set caster = null
        return false
    endfunction

    function FlakCannonOnSpellEffect takes nothing returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = GetTriggerUnit()
        call UnitAddAbility(caster, 'A1TW')
        call UnitMakeAbilityPermanent(caster, true, 'A1TW')
        call TriggerRegisterTimerEvent(trig, 15, false)
        call TriggerRegisterDeathEvent(trig, caster)
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_ATTACKED)
        call TriggerAddCondition(trig, Condition(function OnAttackOrExpire))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_ATTACK_COUNT, 1)
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))
        call UnitRemoveAbility(caster, 'A237')
        set trig = null
        set caster = null
    endfunction

    //***************************************************************************
    //*
    //*  神杖升级：侧面机枪
    //*
    //***************************************************************************
    private function OnScepterGunnerTick takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local unit owner = SimpleTickTable[tick].unit['u']
        local player ownerPlayer
        local real x
        local real y
        local group enumGroup
        local group candidates
        local unit first = null
        local real area = 700.

        // 自己非隐身非破坏非隐藏
        if UnitAlive(owner) and IsUnitScepterUpgraded(owner) and not IsUnitCloaked(owner) and not IsUnitHidden(owner) and not IsUnitBroken(owner) then
            set enumGroup = AllocationGroup(79912)
            set candidates = AllocationGroup(79913)

            set x = GetUnitX(owner)
            set y = GetUnitY(owner)
            set ownerPlayer = GetOwningPlayer(owner)

            call GroupEnumUnitsInRange(enumGroup, x, y, area + MAX_UNIT_COLLISION, null)
            loop
                set first = FirstOfGroup(enumGroup)
                exitwhen first == null
                call GroupRemoveUnit(enumGroup, first)

                // 敌对 存活 非守卫
                if UnitAlive(first) and IsUnitInRangeXY(first, x, y, area) and IsUnitEnemy(first, ownerPlayer) and not IsUnitWard(first) and not IsUnitCourier(first) then
                    call GroupAddUnit(candidates, first)
                endif
            endloop

            loop
                set first = GroupPickRandomUnit(candidates)
                exitwhen first == null
                call GroupRemoveUnit(candidates, first)

                // 可见，非虚无，非无敌
                if IsUnitVisibleToPlayer(first, ownerPlayer) and not IsUnitEthereal(first) and not IsUnitInvulnerable(first) then
                    call UnitLaunchAttack(owner, first)
                    call StartAbilityCooldownAbsoluteEx(GetUnitAbility(owner, FLAKCANNON_UPGRADE_ABILITY_ID), 1.5)
                    exitwhen true
                endif
            endloop

            call DeallocateGroup(enumGroup)
            call DeallocateGroup(candidates)
            set enumGroup = null
            set candidates = null
            set ownerPlayer = null
        endif

        set owner = null
    endfunction

    function FlakCannonUpgradeAbilityOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        local ability abil = Event.GetTriggerAbility()
        local SimpleTick tick = SimpleTick.CreateEx()

        call tick.Start(1.5, true, function OnScepterGunnerTick)
        set SimpleTickTable[tick].unit['u'] = owner
        set Table[GetHandleId(abil)].integer[GetHandleId(owner)] = tick

        set abil = null
        set owner = null
    endfunction

    function FlakCannonUpgradeAbilityOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        local ability abil = Event.GetTriggerAbility()
        local SimpleTick tick = Table[GetHandleId(abil)].integer[GetHandleId(owner)]

        call tick.Destroy()
        call Table[GetHandleId(abil)].integer.remove(GetHandleId(owner))

        set abil = null
        set owner = null
    endfunction

    function FlakCannonOnGetScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        if not UnitAddPermanentAbility(owner, FLAKCANNON_UPGRADE_ABILITY_ID) then
            call UnitEnableAbility(owner, FLAKCANNON_UPGRADE_ABILITY_ID, true)
        endif
        set owner = null
    endfunction

    function FlakCannonOnLostScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        call UnitDisableAbility(owner, FLAKCANNON_UPGRADE_ABILITY_ID, true)
        set owner = null
    endfunction

endscope
