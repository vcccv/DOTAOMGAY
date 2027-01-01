scope Multicast

    //***************************************************************************
    //*
    //*  多重施法（含神杖未精炼火焰爆轰）
    //*
    //***************************************************************************
    globals
        constant integer UNREFINED_FIREBLAST_ABILITY_ID = 'A2KQ'

        private unit IgniteMultiCastCaster

        private constant integer HY_KEY_DUMMY = 0
        private constant integer HY_KEY_OWNER = 1
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_ABILITY_ID = 299
        private constant integer HY_KEY_EXTRA_CASTS = 300
    endglobals

    //***************************************************************************
    //*  神杖升级与未精炼火焰爆轰 ('A2KQ')
    //***************************************************************************
    function MultiCastOnGetScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        if not UnitAddPermanentAbility(owner, UNREFINED_FIREBLAST_ABILITY_ID) then
            call UnitEnableAbility(owner, UNREFINED_FIREBLAST_ABILITY_ID, true)
        endif

        set owner = null
    endfunction

    function MultiCastOnLostScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        call UnitDisableAbility(owner, UNREFINED_FIREBLAST_ABILITY_ID, true)

        set owner = null
    endfunction

    function MultiCastOnGetScepterUpgradeLegacy takes nothing returns nothing
        local unit owner = TempUnit

        call UnitAddPermanentAbility(owner, UNREFINED_FIREBLAST_ABILITY_ID)
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(owner), UNREFINED_FIREBLAST_ABILITY_ID, true)

        set owner = null
    endfunction

    function MultiCastOnLostScepterUpgradeLegacy takes nothing returns nothing
        local unit owner = TempUnit

        call SetPlayerAbilityAvailableEx(GetOwningPlayer(owner), UNREFINED_FIREBLAST_ABILITY_ID, false)

        set owner = null
    endfunction

    function UnrefinedFireblastOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) * 0.4)
        set caster = null
    endfunction

    private function UnrefinedFireblastOnDamaged takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)

        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == LoadUnitHandle(HY, h, HY_KEY_OWNER) then
                call CommonUnitAddStun(GetTriggerUnit(), 1.5, false)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        endif

        set t = null
        return false
    endfunction

    private function CastUnrefinedFireblast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local unit dummy = CreateUnit(GetOwningPlayer(caster), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local trigger t = null
        local integer h

        call UnitAddPermanentAbility(dummy, 'A2KR')
        if IssueTargetOrderById(dummy, 852095, target) then
            set t = CreateTrigger()
            set h = GetHandleId(t)
            call TriggerRegisterTimerEvent(t, 3, false)
            call TriggerRegisterUnitEvent(t, target, EVENT_UNIT_DAMAGED)
            call SaveUnitHandle(HY, h, HY_KEY_OWNER, dummy)
            call TriggerAddCondition(t, Condition(function UnrefinedFireblastOnDamaged))
        endif

        set t = null
        set caster = null
        set target = null
        set dummy = null
    endfunction

    //***************************************************************************
    //*  多重施法核心概率与判定
    //***************************************************************************
    private function GetMultiCastPseudoRandom takes unit owner, integer keyId, integer balanceOffChance, integer normalChance returns boolean
        return (Mode__BalanceOff and GetUnitPseudoRandom(owner, keyId, balanceOffChance)) or (not Mode__BalanceOff and GetUnitPseudoRandom(owner, keyId, normalChance))
    endfunction

    function MultiCastCommandOnChat takes nothing returns nothing
        local player ownerPlayer = GetTriggerPlayer()
        local integer pid = GetPlayerId(ownerPlayer)
        local integer i = 1
        local integer abilityId

        loop
            set abilityId = HeroSkill_BaseId[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i]]
            if abilityId > 0 and not HeroSkill_IsPassive[PlayerSkillIndices[pid * MAX_SKILL_SLOTS + i]] then
                if X9R(pid, abilityId) and OXR(abilityId) then
                    call DisplayTimedTextToPlayer(ownerPlayer, 0, 0, 15, "	|c00ff0303" + GetObjectName(abilityId) + "|r " + UGV(abilityId) + " 能被多重施法")
                endif
            endif
            set i = i + 1
            exitwhen i > 4 + ExtraSkillsCount
        endloop

        set ownerPlayer = null
    endfunction

    private function GetUnitMultiCastCount takes unit owner, integer level returns integer
        local integer pid = GetPlayerId(GetOwningPlayer(owner))

        call SaveInteger(OtherHashTable, pid, 'MC_T', LoadInteger(OtherHashTable, pid, 'MC_T') + 1)
        if level == 1 then
            if GetMultiCastPseudoRandom(owner, 'A088', 25, 18) then
                call SaveInteger(OtherHashTable, pid, 'MC_2', LoadInteger(OtherHashTable, pid, 'MC_2') + 1)
                return 2
            endif
        elseif level == 2 then
            if GetMultiCastPseudoRandom(owner, 'A088' + 1, 20, 13) then
                call SaveInteger(OtherHashTable, pid, 'MC_3', LoadInteger(OtherHashTable, pid, 'MC_3') + 1)
                return 3
            elseif GetMultiCastPseudoRandom(owner, 'A088', 40, 30) then
                call SaveInteger(OtherHashTable, pid, 'MC_2', LoadInteger(OtherHashTable, pid, 'MC_2') + 1)
                return 2
            endif
        elseif level == 3 then
            if GetMultiCastPseudoRandom(owner, 'A088' + 2, 12, 5) then
                call SaveInteger(OtherHashTable, pid, 'MC_4', LoadInteger(OtherHashTable, pid, 'MC_4') + 1)
                return 4
            elseif GetMultiCastPseudoRandom(owner, 'A088' + 1, 25, 15) then
                call SaveInteger(OtherHashTable, pid, 'MC_3', LoadInteger(OtherHashTable, pid, 'MC_3') + 1)
                return 3
            elseif GetMultiCastPseudoRandom(owner, 'A088', 50, 40) then
                call SaveInteger(OtherHashTable, pid, 'MC_2', LoadInteger(OtherHashTable, pid, 'MC_2') + 1)
                return 2
            endif
        endif
        if TEST_MODE then
            return 4
        endif
        return 0
    endfunction

    private function RollMultiCastForSpell takes unit owner returns integer
        local integer pid = GetPlayerId(GetOwningPlayer(owner))
        if not X9R(pid, GetSpellAbilityId()) then
            return 0
        endif
        return GetUnitMultiCastCount(owner, GetUnitAbilityLevel(owner, 'A088'))
    endfunction

    //***************************************************************************
    //*  常规多重施法执行
    //***************************************************************************
    private function StopDummyChannelOnExpire takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)

        call IssueImmediateOrderById(dummy, 851972)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(t)

        set dummy = null
        set t = null
        return false
    endfunction

    private function IgniteExtraTargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitEnemy(IgniteMultiCastCaster, GetOwningPlayer(candidate)) and IsAliveNotStrucNotWard(candidate) and IsUnitMagicImmune(candidate) == false and GetUnitAbilityLevel(candidate, 'B03J') == 0 and IsUnitVisibleToPlayer(candidate, GetOwningPlayer(IgniteMultiCastCaster))
        set candidate = null
        return ok
    endfunction

    private function DevourExtraTargetFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local boolean ok = IsUnitEnemy(TempUnit, GetOwningPlayer(candidate)) and IsAliveNotStrucNotWard(candidate) and IsUnitMagicImmune(candidate) == false and IsUnitVisibleToPlayer(candidate, GetOwningPlayer(TempUnit)) and IsHeroUnitId(GetUnitTypeId(candidate)) == false
        set candidate = null
        return ok
    endfunction

    private function ChannelFollowDummyOnTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer h = GetHandleId(t)
        local unit dummy = LoadUnitHandle(HY, h, HY_KEY_DUMMY)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_OWNER)

        if S3V(caster) == false then
            call KillUnit(dummy)
            call PauseTimer(t)
            call FlushChildHashtable(HY, h)
            call DestroyTimer(t)
        endif

        set t = null
        set dummy = null
        set caster = null
    endfunction

    private function WatchChannelDummy takes unit dummy, unit caster returns nothing
        local timer t = CreateTimer()
        local integer h = GetHandleId(t)

        call TimerStart(t, 0.1, true, function ChannelFollowDummyOnTick)
        call SaveUnitHandle(HY, h, HY_KEY_DUMMY, dummy)
        call SaveUnitHandle(HY, h, HY_KEY_OWNER, caster)

        set t = null
    endfunction

    private function MultiCastNormalOnTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local player ownerPlayer = GetOwningPlayer(caster)
        local integer extraCasts = LoadInteger(HY, h, HY_KEY_EXTRA_CASTS)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer abilityId = LoadInteger(HY, h, HY_KEY_ABILITY_ID)
        local integer orderId = LoadInteger(HY, h, '0ORD')
        local integer orderType = LoadInteger(HY, h, 'ORDT')
        local unit dummy = null
        local unit target = null
        local real tx
        local real ty
        local real cx
        local real cy
        local real dist
        local real angle
        local boolean issued
        local boolean wasUnavailable
        local trigger stopTrig = null
        local real timeout
        local group g = null

        if GetTriggerEvalCount(t) > extraCasts then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
        else
            set dummy = CreateUnit(ownerPlayer, 'e00E', GetWidgetX(caster), GetWidgetY(caster), 0)
            // 共享 HY 键 'REFL'（马甲施法归属）
            call SaveBoolean(HY, GetHandleId(dummy), 'REFL', true)
            call SaveUnitHandle(HY, GetHandleId(dummy), 'REFL', caster)
            call SetUnitX(dummy, GetWidgetX(caster))
            call SetUnitY(dummy, GetWidgetY(caster))
            call SaveUnitHandle(ObjectHashTable, GetHandleId(dummy), 0, caster)
            call TriggerRegisterUnitEvent(UnitEventMainTrig, dummy, EVENT_UNIT_SPELL_EFFECT)
            if HaveSavedInteger(ObjectHashTable, abilityId, 0) then
                set abilityId = LoadInteger(ObjectHashTable, abilityId, 0)
            endif
            call UnitAddPermanentAbility(dummy, abilityId)
            call SetUnitAbilityLevel(dummy, abilityId, level)
            set wasUnavailable = LoadBoolean(ObjectHashTable, GetHandleId(ownerPlayer), abilityId)
            if wasUnavailable then
                call SetPlayerAbilityAvailable(ownerPlayer, abilityId, true)
            endif

            if orderType == 1 then
                set target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
                if abilityId != 'A011' and abilityId != 'A180' then
                    set tx = GetUnitX(target)
                    set ty = GetUnitY(target)
                    set cx = GetUnitX(caster)
                    set cy = GetUnitY(caster)
                    set dist = LoadReal(HY, h, '000D')
                    set angle = Atan2(cy - ty, cx - tx)
                    call UnitShareVision(target, ownerPlayer, true)
                    loop
                        exitwhen IssueTargetOrderById(dummy, orderId, target) or dist < 0
                        call SetUnitX(dummy, tx + (dist * Cos(angle)))
                        call SetUnitY(dummy, ty + (dist * Sin(angle)))
                        set dist = dist - 10
                    endloop
                    if abilityId == 'A2QT' then
                        set timeout = RMinBJ(GetGameTime() - LoadReal(HY, GetHandleId(caster), 358) - (0.3 * GetTriggerEvalCount(t)), 3)
                        set stopTrig = CreateTrigger()
                        call TriggerRegisterTimerEvent(stopTrig, timeout, false)
                        call TriggerAddCondition(stopTrig, Condition(function StopDummyChannelOnExpire))
                        call SaveUnitHandle(HY, GetHandleId(stopTrig), HY_KEY_DUMMY, dummy)
                        set stopTrig = null
                    endif
                    call UnitShareVision(target, ownerPlayer, false)
                elseif abilityId == 'A011' then
                    set g = AllocationGroup(237)
                    set IgniteMultiCastCaster = caster
                    call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 1400, Condition(function IgniteExtraTargetFilter))
                    call GroupRemoveUnit(g, target)
                    if FirstOfGroup(g) != null then
                        set target = GroupPickRandomUnit(g)
                    endif
                    call IssueTargetOrderById(dummy, orderId, target)
                    call DeallocateGroup(g)
                    set g = null
                elseif abilityId == 'A180' then
                    set g = AllocationGroup(238)
                    set TempUnit = caster
                    call GroupEnumUnitsInArea(g, GetUnitX(caster), GetUnitY(caster), 900, Condition(function DevourExtraTargetFilter))
                    call GroupRemoveUnit(g, target)
                    loop
                        set target = FirstOfGroup(g)
                        if target != null then
                            call SetUnitX(dummy, GetUnitX(target))
                            call SetUnitY(dummy, GetUnitY(target))
                        endif
                        exitwhen target == null or (LoadInteger(SightDataHashTable, GetUnitTypeId(target), ExperienceHash) <= 88 and IssueTargetOrderById(dummy, orderId, target))
                        call GroupRemoveUnit(g, target)
                    endloop
                    call DeallocateGroup(g)
                    set g = null
                endif
            elseif orderType == 2 then
                set target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
                set tx = LoadReal(HY, h, '0LOX')
                set ty = LoadReal(HY, h, '0LOY')
                set cx = GetUnitX(caster)
                set cy = GetUnitY(caster)
                set dist = LoadReal(HY, h, '000D')
                set angle = Atan2(cy - ty, cx - tx)
                if abilityId == 'A0JC' then
                    call SaveUnitHandle(OtherHashTable2, 'A3E9', 0, dummy)
                    call SaveInteger(OtherHashTable2, 'A3E9', 0, level)
                    call SaveReal(OtherHashTable2, 'A3E9', 0, tx)
                    call SaveReal(OtherHashTable2, 'A3E9', 1, ty)
                    call ExecuteFunc("LightningBoltOnMultiCastGround")
                else
                    loop
                        set issued = IssuePointOrderById(dummy, orderId, tx, ty)
                        exitwhen issued or dist < 0
                        call SetUnitX(dummy, tx + (dist * Cos(angle)))
                        call SetUnitY(dummy, ty + (dist * Sin(angle)))
                        set dist = dist - 10
                    endloop
                endif
                if abilityId == 'A12K' then
                    set timeout = RMinBJ(GetGameTime() - LoadReal(HY, GetHandleId(caster), 358) - (0.3 * GetTriggerEvalCount(t)), 1.05)
                    set stopTrig = CreateTrigger()
                    call TriggerRegisterTimerEvent(stopTrig, timeout, false)
                    call TriggerAddCondition(stopTrig, Condition(function StopDummyChannelOnExpire))
                    call SaveUnitHandle(HY, GetHandleId(stopTrig), HY_KEY_DUMMY, dummy)
                    set stopTrig = null
                endif
            elseif orderType == 3 then
                call TriggerRegisterUnitEvent(UnitEventMainTrig, dummy, EVENT_UNIT_SPELL_FINISH)
                call IssueImmediateOrderById(dummy, orderId)
                if abilityId == 'A03R' or abilityId == 'A0AV' then
                    call WatchChannelDummy(dummy, caster)
                endif
            endif

            if wasUnavailable then
                call SetPlayerAbilityAvailable(ownerPlayer, abilityId, false)
            endif
        endif

        set t = null
        set caster = null
        set dummy = null
        set target = null
        set ownerPlayer = null
        return false
    endfunction

    // 按实际重数显示和扣蓝；首次施法的魔法已由原技能消耗。
    private function FinishMultiCast takes unit caster, integer abilityId, integer level, integer casts returns nothing
        local real extraManaCost
        if casts < 2 then
            return
        endif
        if casts == 2 then
            call CommonTextTag(GetObjectName('n0K7'), 5, caster, 0.03, 255, 0, 0, 255)
        elseif casts == 3 then
            call CommonTextTag(GetObjectName('n0JT'), 5, caster, 0.03, 255, 0, 0, 255)
        elseif casts == 4 then
            call CommonTextTag(GetObjectName('n0K8'), 5, caster, 0.03, 255, 0, 0, 255)
        elseif casts == 5 then
            call CommonTextTag(GetObjectName('n0JO'), 5, caster, 0.03, 255, 0, 0, 255)
        endif

        if not Mode__BalanceOff then
            set extraManaCost = MHAbility_GetLevelDefDataInt(abilityId, level, ABILITY_LEVEL_DEF_DATA_MANA_COST) * (casts - 1) * 0.35
            call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) - extraManaCost)
        endif
    endfunction

    // 正常多重释放逻辑
    private function StartNormalMultiCast takes integer casts returns nothing
        local unit caster = GetTriggerUnit()
        local integer abilityId = GetSpellAbilityId()
        local integer level = GetUnitAbilityLevel(caster, abilityId)
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer casterHandle = GetHandleId(caster)
        local integer orderType = LoadInteger(HY, casterHandle, 'ORDT')

        call FinishMultiCast(caster, abilityId, level, casts)
        set casts = casts - 1
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveInteger(HY, h, HY_KEY_EXTRA_CASTS, casts)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveInteger(HY, h, HY_KEY_ABILITY_ID, abilityId)
        if orderType == 1 then
            call SaveInteger(HY, h, '0ORD', LoadInteger(HY, casterHandle, '0ORD'))
            call SaveReal(HY, h, '000D', LoadReal(HY, casterHandle, '000D'))
            call SaveUnitHandle(HY, h, HY_KEY_TARGET, GetSpellTargetUnit())
        elseif orderType == 2 then
            call SaveInteger(HY, h, '0ORD', LoadInteger(HY, casterHandle, '0ORD'))
            call SaveReal(HY, h, '000D', LoadReal(HY, casterHandle, '000D'))
            call SaveReal(HY, h, '0LOX', GetSpellTargetX())
            call SaveReal(HY, h, '0LOY', GetSpellTargetY())
        elseif orderType == 3 then
            call SaveInteger(HY, h, '0ORD', LoadInteger(HY, casterHandle, '0ORD'))
        endif
        call SaveInteger(HY, h, 'ORDT', orderType)
        call TriggerRegisterTimerEvent(t, 0.3, true)
        call TriggerAddCondition(t, Condition(function MultiCastNormalOnTick))

        set t = null
        set caster = null
    endfunction

    private function MultiCastOnEvent takes nothing returns boolean
        local integer casts
        local unit caster = null
        local real cx
        local real cy
        local real tx
        local real ty

        if GetUnitAbilityLevel(GetTriggerUnit(), 'A088') > 0 then
            set caster = GetTriggerUnit()
            if GetTriggerEventId() == EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER then
                call SaveInteger(HY, GetHandleId(caster), '0ORD', GetIssuedOrderId())
                call SaveInteger(HY, GetHandleId(caster), 'ORDT', 1)
                set caster = null
                return false
            elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER then
                call SaveInteger(HY, GetHandleId(caster), '0ORD', GetIssuedOrderId())
                call SaveInteger(HY, GetHandleId(caster), 'ORDT', 2)
                set caster = null
                return false
            elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_ISSUED_ORDER then
                call SaveInteger(HY, GetHandleId(caster), '0ORD', GetIssuedOrderId())
                call SaveInteger(HY, GetHandleId(caster), 'ORDT', 3)
                set caster = null
                return false
            endif

            if OXR(GetSpellAbilityId()) and not IsUnitWard(caster) then
                if GetSpellTargetUnit() != null and LoadInteger(HY, GetHandleId(caster), 'ORDT') == 1 then
                    if not UnitHasSpellShield(GetSpellTargetUnit()) and IsPlayerEnemy(GetOwningPlayer(GetSpellTargetUnit()), GetOwningPlayer(caster)) then
                        set casts = RollMultiCastForSpell(caster)
                        if casts > 1 then
                            set cx = GetUnitX(caster)
                            set cy = GetUnitY(caster)
                            set tx = GetUnitX(GetSpellTargetUnit())
                            set ty = GetUnitY(GetSpellTargetUnit())
                            call SaveReal(HY, GetHandleId(caster), '000D', SquareRoot((tx - cx) * (tx - cx) + (ty - cy) * (ty - cy)))
                            call StartNormalMultiCast(casts)
                        endif
                    endif
                elseif GetSpellTargetLoc() != null and LoadInteger(HY, GetHandleId(caster), 'ORDT') == 2 then
                    set casts = RollMultiCastForSpell(caster)
                    if casts > 1 then
                        set cx = GetUnitX(caster)
                        set cy = GetUnitY(caster)
                        set tx = GetSpellTargetX()
                        set ty = GetSpellTargetY()
                        call SaveReal(HY, GetHandleId(caster), '000D', SquareRoot((tx - cx) * (tx - cx) + (ty - cy) * (ty - cy)))
                        call StartNormalMultiCast(casts)
                    endif
                elseif LoadInteger(HY, GetHandleId(caster), 'ORDT') == 3 then
                    set casts = RollMultiCastForSpell(caster)
                    if casts > 1 then
                        call StartNormalMultiCast(casts)
                    endif
                endif
            endif
        endif

        if GetSpellAbilityId() == UNREFINED_FIREBLAST_ABILITY_ID and not UnitHasSpellShield(GetSpellTargetUnit()) then
            call CastUnrefinedFireblast()
        endif

        set caster = null
        return false
    endfunction

    function MultiCastOnHeroInit takes nothing returns nothing
        local trigger t = CreateTrigger()

        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_ORDER)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(t, Condition(function MultiCastOnEvent))

        set t = null
    endfunction

    private function SetAbilityCanNotMultiCast takes integer abilityId returns nothing
        call SaveBoolean(AbilityDataHashTable, 'MCRS', abilityId, true)
    endfunction

    // 设置不能被多重施法的技能黑名单
    function InitMultiCast takes nothing returns nothing
        call SetAbilityCanNotMultiCast('A1TU')
        call SetAbilityCanNotMultiCast('A33U')
        call SetAbilityCanNotMultiCast('A456')
        call SetAbilityCanNotMultiCast('A44X')
        call SetAbilityCanNotMultiCast('A1MG')
        call SetAbilityCanNotMultiCast('A19O')
        call SetAbilityCanNotMultiCast('A1MV')
        call SetAbilityCanNotMultiCast('A0DL')
        call SetAbilityCanNotMultiCast('A0WP')
        call SetAbilityCanNotMultiCast('A43D')
        call SetAbilityCanNotMultiCast('A0MQ')
        call SetAbilityCanNotMultiCast('A1B6')
        call SetAbilityCanNotMultiCast('A1TA')
        call SetAbilityCanNotMultiCast('A1T8')
        call SetAbilityCanNotMultiCast('A28Q')
        call SetAbilityCanNotMultiCast('A1TB')
        call SetAbilityCanNotMultiCast('A3FQ')
        call SetAbilityCanNotMultiCast('QB0K')
        call SetAbilityCanNotMultiCast('ANcr')
        call SetAbilityCanNotMultiCast('A0Z4')
        call SetAbilityCanNotMultiCast('A0Z5')
        call SetAbilityCanNotMultiCast('A1NI')
        call SetAbilityCanNotMultiCast('QM00')
        call SetAbilityCanNotMultiCast('A1YY')
        call SetAbilityCanNotMultiCast('A1RK')
        call SetAbilityCanNotMultiCast('A43H')
        call SetAbilityCanNotMultiCast('A1S7')
        call SetAbilityCanNotMultiCast('A1YQ')
        call SetAbilityCanNotMultiCast('A3DE')
        call SetAbilityCanNotMultiCast('A2JR')
        call SetAbilityCanNotMultiCast('A2JL')
        call SetAbilityCanNotMultiCast('A2JO')
        call SetAbilityCanNotMultiCast('A2JQ')
        call SetAbilityCanNotMultiCast('A2JP')
        call SetAbilityCanNotMultiCast('A2E5')
        call SetAbilityCanNotMultiCast('A43S')
        call SetAbilityCanNotMultiCast('A43Q')
        call SetAbilityCanNotMultiCast('A43S')
        call SetAbilityCanNotMultiCast('A43Q')
        call SetAbilityCanNotMultiCast('QB08')
        call SetAbilityCanNotMultiCast('AEbl')

        call SetAbilityCanNotMultiCast('Z607')
        call SetAbilityCanNotMultiCast('A01Z')
        call SetAbilityCanNotMultiCast('A01V') // 森林之眼
        call SetAbilityCanNotMultiCast('A05G') // 剑刃风暴
        call SetAbilityCanNotMultiCast('A0T2') // 狂暴
        call SetAbilityCanNotMultiCast('A0BG') // 蜘蛛网

        call SetAbilityCanNotMultiCast('A05G')
        call SetAbilityCanNotMultiCast('A0M1')
        call SetAbilityCanNotMultiCast('A1AX')
        call SetAbilityCanNotMultiCast('A0A5')
        call SetAbilityCanNotMultiCast('A1EG')
        call SetAbilityCanNotMultiCast('A0AG')
        call SetAbilityCanNotMultiCast(ATTRIBUTESHIFT_AGILITY_GAIN_ABILITY_ID)
        call SetAbilityCanNotMultiCast('A0G8')
        call SetAbilityCanNotMultiCast(ATTRIBUTESHIFT_STRENGTH_GAIN_ABILITY_ID)
        call SetAbilityCanNotMultiCast('A063')
        call SetAbilityCanNotMultiCast('A07U')
        call SetAbilityCanNotMultiCast('A38E')
        call SetAbilityCanNotMultiCast('QB0B')
        call SetAbilityCanNotMultiCast('A0D7')
        call SetAbilityCanNotMultiCast('A0LN')
        call SetAbilityCanNotMultiCast('A0KU')
        call SetAbilityCanNotMultiCast('A0BE')
        call SetAbilityCanNotMultiCast('A1EJ')
        call SetAbilityCanNotMultiCast('A229')
        call SetAbilityCanNotMultiCast('QB03')
        call SetAbilityCanNotMultiCast('A1EA')
        call SetAbilityCanNotMultiCast('A0RV')
        call SetAbilityCanNotMultiCast('QB0P')
        call SetAbilityCanNotMultiCast('A1N4')
        call SetAbilityCanNotMultiCast('A0LC')
        call SetAbilityCanNotMultiCast('A443')
        call SetAbilityCanNotMultiCast('A0IN')
        call SetAbilityCanNotMultiCast('A1AW')
        call SetAbilityCanNotMultiCast('QB09')
        call SetAbilityCanNotMultiCast('A07A')
        call SetAbilityCanNotMultiCast('QB0L')
        call SetAbilityCanNotMultiCast('A2H0')
        call SetAbilityCanNotMultiCast('A2HS')
        call SetAbilityCanNotMultiCast('A01B')
        call SetAbilityCanNotMultiCast('QM01')
        call SetAbilityCanNotMultiCast('A01O')
        call SetAbilityCanNotMultiCast('A0SB')
        call SetAbilityCanNotMultiCast('A28T')
        call SetAbilityCanNotMultiCast('A361')
        call SetAbilityCanNotMultiCast('A14O')
        call SetAbilityCanNotMultiCast('A3FJ')
        call SetAbilityCanNotMultiCast('A085')
        call SetAbilityCanNotMultiCast('A14I')
        call SetAbilityCanNotMultiCast('A12P')
        call SetAbilityCanNotMultiCast('A1D6')
        call SetAbilityCanNotMultiCast('A1SW')
        call SetAbilityCanNotMultiCast('A06B')
        call SetAbilityCanNotMultiCast('A471')
        call SetAbilityCanNotMultiCast('A065')
        call SetAbilityCanNotMultiCast('A00P')
        call SetAbilityCanNotMultiCast('A27F')
        call SetAbilityCanNotMultiCast('A27H')
        call SetAbilityCanNotMultiCast('A30J')
        call SetAbilityCanNotMultiCast('A0I6')
        call SetAbilityCanNotMultiCast('A0RW')
        call SetAbilityCanNotMultiCast('A03O')
        call SetAbilityCanNotMultiCast('A10R')
        call SetAbilityCanNotMultiCast('A1OP')
        call SetAbilityCanNotMultiCast('QP1W')
        call SetAbilityCanNotMultiCast('A194')
        call SetAbilityCanNotMultiCast('A0SW')
        call SetAbilityCanNotMultiCast('A0NS')
        call SetAbilityCanNotMultiCast('A1DA')
        call SetAbilityCanNotMultiCast('QM02')
        call SetAbilityCanNotMultiCast('A0R0')
        call SetAbilityCanNotMultiCast('A06K')
        call SetAbilityCanNotMultiCast('A0FL')
        call SetAbilityCanNotMultiCast('A1CX')
        call SetAbilityCanNotMultiCast('DRKN')
        call SetAbilityCanNotMultiCast('DRKU')
        call SetAbilityCanNotMultiCast('A05C')
        call SetAbilityCanNotMultiCast('QM03')
        call SetAbilityCanNotMultiCast('A1RD')
        call SetAbilityCanNotMultiCast('A1P8')
        call SetAbilityCanNotMultiCast('A0H0')
        call SetAbilityCanNotMultiCast('A030')
        call SetAbilityCanNotMultiCast('QB0A')
        call SetAbilityCanNotMultiCast('A025')
        call SetAbilityCanNotMultiCast('A04Q')
        call SetAbilityCanNotMultiCast('Z234')
        call SetAbilityCanNotMultiCast('A0WQ')
        call SetAbilityCanNotMultiCast('A0PL')
        call SetAbilityCanNotMultiCast('A09U')
        call SetAbilityCanNotMultiCast('A2KO')
        call SetAbilityCanNotMultiCast('QB01')
        call SetAbilityCanNotMultiCast('A0CA')
        call SetAbilityCanNotMultiCast('A0CT')
        call SetAbilityCanNotMultiCast('A3DM')
        call SetAbilityCanNotMultiCast('A1RI')
        call SetAbilityCanNotMultiCast('A07Q')
        call SetAbilityCanNotMultiCast('A0H9')
        call SetAbilityCanNotMultiCast('A1IN')
        call SetAbilityCanNotMultiCast('A0LK')
        call SetAbilityCanNotMultiCast('A1C0')
        call SetAbilityCanNotMultiCast('A418')
        call SetAbilityCanNotMultiCast('A0MP')
        call SetAbilityCanNotMultiCast('A04Y')
        call SetAbilityCanNotMultiCast('A04N')
        call SetAbilityCanNotMultiCast('A02N')
        call SetAbilityCanNotMultiCast('A0CC')
        call SetAbilityCanNotMultiCast('A02Z')
        call SetAbilityCanNotMultiCast('A0OJ')
        call SetAbilityCanNotMultiCast('A0ME')
        call SetAbilityCanNotMultiCast('A1S8')
        call SetAbilityCanNotMultiCast('Z605')
        call SetAbilityCanNotMultiCast('A1HS')
    endfunction

    //***************************************************************************
    //*  友方目标技能多重施法
    //***************************************************************************
    private function MultiCastAllyFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local unit caster = GetTriggerUnit()
        local boolean ok = false

        if IsUnitAlly(candidate, GetOwningPlayer(caster)) and IsUnitDeath(candidate) == false and (IsUnitType(candidate, UNIT_TYPE_HERO) or GetOwningPlayer(candidate) == SentinelPlayers[0] or GetOwningPlayer(candidate) == ScourgePlayers[0] or (GetOwningPlayer(candidate) == GetOwningPlayer(caster) and R_X(candidate) == false)) then
            set ok = true
        endif

        set candidate = null
        set caster = null
        return ok
    endfunction

    private function PickRandomAllyPreferHero takes group sourceGroup returns unit
        local unit first
        local unit heroTarget = null
        local unit otherTarget = null
        local group copyGroup = AllocationGroup(239)

        call GroupAddGroup(sourceGroup, copyGroup)
        loop
            set first = FirstOfGroup(copyGroup)
            exitwhen first == null
            if IsUnitType(first, UNIT_TYPE_HERO) then
                if heroTarget == null or GetRandomInt(0, 1) == 1 then
                    set heroTarget = first
                endif
            elseif otherTarget == null or GetRandomInt(0, 1) == 1 then
                set otherTarget = first
            endif
            call GroupRemoveUnit(copyGroup, first)
        endloop
        call DeallocateGroup(copyGroup)
        set copyGroup = null

        set TempUnit = heroTarget
        if TempUnit == null then
            set TempUnit = otherTarget
        endif
        set heroTarget = null
        set otherTarget = null
        return TempUnit
    endfunction

    private function ExecuteAllyMultiCast takes integer casts returns nothing
        local unit caster = GetTriggerUnit()
        local unit primary = GetSpellTargetUnit()
        local group poolGroup = AllocationGroup(241)
        local unit dummy = null
        local unit target = null
        local integer spellId = GetSpellAbilityId()
        local integer abilityId = spellId
        local integer level = GetUnitAbilityLevel(caster, spellId)
        local integer orderId = LoadInteger(HY, GetHandleId(caster), '0ORD' + 1)
        local integer completed = 1
        local boolean fixedTarget
        local boolean issued

        if HaveSavedInteger(ObjectHashTable, spellId, 0) then
            set abilityId = LoadInteger(ObjectHashTable, spellId, 0)
        endif
        if abilityId == 'AEfn' then
            set abilityId = 'A333'
        endif
        // 洗礼和巨石猛击沿用原目标，其余每名友军最多获得一次。
        set fixedTarget = abilityId == 'A08N' or abilityId == 'A2QM'
        if not fixedTarget then
            call GroupEnumUnitsInArea(poolGroup, GetUnitX(caster), GetUnitY(caster), 600, Condition(function MultiCastAllyFilter))
            call GroupAddUnit(poolGroup, caster)
            call GroupRemoveUnit(poolGroup, primary)
        endif
        loop
            exitwhen completed >= casts
            if fixedTarget then
                set target = primary
            else
                set target = PickRandomAllyPreferHero(poolGroup)
                exitwhen target == null
                call GroupRemoveUnit(poolGroup, target)
            endif
            set dummy = CreateUnit(GetOwningPlayer(caster), 'e00C', GetUnitX(caster), GetUnitY(caster), 270)
            call SaveUnitHandle(HY, GetHandleId(dummy), 0, caster)
            call TriggerRegisterUnitEvent(UnitEventMainTrig, dummy, EVENT_UNIT_SPELL_EFFECT)
            call UnitAddPermanentAbility(dummy, abilityId)
            call SetUnitAbilityLevel(dummy, abilityId, level)
            call UnitApplyTimedLife(dummy, 'BTLF', 1.)
            set issued = IssueTargetOrderById(dummy, orderId, target)
            call SetUnitPathing(dummy, false)
            call UnitAddPermanentAbility(dummy, 'Aloc')
            if issued then
                set completed = completed + 1
            endif
            exitwhen fixedTarget and not issued
        endloop
        call DeallocateGroup(poolGroup)
        call FinishMultiCast(caster, spellId, level, completed)

        set dummy = null
        set poolGroup = null
        set primary = null
        set target = null
        set caster = null
    endfunction

    private function MultiCastAllyOnEvent takes nothing returns boolean
        local integer casts
        local unit caster = GetTriggerUnit()

        if GetUnitAbilityLevel(caster, 'A088') > 0 then
            if GetTriggerEventId() == EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER then
                call SaveInteger(HY, GetHandleId(caster), '0ORD' + 1, GetIssuedOrderId())
            elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER then
                call SaveInteger(HY, GetHandleId(caster), '0ORD' + 1, 0)
            elseif GetTriggerEventId() == EVENT_PLAYER_UNIT_ISSUED_ORDER then
                call SaveInteger(HY, GetHandleId(caster), '0ORD' + 1, 0)
            endif

            if GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT and LoadInteger(HY, GetHandleId(caster), '0ORD' + 1) != 0 then
                if OXR(GetSpellAbilityId()) and GetSpellTargetUnit() != null and GetSpellAbilityId() != 0 and not IsUnitWard(caster) then
                    if IsPlayerAlly(GetOwningPlayer(GetSpellTargetUnit()), GetOwningPlayer(caster)) then
                        set casts = RollMultiCastForSpell(caster)
                        if casts > 1 then
                            call ExecuteAllyMultiCast(casts)
                        endif
                    endif
                endif
            endif
        endif

        set caster = null
        return false
    endfunction

    function MultiCastAllyOnHeroInit takes nothing returns nothing
        local trigger t = CreateTrigger()

        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_TARGET_ORDER)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_ISSUED_ORDER)
        call TriggerRegisterAnyUnitEvent(t, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(t, Condition(function MultiCastAllyOnEvent))

        set t = null
    endfunction

endscope
