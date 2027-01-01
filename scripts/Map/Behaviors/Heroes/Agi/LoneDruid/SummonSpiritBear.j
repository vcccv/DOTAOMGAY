scope SummonSpiritBear

    globals
        constant integer SKILL_INDEX_SUMMON_SPIRIT_BEAR = GetHeroSKillIndexBySlot(HERO_INDEX_LONE_DRUID, 1)

        // 熊灵单位
        private key SPIRIT_BEAR_UNIT
        // 熊灵单位物品持有者
        private key PLAYER_SPIRIT_BEAR_ITEM_HOLD

        private constant integer HY_KEY_BEAR = 0
        private constant integer HY_KEY_ENTANGLE_TICKS = 0
        private constant integer HY_KEY_ENTANGLE_TARGET = 0
        private constant integer HY_KEY_ENTANGLE_BEAR = 1
        private constant integer HY_KEY_RETURN_BEAR = 2
        private constant integer HY_KEY_RETURN_FLAG = 34
        private constant integer HY_KEY_RETURN_TIME = 785
    endglobals

    // 获取单位召唤的熊灵（供 Synergy.j 等模块复用）
    function GetUnitSummonedSpiritBear takes unit owner returns unit
        return Table[GetHandleId(owner)].unit[SPIRIT_BEAR_UNIT]
    endfunction

    private function GetPlayerSpiritBearItemHolder takes player ownerPlayer returns unit
        return Table[GetHandleId(ownerPlayer)].unit[PLAYER_SPIRIT_BEAR_ITEM_HOLD]
    endfunction

    // 死亡竞赛模式下将熊灵物品吐回泉水
    private function DropItemInDeathMatch takes nothing returns nothing
        local real tx
        local real ty
        if IsPlayerSentinel(GetOwningPlayer(UEDyingUnit)) then
            set tx = GetRectCenterX(gg_rct_SentinelRevivalPoint)
            set ty = GetRectCenterY(gg_rct_SentinelRevivalPoint)
        else
            set tx = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
            set ty = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
        endif
        if not IsItemDeathDrop(GetEnumItem()) then
            call SetItemPosition(GetEnumItem(), tx, ty)
        endif
    endfunction

    private function MoveItemToHolder takes nothing returns nothing
        local unit spiritBear = UEDyingUnit
        local player ownerPlayer = GetOwningPlayer(spiritBear)
        local unit itemHolder = GetPlayerSpiritBearItemHolder(ownerPlayer)

        if not IsItemDeathDrop(GetEnumItem()) then
            call UnitAddItem(itemHolder, GetEnumItem())
        endif

        call ShowUnit(itemHolder, true)
        set itemHolder = null
        set spiritBear = null
        set ownerPlayer = null
    endfunction

    private function OnItemEnum takes nothing returns nothing
        local integer itemIndex = GetItemIndexEx(GetEnumItem())
        if GetWidgetLife(GetEnumItem()) > 0 and itemIndex != Item_AegisOfTheImmortal then
            if Mode__DeathMatch then
                call DropItemInDeathMatch()
            else
                call MoveItemToHolder()
            endif
        endif
    endfunction

    private function OnSpiritBearDeath takes unit killer, unit spiritBear returns nothing
        local location loc = GetUnitLoc(spiritBear)
        local rect searchRect = RectFromCenterSizeBJ(loc, 400., 400.)
        local unit owner = GetUnitSummonSource(spiritBear)
        local integer level = GetUnitAbilityLevel(owner, 'A0A5')
        local player ownerPlayer = GetOwningPlayer(spiritBear)
        local unit itemHolder
        local real tx
        local real ty
        local integer charges

        call SetHeroXP(owner, GetHeroXP(owner) - (GetHeroXP(owner) / (125 - (25 * level))), false)
        call UnitDamageTargetEx(killer, owner, 5, 100. * I2R(level))

        if not Mode__DeathMatch then
            set itemHolder = GetPlayerSpiritBearItemHolder(ownerPlayer)
            if itemHolder == null then
                if IsPlayerSentinel(ownerPlayer) then
                    set tx = -6390
                    set ty = -5615
                else
                    set tx = 5875
                    set ty = 5000
                endif
                set itemHolder = CreateUnit(GetOwningPlayer(GetTriggerUnit()), 'e01F', tx, ty, 0)
                set Table[GetHandleId(ownerPlayer)].unit[PLAYER_SPIRIT_BEAR_ITEM_HOLD] = itemHolder
                call UnitAddTownPortalScrollAbility(itemHolder)
            endif
            // 银月
            if GetUnitAbilityLevel(spiritBear, MOON_SHARD_CONSUMED_ABILITY_ID) > 0 then
                call UnitAddPermanentAbility(itemHolder, MOON_SHARD_CONSUMED_ABILITY_ID)
            endif
            // 回城卷轴
            call SetUnitTownPortalScrollCharges(itemHolder, GetUnitTownPortalScrollCharges(spiritBear))
            call SetUnitTownPortalScrollCooldown(itemHolder, GetUnitTownPortalScrollCooldown(spiritBear))

            call EnumItemsInRect(searchRect, null, function OnItemEnum)
            call RemoveLocation(loc)
            call RemoveRect(searchRect)
        else
            if IsPlayerSentinel(GetOwningPlayer(UEDyingUnit)) then
                set tx = GetRectCenterX(gg_rct_SentinelRevivalPoint)
                set ty = GetRectCenterY(gg_rct_SentinelRevivalPoint)
            else
                set tx = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
                set ty = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
            endif
            set charges = GetUnitTownPortalScrollCharges(spiritBear)
            if charges > 0 then
                call DeferredCreateItem(ItemPowerUpId[Item_TownPortalScroll], tx, ty, ownerPlayer, true, charges)
            endif
            if GetUnitAbilityLevel(spiritBear, MOON_SHARD_CONSUMED_ABILITY_ID) > 0 then
                call DeferredCreateItem(ItemPowerUpId[Item_MoonShard], tx, ty, ownerPlayer, false, 0)
            endif
        endif

        set loc = null
        set searchRect = null
        set owner = null
        set ownerPlayer = null
        set itemHolder = null
    endfunction

    private function OnDeath takes unit killer, unit victim returns nothing
        local unit spiritBear
        if IsUnitSpiritBear(victim) then
            call OnSpiritBearDeath(killer, victim)
        elseif GetUnitSummonedSpiritBear(victim) != null then
            set spiritBear = GetUnitSummonedSpiritBear(victim)
            // 熊灵存活，且主人没有 A 杖时随主人阵亡
            if IsUnitAlive(spiritBear) and not IsUnitScepterUpgraded(victim) then
                call KillUnit(spiritBear)
            endif
            set spiritBear = null
        endif
    endfunction

    function SummonSpiritBearOnDeath takes nothing returns nothing
        call OnDeath(UEKillingUnit, UEDyingUnit)
    endfunction

    function SummonSpiritBearOnInitializer takes nothing returns nothing
        call RegisterUnitDeathMethod("SummonSpiritBearOnDeath")
    endfunction

    private function OnReturnDisableUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit spiritBear = LoadUnitHandle(HY, h, HY_KEY_RETURN_BEAR)
        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif GetTriggerEventId() == EVENT_UNIT_DAMAGED then
            if GetEventDamage() > 2 and GetEventDamageSource() != GetTriggerUnit() and IsPlayerValid(GetOwningPlayer(GetEventDamageSource())) then
                if GetUnitAbilityCooldownRemaining(spiritBear, 'A0A7') < 3.0 then
                    call SetUnitAbilityCooldownAbsolute(spiritBear, 'A0A7', 3.)
                endif
            endif
        endif
        set trig = null
        set spiritBear = null
        return false
    endfunction

    private function CreateReturnDisableTrig takes unit spiritBear returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, .2, true)
        call TriggerRegisterUnitEvent(trig, spiritBear, EVENT_UNIT_DAMAGED)
        call TriggerRegisterUnitEvent(trig, spiritBear, EVENT_UNIT_DEATH)
        call TriggerAddCondition(trig, Condition(function OnReturnDisableUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_RETURN_BEAR, spiritBear)
        call SaveReal(HY, h, HY_KEY_RETURN_TIME, .0)
        call SaveInteger(HY, h, HY_KEY_RETURN_FLAG, 1)
        set trig = null
    endfunction

    private function OnReturnSpell takes nothing returns boolean
        local unit spiritBear
        local unit owner
        if GetSpellAbilityId() == 'A0A7' then
            set spiritBear = GetTriggerUnit()
            set owner = GetUnitSummonSource(spiritBear)
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTarget.mdl", GetUnitX(spiritBear), GetUnitY(spiritBear)))
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTarget.mdl", GetUnitX(owner), GetUnitY(owner)))
            call SetUnitX(spiritBear, GetUnitX(owner) + GetRandomReal(25, 50) * Cos(GetRandomReal(0, 360)))
            call SetUnitY(spiritBear, GetUnitY(owner) + GetRandomReal(25, 50) * Sin(GetRandomReal(0, 360)))
            call DelayImmediateOrderById(spiritBear, 851972, 0)
        endif
        set spiritBear = null
        set owner = null
        return false
    endfunction

    function SummonSpiritBearOnHeroInit takes nothing returns nothing
        local trigger trig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(trig, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(trig, Condition(function OnReturnSpell))
        set trig = null
    endfunction

    private function SetBattleRoarLevel takes unit spiritBear, integer level, player ownerPlayer, boolean registerSpellEffectEvent returns nothing
        if level == 0 then
            return
        endif
        call UnitAddPermanentAbility(spiritBear, 'A34C')
        call SetUnitAbilityLevel(spiritBear, 'A34C', level)
        if registerSpellEffectEvent then
            call TriggerRegisterUnitEvent(UnitEventMainTrig, spiritBear, EVENT_UNIT_SPELL_EFFECT)
        endif
    endfunction

    function SummonSpiritBearOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local player ownerPlayer = GetOwningPlayer(owner)
        local integer level = GetUnitAbilityLevel(owner, 'A0A5')
        local unit spiritBear

        call SetPlayerTechResearched(ownerPlayer, 'R000', level)
        if level > 1 then
            set spiritBear = GetUnitSummonedSpiritBear(owner)
            if spiritBear != null then
                call AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspiritdone.mdl", spiritBear, "chest")
                if level == 2 then
                    call UnitAddMaxLife(spiritBear, 400)
                    call UnitAddPermanentAbility(spiritBear, 'A0A7')
                    call CreateReturnDisableTrig(spiritBear)
                elseif level == 3 then
                    call UnitAddMaxLife(spiritBear, 500)
                    call UnitAddPermanentAbility(spiritBear, 'A33C')
                elseif level == 4 then
                    call UnitAddMaxLife(spiritBear, 400)
                    call UnitAddPermanentAbility(spiritBear, 'A03A')
                    call UnitAddPermanentAbility(spiritBear, 'A0AH')
                endif
                call SetBattleRoarLevel(spiritBear, level - 1, ownerPlayer, true)
            endif
        endif
        set owner = null
        set ownerPlayer = null
        set spiritBear = null
    endfunction

    private function InheritHolderItems takes unit spiritBear returns nothing
        local unit itemHolder = GetPlayerSpiritBearItemHolder(GetOwningPlayer(spiritBear))
        if itemHolder != null and not Mode__DeathMatch then
            call UnitAddItem(spiritBear, UnitRemoveItemFromSlot(itemHolder, 0))
            call UnitAddItem(spiritBear, UnitRemoveItemFromSlot(itemHolder, 1))
            call UnitAddItem(spiritBear, UnitRemoveItemFromSlot(itemHolder, 2))
            call UnitAddItem(spiritBear, UnitRemoveItemFromSlot(itemHolder, 3))
            call UnitAddItem(spiritBear, UnitRemoveItemFromSlot(itemHolder, 4))
            call UnitAddItem(spiritBear, UnitRemoveItemFromSlot(itemHolder, 5))
            if GetUnitAbilityLevel(itemHolder, MOON_SHARD_CONSUMED_ABILITY_ID) > 0 then
                call UnitAddPermanentAbility(spiritBear, MOON_SHARD_CONSUMED_ABILITY_ID)
            endif
            call SetUnitTownPortalScrollCharges(spiritBear, GetUnitTownPortalScrollCharges(itemHolder))
            call SetUnitTownPortalScrollCooldown(spiritBear, GetUnitTownPortalScrollCooldown(itemHolder))
        endif
        call UnitUpdateDamagedItems(spiritBear, true)
        set itemHolder = null
    endfunction

    private function OnDisableAttackUpdate takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit spiritBear = LoadUnitHandle(HY, h, HY_KEY_BEAR)
        local unit owner = GetUnitSummonSource(spiritBear)
        if not IsUnitAlive(spiritBear) then
            call PauseTimer(tm)
            call DestroyTimer(tm)
            call FlushChildHashtable(HY, h)
        else
            if not IsUnitInRange(spiritBear, owner, 1100) and not IsUnitScepterUpgraded(owner) then
                if UnitAddPermanentAbility(spiritBear, 'A44E') then
                    call UnitIncDisableAttackCount(spiritBear)
                endif
            elseif GetUnitAbilityLevel(spiritBear, 'A44E') > 0 then
                if UnitRemoveAbility(spiritBear, 'A44E') then
                    call UnitDecDisableAttackCount(spiritBear)
                endif
            endif
        endif
        set owner = null
        set spiritBear = null
        set tm = null
    endfunction

    private function StartDisableAttackMonitor takes unit spiritBear returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        call TimerStart(tm, .2, true, function OnDisableAttackUpdate)
        call SaveUnitHandle(HY, h, HY_KEY_BEAR, spiritBear)
        set tm = null
    endfunction

    function SummonSpiritBearOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local player casterPlayer = GetOwningPlayer(caster)
        local real x = GetUnitX(caster)
        local real y = GetUnitY(caster)
        local group enumGroup = AllocationGroup(266)
        local integer level = GetUnitAbilityLevel(caster, 'A0A5')
        local integer bearTypeId = 0
        local unit first
        local unit spiritBear = null

        call GroupEnumUnitsOfPlayer(enumGroup, casterPlayer, null)
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call GroupRemoveUnit(enumGroup, first)

            if IsUnitSpiritBear(first) and not IsUnitIllusion(first) and IsUnitAlive(first) then
                set spiritBear = first
                exitwhen true
            endif
        endloop
        call DeallocateGroup(enumGroup)
        set first = null

        if spiritBear == null then
            if level == 1 then
                set bearTypeId = 'n004'
            elseif level == 2 then
                set bearTypeId = 'n018'
            elseif level == 3 then
                set bearTypeId = 'n01C'
            else
                set bearTypeId = 'n01G'
            endif
            set spiritBear = SummonUnit(caster, bearTypeId, x, y, GetUnitFacing(caster))
            set Table[GetHandleId(caster)].unit[SPIRIT_BEAR_UNIT] = spiritBear
            call SetBattleRoarLevel(spiritBear, level - 1, casterPlayer, true)
            call UnitAddTownPortalScrollAbility(spiritBear)

            call InheritHolderItems(spiritBear)
            call AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspiritdone.mdl", spiritBear, "chest")
            call CreateReturnDisableTrig(spiritBear)
            call SetUnitAbilityLevel(spiritBear, 'A09Y', level)
            call StartDisableAttackMonitor(spiritBear)
        else
            call AddSpecialEffectTarget("Abilities\\Spells\\Orc\\FeralSpirit\\feralspiritdone.mdl", spiritBear, "chest")
            call SetWidgetLife(spiritBear, GetUnitState(spiritBear, UNIT_STATE_MAX_LIFE))
            call SetUnitPosition(spiritBear, GetUnitX(caster), GetUnitY(caster))
        endif
        // 协同移速与护甲加成
        if GetUnitAbilityLevel(caster, 'A0A8') > 0 then
            call SetUnitMoveSpeed(spiritBear, GetUnitDefaultMoveSpeed(spiritBear) + 8 * GetUnitAbilityLevel(caster, 'A0A8') + GetPlayerTechCount(casterPlayer, 'R000', false) * 10)
            if GetUnitAbilityLevel(spiritBear, 'A3IL') == 0 then
                call UnitAddPermanentAbility(spiritBear, 'A3IL')
            endif
            call SetUnitAbilityLevel(spiritBear, 'A3IL', GetUnitAbilityLevel(caster, 'A0A8'))
        endif
        set spiritBear = null
        set caster = null
        set casterPlayer = null
        set enumGroup = null
    endfunction

    //***************************************************************************
    //*
    //*  熊灵被动：缠绕之爪
    //*
    //***************************************************************************
    private function OnEntangleTick takes nothing returns nothing
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_ENTANGLE_TARGET)
        local unit bear = LoadUnitHandle(HY, h, HY_KEY_ENTANGLE_BEAR)
        local integer ticks = LoadInteger(HY, h, HY_KEY_ENTANGLE_TICKS) + 1
        call SaveInteger(HY, h, HY_KEY_ENTANGLE_TICKS, ticks)
        if GetHandleId(bear) != 0 and (GetUnitAbilityLevel(target, 'B0C1') > 0 or ticks == 1) then
            call UnitDamageTargetEx(I_X(bear), target, 2, 30)
        endif
        if IsUnitDeath(target) or (GetUnitAbilityLevel(target, 'B0C1') == 0 and ticks > 1) then
            call PauseTimer(tm)
            call DestroyTimer(tm)
            call FlushChildHashtable(HY, h)
        elseif ticks == 1 then
            call TimerStart(tm, .5, true, function OnEntangleTick)
        endif
        set target = null
        set bear = null
        set tm = null
    endfunction

    private function ApplyEntangle takes unit bear, unit target returns nothing
        local unit dummy = CreateUnit(GetOwningPlayer(bear), 'e00E', GetUnitX(target), GetUnitY(target), 0)
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)
        call TimerStart(tm, 0, false, function OnEntangleTick)
        call SaveUnitHandle(HY, h, HY_KEY_ENTANGLE_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_ENTANGLE_BEAR, bear)
        call UnitAddAbility(dummy, 'A1GZ')
        call IssueTargetOrderById(dummy, 852106, target)
        set dummy = null
        set tm = null
    endfunction

    function SpiritBearEntangleOnAttack takes nothing returns nothing
        if IsUnitSpiritBear(DESource) and IsUnitIllusion(DESource) == false then
            if GetUnitAbilityLevel(DESource, 'A33C') > 0 and not IsUnitBroken(DESource) and GetGameTime() > LoadReal(ObjectHashTable, GetHandleId(DESource), 'A33C') and GetUnitPseudoRandom(DESource, 'A33C', 20) then
                call SaveReal(ObjectHashTable, GetHandleId(DESource), 'A33C', GetGameTime() + 5)
                call ApplyEntangle(DESource, DETarget)
            endif
        endif
    endfunction

    function SpiritBearEntangleOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("SpiritBearEntangleOnAttack", 3)
    endfunction

endscope
