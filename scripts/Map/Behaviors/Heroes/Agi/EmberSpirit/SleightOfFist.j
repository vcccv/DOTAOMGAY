scope SleightOfFist

    globals
        constant integer SKILL_INDEX_SLEIGHT_OF_FIST = GetHeroSKillIndexBySlot(HERO_INDEX_EMBER_SPIRIT, 2)

        private constant integer HY_KEY_DELAY_CASTER = 0
        private constant integer HY_KEY_DELAY_LEVEL = 0
        private constant integer HY_KEY_DELAY_X = 1
        private constant integer HY_KEY_DELAY_Y = 2

        private constant integer HY_KEY_HIT_CASTER = 0
        private constant integer HY_KEY_HIT_TARGET = 1
        private constant integer HY_KEY_HIT_DONE_GROUP = 2
        private constant integer HY_KEY_HIT_PENDING_GROUP = 3

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_CAST_X = 6
        private constant integer HY_KEY_CAST_Y = 7
        private constant integer HY_KEY_DUMMY = 19
        private constant integer HY_KEY_PENDING_GROUP = 22
        private constant integer HY_KEY_FOG = 42
        private constant integer HY_KEY_DONE_GROUP = 187
        private constant integer HY_KEY_ORIGIN_X = 189
        private constant integer HY_KEY_ORIGIN_Y = 190
        private constant integer HY_KEY_TEMP_CRIT = 191
        private constant integer HY_KEY_JINADA_READY = 'A1IQ' + 183
    endglobals

    private function RemoveHexBuffs takes unit caster returns nothing
        call UnitRemoveAbility(caster, 'BOhx')
        call UnitRemoveAbility(caster, 'B00H')
    endfunction

    private function RemoveAttackSpeedBonus takes unit caster returns nothing
        call UnitRemoveAbility(caster, 'A2H9')
        call UnitRemoveAbility(caster, 'B0FM')
    endfunction

    private function RemoveHeroDamageBonus takes unit caster returns nothing
        call UnitRemoveAbility(caster, 'A2JH')
        call UnitRemoveAbility(caster, 'A2JG')
        call UnitRemoveAbility(caster, 'A2JJ')
        call UnitRemoveAbility(caster, 'A2JI')
        call UnitRemoveAbility(caster, 'B0FL')
    endfunction

    private function AddAttackSpeedBonus takes unit caster returns nothing
        call UnitAddPermanentAbility(caster, 'A2H9')
        call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A2H9', false)
    endfunction

    private function AddHeroDamageBonus takes unit caster, integer level returns nothing
        if level < 1 then
            return
        endif
        if level == 1 then
            call UnitAddPermanentAbility(caster, 'A2JH')
        elseif level == 2 then
            call UnitAddPermanentAbility(caster, 'A2JG')
        elseif level == 3 then
            call UnitAddPermanentAbility(caster, 'A2JJ')
        else
            call UnitAddPermanentAbility(caster, 'A2JI')
        endif
    endfunction

    private function OnAttackHit takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_HIT_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_HIT_TARGET)
        local group doneGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_DONE_GROUP)
        local group pendingGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_PENDING_GROUP)
        if GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamageSource() == caster and SpellDamageCount < 1 then
                call GroupAddUnit(doneGroup, target)
                call GroupRemoveUnit(pendingGroup, target)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            endif
        else
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif
        set caster = null
        set target = null
        set doneGroup = null
        set pendingGroup = null
        set trig = null
        return false
    endfunction

    // 只记录本次从一级切到二级的暴击。长大！等组合原本就是二级，不能在收尾时解除。
    private function GetUnmodifiedJinada takes unit caster returns integer
        if Mode__BalanceOff or not LoadBoolean(HY, GetHandleId(caster), HY_KEY_JINADA_READY) then
            return 0
        endif
        if GetUnitAbilityLevel(caster, 'A1J2') == 1 then
            return 'A1J2'
        elseif GetUnitAbilityLevel(caster, 'A1IT') == 1 then
            return 'A1IT'
        elseif GetUnitAbilityLevel(caster, 'A1J1') == 1 then
            return 'A1J1'
        elseif GetUnitAbilityLevel(caster, 'A1J0') == 1 then
            return 'A1J0'
        endif
        return 0
    endfunction

    private function RestoreJinada takes unit caster, integer critId returns nothing
        if critId != 0 and LoadBoolean(HY, GetHandleId(caster), HY_KEY_JINADA_READY) and GetUnitAbilityLevel(caster, critId) == 2 then
            call SetUnitAbilityLevel(caster, critId, 1)
        endif
    endfunction

    private function AttackTarget takes unit caster, unit target, integer level returns nothing
        local real angle = GetRandomReal(0, 360)
        local real x = GetUnitX(target) + 50 * Cos(angle * bj_DEGTORAD)
        local real y = GetUnitY(target) + 50 * Sin(angle * bj_DEGTORAD)
        local trigger trig = null
        local integer h
        local integer parentH = GetHandleId(GetTriggeringTrigger())
        local integer critId = 0
        call SetUnitPosition(caster, x, y)
        call SetUnitFacing(caster, bj_RADTODEG * Atan2(GetUnitY(target) - GetUnitY(caster), GetUnitX(target) - GetUnitX(caster)))
        call SetUnitAnimation(caster, "Attack")
        call DestroyEffect(AddSpecialEffectTarget("war3mapImported\\Fire_Blink_2.mdx", caster, "chest"))
        call RemoveHeroDamageBonus(caster)
        if IsUnitType(target, UNIT_TYPE_HERO) or IsUnitIllusion(target) then
            call AddHeroDamageBonus(caster, level)
            call UnitRemoveAbility(caster, 'A2JF')
            set critId = GetUnmodifiedJinada(caster)
            if critId != 0 then
                call SetUnitAbilityLevel(caster, critId, 2)
            endif
        else
            // 对小兵50%伤害
            call UnitAddPermanentAbility(caster, 'A2JF')
            call SetPlayerAbilityAvailableEx(GetOwningPlayer(caster), 'A2JF', false)
        endif

        if IssueTargetOrderById(caster, 851983, target) then
            // 自身的攻击命令事件已经结束，后续打断命令才需要恢复。
            if critId != 0 then
                call SaveInteger(HY, parentH, HY_KEY_TEMP_CRIT, critId)
            endif
            set trig = CreateTrigger()
            call TriggerRegisterUnitEvent(trig, target, EVENT_UNIT_DAMAGED)
            call TriggerRegisterTimerEvent(trig, .2, false)
            call TriggerAddCondition(trig, Condition(function OnAttackHit))
            set h = GetHandleId(trig)
            call SaveUnitHandle(HY, h, HY_KEY_HIT_CASTER, caster)
            call SaveUnitHandle(HY, h, HY_KEY_HIT_TARGET, target)
            call SaveGroupHandle(HY, h, HY_KEY_HIT_DONE_GROUP, LoadGroupHandle(HY, parentH, HY_KEY_DONE_GROUP))
            call SaveGroupHandle(HY, h, HY_KEY_HIT_PENDING_GROUP, LoadGroupHandle(HY, parentH, HY_KEY_PENDING_GROUP))
            set trig = null
        else
            call RestoreJinada(caster, critId)
            call GroupAddUnit(LoadGroupHandle(HY, parentH, HY_KEY_DONE_GROUP), target)
            call GroupRemoveUnit(LoadGroupHandle(HY, parentH, HY_KEY_PENDING_GROUP), target)
        endif
    endfunction

    // 移除所有缠绕效果
    private function DispelRoots takes unit caster returns nothing
        call UnitDispelDisableMoveBuff(caster)
    endfunction

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local group doneGroup = LoadGroupHandle(HY, h, HY_KEY_DONE_GROUP)
        local group pendingGroup = LoadGroupHandle(HY, h, HY_KEY_PENDING_GROUP)
        local unit target = null
        local boolean found = false
        local fogmodifier fog = LoadFogModifierHandle(HY, h, HY_KEY_FOG)
        loop
            exitwhen FirstOfGroup(pendingGroup) == null or found
            set target = FirstOfGroup(pendingGroup)
            call GroupRemoveUnit(pendingGroup, target)
            if IsUnitDeath(target) then
                call GroupRemoveUnit(pendingGroup, target)
            elseif IsUnitInGroup(target, doneGroup) and target != null then
                set target = null
                set found = false
            else
                set found = true
            endif
        endloop
        call DispelRoots(caster)
        // 4318 为无影拳状态键，4319 为激活火之余烬状态键
        if found == false or LoadInteger(HY, GetHandleId(caster), 4319) == 1 or IsUnitDeath(caster) then
            call SaveInteger(HY, GetHandleId(caster), 4318, 2)
            call RemoveAttackSpeedBonus(caster)
            call UnitRemoveAbility(caster, 'QF90')
            call UnitRemoveAbility(caster, 'QF91')
            call UnitRemoveAbility(caster, 'QF92')
            call UnitRemoveAbility(caster, 'QF93')
            call UnitRemoveAbility(caster, 'QF94')
            call UnitRemoveAbility(caster, 'QF95')
            call UnitRemoveAbility(caster, 'A2JF')
            call RemoveHeroDamageBonus(caster)
            call DispelRoots(caster)
            call RemoveHexBuffs(caster)
            call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'A1UL', true)
            call YDWEUnitTransform(caster, LoadInteger(ExtraHT, GetHandleId(caster), HTKEY_UNIT_ORIGIN_TYPEID))
            call SetUnitCurrentScaleEx(caster, GetUnitCurrentScale(caster))
            if (LoadInteger(HY, GetHandleId(caster), 4319) == 1) == false then
                call SetUnitX(caster, LoadReal(HY, h, HY_KEY_ORIGIN_X))
                call SetUnitY(caster, LoadReal(HY, h, HY_KEY_ORIGIN_Y))
            endif
            call ResetUnitVertexColor(caster)
            call SetUnitVertexColorEx(caster, -1, -1, -1, 255)
            call UnitDecNoPathingCount(caster)
            call UnitDecInvulnerableCount(caster)
            if GetUnitAbilityLevel(caster, 'A0MQ') + GetUnitAbilityLevel(caster, 'A1B6') > 0 then
                call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'A0MQ', true)
                call SetPlayerAbilityAvailable(GetOwningPlayer(caster), 'A1B6', true)
            endif
            call SetUnitTimeScale(caster, 1)
            call DeallocateGroup(doneGroup)
            call DeallocateGroup(pendingGroup)
            call RemoveUnit(LoadUnitHandle(HY, h, HY_KEY_DUMMY))
            call FogModifierStop(fog)
            call DestroyFogModifier(fog)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        else
            call GroupAddUnit(doneGroup, target)
            call AttackTarget(caster, target, LoadInteger(HY, h, HY_KEY_LEVEL))
        endif
        set fog = null
        set trig = null
        set caster = null
        set target = null
        set pendingGroup = null
        set doneGroup = null
        return false
    endfunction

    private function OnSleightEvent takes nothing returns boolean
        local integer h = GetHandleId(GetTriggeringTrigger())
        local integer critId = LoadInteger(HY, h, HY_KEY_TEMP_CRIT)
        // 中断、换目标和整次施法结束都先收回上一击的临时调整。
        if critId != 0 then
            call RemoveSavedInteger(HY, h, HY_KEY_TEMP_CRIT)
            call RestoreJinada(LoadUnitHandle(HY, h, HY_KEY_CASTER), critId)
        endif
        if GetTriggerEventId() == EVENT_UNIT_ISSUED_ORDER or GetTriggerEventId() == EVENT_UNIT_ISSUED_POINT_ORDER or GetTriggerEventId() == EVENT_UNIT_ISSUED_TARGET_ORDER then
            return false
        endif
        return OnUpdate()
    endfunction

    private function OnDelayedStart takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_DELAY_CASTER)
        local real x = LoadReal(HY, h, HY_KEY_DELAY_X)
        local real y = LoadReal(HY, h, HY_KEY_DELAY_Y)
        local integer level = LoadInteger(HY, h, HY_KEY_DELAY_LEVEL)
        local trigger trig = CreateTrigger()
        local integer th = GetHandleId(trig)
        local player casterPlayer = GetOwningPlayer(caster)
        local fogmodifier fog = CreateFogModifierRadius(casterPlayer, FOG_OF_WAR_VISIBLE, x, y, 600, true, true)
        local unit dummy = CreateUnit(casterPlayer, 'h0E7', GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))
        local group enumGroup = AllocationGroup(465)
        local group pendingGroup = AllocationGroup(466)
        local real modelScale
        local unit first
        local real area = 150 + 100 * level

        call FlushChildHashtable(HY, h)
        call DestroyTimer(tm)

        call UnitRemoveAbility(caster, 'B01N')
        call UnitRemoveAbility(caster, 'Aetl')
        call SetUnitVertexColor(dummy, 255, 255, 255, 100)
        call FogModifierStart(fog)
        // 4318 为无影拳状态键
        call SaveInteger(HY, GetHandleId(caster), 4318, 1)

        call GroupEnumUnitsInRange(enumGroup, x, y, area + MAX_UNIT_COLLISION, null)
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call GroupRemoveUnit(enumGroup, first)
            if IsAliveNotStrucNotWard(first) and IsUnitInRangeXY(first, x, y, area) and IsUnitVisibleToPlayer(first, casterPlayer) and IsUnitEnemy(first, casterPlayer) then
                call GroupAddUnit(pendingGroup, first)
            endif
        endloop

        call DeallocateGroup(enumGroup)

        call DispelRoots(caster)
        call RemoveHexBuffs(caster)
        if GetUnitAbilityLevel(caster, 'A0MQ') + GetUnitAbilityLevel(caster, 'A1B6') > 0 then
            call SetPlayerAbilityAvailable(casterPlayer, 'A0MQ', false)
            call SetPlayerAbilityAvailable(casterPlayer, 'A1B6', false)
        endif
        call SetPlayerAbilityAvailable(casterPlayer, 'A1UL', false)

        // 获取火猫的模型缩放后应用到残影马甲
        set modelScale = SetUnitCurrentScaleEx(caster, GetUnitCurrentScale(caster))
        call SetUnitScale(dummy, modelScale, modelScale, modelScale)

        call SetUnitVertexColorEx(caster, -1, -1, -1, 125)
        call UnitIncNoPathingCount(caster)
        call UnitIncInvulnerableCount(caster)
        call SetUnitTimeScale(caster, 3)
        call TriggerRegisterTimerEvent(trig, .2, true)
        if not Mode__BalanceOff and GetUnitAbilityLevel(caster, 'A524') > 0 then
            call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_ISSUED_ORDER)
            call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_ISSUED_POINT_ORDER)
            call TriggerRegisterUnitEvent(trig, caster, EVENT_UNIT_ISSUED_TARGET_ORDER)
        endif
        call TriggerAddCondition(trig, Condition(function OnSleightEvent))
        call SaveUnitHandle(HY, th, HY_KEY_CASTER, caster)
        call SaveInteger(HY, th, HY_KEY_LEVEL, level)
        call SaveReal(HY, th, HY_KEY_CAST_X, x * 1.)
        call SaveReal(HY, th, HY_KEY_CAST_Y, y * 1.)
        call SaveReal(HY, th, HY_KEY_ORIGIN_X, GetUnitX(caster) * 1.)
        call SaveReal(HY, th, HY_KEY_ORIGIN_Y, GetUnitY(caster) * 1.)
        call SaveGroupHandle(HY, th, HY_KEY_DONE_GROUP, AllocationGroup(466))
        call SaveGroupHandle(HY, th, HY_KEY_PENDING_GROUP, pendingGroup)
        call SaveFogModifierHandle(HY, th, HY_KEY_FOG, fog)
        call SaveUnitHandle(HY, th, HY_KEY_DUMMY, dummy)
        call AddAttackSpeedBonus(caster)
        call TriggerEvaluate(trig)
        set caster = null
        set tm = null
        set fog = null
        set dummy = null
        set enumGroup = null
        set pendingGroup = null
        set trig = null
        set casterPlayer = null
    endfunction

    function SleightOfFistOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        // 4319 为激活火之余烬状态键
        if GetUnitTypeId(caster) == 'N0MH' or LoadInteger(HY, GetHandleId(caster), 4319) == 1 or IsUnitAttackDisabled(caster) then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), "现在无法使用。")
        endif
        set caster = null
    endfunction

    function SleightOfFistOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local integer level = GetUnitAbilityLevel(caster, 'A2H0') + GetUnitAbilityLevel(caster, 'QB0L')
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        call SaveUnitHandle(HY, h, HY_KEY_DELAY_CASTER, caster)
        call SaveReal(HY, h, HY_KEY_DELAY_X, x)
        call SaveReal(HY, h, HY_KEY_DELAY_Y, y)
        call SaveInteger(HY, h, HY_KEY_DELAY_LEVEL, level)
        call TimerStart(tm, 0, false, function OnDelayedStart)
        set tm = null
        set caster = null
    endfunction

endscope
