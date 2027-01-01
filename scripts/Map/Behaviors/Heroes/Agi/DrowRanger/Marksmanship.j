scope Marksmanship

    //***************************************************************************
    //*
    //*  射手天赋
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_MARKSMANSHIP = GetHeroSKillIndexBySlot(HERO_INDEX_DROW_RANGER, 4)

        private constant integer MARKSMANSHIP_ABILITY_ID = 'QF88'
        private constant integer MARKSMANSHIP_DISPLAY_ID = 'A0VC'
        private constant integer MARKSMANSHIP_AGI_BONUS_ID = 'A2NX'
        private constant integer MARKSMANSHIP_NON_AGI_BONUS_ID = 'A33L'
        private constant integer MARKSMANSHIP_FX_ABILITY_ID = 'A3B6'
        private constant integer MARKSMANSHIP_SPLIT_MISSILE_ID = 'h30C'

        private constant integer HY_KEY_OWNER = 0
        private constant integer HY_KEY_IS_ILLUSION = 0
        private constant integer HY_KEY_ILLUSION_LEVEL = 0
        private constant integer HY_KEY_MELEE_GRACE_TICKS = 1
        private constant integer HY_KEY_SPLIT_DATA = 'xhts'

        private boolean noEnemyHeroNearby = false
    endglobals

    private function CheckNearbyEnemyHeroFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local unit owner = Temp__ArrayUnit[0]

        if noEnemyHeroNearby and IsUnitType(candidate, UNIT_TYPE_HERO) and IsUnitEnemy(owner, GetOwningPlayer(candidate)) and IsAliveNotStrucNotWard(candidate) then
            set noEnemyHeroNearby = false
        endif

        set candidate = null
        set owner = null
        return false
    endfunction

    private function OnMarksmanshipTick takes nothing returns nothing
        local integer level
        local timer expired = GetExpiredTimer()
        local integer h = GetHandleId(expired)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_OWNER)

        if GetHandleId(owner) > 0 then
            set Temp__ArrayUnit[0] = owner
            set noEnemyHeroNearby = true
            if not LoadBoolean(HY, h, HY_KEY_IS_ILLUSION) then
                if GetUnitAbilityLevel(owner, MARKSMANSHIP_DISPLAY_ID) < GetUnitAbilityLevel(owner, MARKSMANSHIP_ABILITY_ID) then
                    call SetUnitAbilityLevel(owner, MARKSMANSHIP_DISPLAY_ID, GetUnitAbilityLevel(owner, MARKSMANSHIP_ABILITY_ID))
                endif
            endif

            // AK 为公共临时枚举单位组
            call GroupEnumUnitsInArea(AK, GetWidgetX(owner), GetWidgetY(owner), 400, Condition(function CheckNearbyEnemyHeroFilter))
            if noEnemyHeroNearby and not IsUnitBroken(owner) then
                call SaveInteger(HY, h, HY_KEY_MELEE_GRACE_TICKS, 0)
                if LoadBoolean(HY, h, HY_KEY_IS_ILLUSION) then
                    set level = LoadInteger(HY, h, HY_KEY_ILLUSION_LEVEL)
                else
                    set level = GetUnitAbilityLevel(owner, MARKSMANSHIP_ABILITY_ID)
                endif
                if GetUnitAbilityLevel(owner, MARKSMANSHIP_AGI_BONUS_ID) != level then
                    call UnitAddPermanentAbility(owner, MARKSMANSHIP_AGI_BONUS_ID)
                    call UnitAddPermanentAbility(owner, MARKSMANSHIP_FX_ABILITY_ID)
                    call SetUnitAbilityLevel(owner, MARKSMANSHIP_AGI_BONUS_ID, level)
                    if GetHeroMainAttributesType(owner) != HERO_ATTRIBUTE_AGI then
                        call UnitAddPermanentAbility(owner, MARKSMANSHIP_NON_AGI_BONUS_ID)
                        call SetUnitAbilityLevel(owner, MARKSMANSHIP_NON_AGI_BONUS_ID, level)
                    endif
                endif
                set owner = null
                set expired = null
                return
            elseif not noEnemyHeroNearby then
                call SaveInteger(HY, h, HY_KEY_MELEE_GRACE_TICKS, LoadInteger(HY, h, HY_KEY_MELEE_GRACE_TICKS) + 1)
                // 近战英雄获得 4 秒宽限期（40 * 0.1s）再移除射手天赋加成
                if IsUnitType(owner, UNIT_TYPE_MELEE_ATTACKER) and LoadInteger(HY, h, HY_KEY_MELEE_GRACE_TICKS) < 40 then
                    set owner = null
                    set expired = null
                    return
                endif
            endif

            call UnitRemoveAbility(owner, MARKSMANSHIP_AGI_BONUS_ID)
            call UnitRemoveAbility(owner, MARKSMANSHIP_NON_AGI_BONUS_ID)
            call UnitRemoveAbility(owner, MARKSMANSHIP_FX_ABILITY_ID)
        else
            call FlushChildHashtable(HY, h)
            call PauseTimer(expired)
            call DestroyTimer(expired)
        endif

        set owner = null
        set expired = null
    endfunction

    private function StartIllusionMarksmanship takes unit illusion, integer level returns nothing
        local timer tm = CreateTimer()
        local integer h = GetHandleId(tm)

        call SaveUnitHandle(HY, h, HY_KEY_OWNER, illusion)
        call TimerStart(tm, .1, true, function OnMarksmanshipTick)
        call SaveInteger(HY, h, HY_KEY_ILLUSION_LEVEL, level)
        call SaveBoolean(HY, h, HY_KEY_IS_ILLUSION, true)

        set tm = null
    endfunction

    // 供 UnitIllusion 通过 ExecuteFunc 同步射手天赋给幻象
    function MarksmanshipOnIllusionSync takes nothing returns nothing
        local unit illusion = LoadUnitHandle(OtherHashTable2, 'ILLU', 0)
        local unit owner = LoadUnitHandle(OtherHashTable2, 'ILLU', 1)

        call RemoveSavedHandle(OtherHashTable2, 'ILLU', 0)
        call RemoveSavedHandle(OtherHashTable2, 'ILLU', 1)
        if GetUnitAbilityLevel(owner, MARKSMANSHIP_DISPLAY_ID) > 0 then
            call StartIllusionMarksmanship(illusion, GetUnitAbilityLevel(owner, MARKSMANSHIP_DISPLAY_ID))
        endif

        set illusion = null
        set owner = null
    endfunction

    // 神杖分裂箭触发物品攻击特效（金箍棒、双刀/散华、晕锤/深渊、电锤、散失、黯灭、冰眼、毒球）
    private function ApplySplitArrowModifiers takes unit attacker, unit target returns nothing
        local integer bashChance

        if GetUnitAbilityLevel(attacker, 'A061') == 1 then
            if GetUnitPseudoRandom(attacker, 'A061', 35) then
                call TGA(attacker, target, 5)
            endif
        endif
        if GetItemOfTypeFromUnit(attacker, ItemRealId[Item_SangeAndYasha]) != null then
            if GetUnitPseudoRandom(attacker, ItemRealId[Item_SangeAndYasha], 16) then
                call ISO(target)
            endif
        elseif GetItemOfTypeFromUnit(attacker, ItemRealId[Item_Sange]) != null or GetItemOfTypeFromUnit(attacker, ItemRealId[Item_SilverEdge]) != null or GetItemOfTypeFromUnit(attacker, ItemRealId[Item_HeavenHalberd]) != null then
            if GetUnitPseudoRandom(attacker, ItemRealId[Item_Sange], 15) then
                call IYO(target)
            endif
        endif
        if GetUnitAbilityLevel(attacker, 'A3L2') > 0 then
            if IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER) then
                set bashChance = 25
            else
                set bashChance = 10
            endif
            if LoadInteger(HY, GetHandleId(attacker), 'bash') != 1 and GetUnitPseudoRandom(attacker, 'A3L2', bashChance) then
                if GetUnitAbilityLevel(attacker, 'A3TZ') == 1 then
                    call StartUnitAbilityCooldownAbsolute(attacker, 'A3TZ')
                endif
                call StartTimedUnitFlag(attacker, 'bash', 2.3)
                call TGA(attacker, target, 4)
            endif
        endif
        if GetUnitAbilityLevel(attacker, 'A0JH') > 0 or GetUnitAbilityLevel(attacker, 'A0FJ') > 0 then
            call B1O(attacker, target)
        endif
        if GetUnitAbilityLevel(attacker, 'Afbt') > 0 and not IsUnitMagicImmune(target) then
            call B4O(attacker, target)
        endif
        call B7R(attacker, target)
        if GetUnitAbilityLevel(attacker, 'A2KV') > 0 then
            call QZA(target, IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER))
        endif
        if GetUnitAbilityLevel(attacker, 'A1V7') > 0 then
            call Q0A(target, attacker, IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER))
        endif
    endfunction

    function MarksmanshipUpgradeMissileOnHit takes nothing returns nothing
        local unit target = MissileHitTargetUnit
        local integer h = GetHandleId(GetTriggeringTrigger())
        local unit attacker = LoadUnitHandle(HY, h, HY_KEY_SPLIT_DATA)

        call UnitDamageTargetEx(attacker, target, 2, LoadReal(HY, h, HY_KEY_SPLIT_DATA))
        call ApplySplitArrowModifiers(attacker, target)

        set attacker = null
        set target = null
    endfunction

    private function LaunchSplitArrow takes unit attacker, unit primaryTarget, unit splitTarget, real damage returns nothing
        local trigger trig = LaunchMissileDummyById(primaryTarget, splitTarget, MARKSMANSHIP_SPLIT_MISSILE_ID, "MarksmanshipUpgradeMissileOnHit", 900, true, true)
        local integer h = GetHandleId(trig)

        call SaveReal(HY, h, HY_KEY_SPLIT_DATA, damage)
        call SaveUnitHandle(HY, h, HY_KEY_SPLIT_DATA, attacker)

        set trig = null
    endfunction

    private function LaunchSplitArrowsNearTarget takes unit attacker, unit primaryTarget returns nothing
        local group enumGroup = AllocationGroup(79912)
        local group targGroup = AllocationGroup(79913)
        local unit first
        local real damage = (GetUnitState(attacker, UNIT_STATE_ATTACK1_DAMAGE_BASE) + GetUnitState(attacker, UNIT_STATE_ATTACK1_DAMAGE_BONUS)) * 0.5
        local real x = GetUnitX(primaryTarget)
        local real y = GetUnitY(primaryTarget)
        local real area = 450.
        local player ownerPlayer = GetOwningPlayer(attacker)
        local integer count

        call GroupEnumUnitsInRange(enumGroup, x, y, area + MAX_UNIT_COLLISION, null)
        loop
            set first = FirstOfGroup(enumGroup)
            exitwhen first == null
            call GroupRemoveUnit(enumGroup, first)

            // 敌对、存活、非守卫、非信使、非建筑、非虚无、非无敌、可见
            if UnitAlive(first) and IsUnitInRangeXY(first, x, y, area) /*
                */ and IsUnitEnemy(first, ownerPlayer) and IsUnitVisibleToPlayer(first, ownerPlayer) /*
                */ and not IsUnitWard(first) and not IsUnitCourier(first) and not IsUnitStructure(first) /*
                */ and not IsUnitEthereal(first) and not IsUnitInvulnerable(first) then
                call GroupAddUnit(targGroup, first)
            endif
        endloop

        set count = 1
        loop
            set first = GroupPickRandomUnit(targGroup)
            exitwhen first == null or count > 3
            call GroupRemoveUnit(targGroup, first)
            if first != primaryTarget then
                call LaunchSplitArrow(attacker, primaryTarget, first, damage)
                set count = count + 1
            endif
        endloop

        call DeallocateGroup(enumGroup)
        call DeallocateGroup(targGroup)

        set enumGroup = null
        set targGroup = null
        set first = null
        set ownerPlayer = null
    endfunction

    function MarksmanshipUpgradeOnDamaged takes nothing returns nothing
        if not IsUnitBroken(DESource) and IsUnitScepterUpgraded(DESource) /*
            */ and GetUnitAbilityLevel(DESource, MARKSMANSHIP_ABILITY_ID) > 0 and IsUnitEnemy(DESource, GetOwningPlayer(DETarget)) then
            call LaunchSplitArrowsNearTarget(DESource, DETarget)
        endif
    endfunction

    function MarksmanshipOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        local timer tm = CreateTimer()

        call SaveUnitHandle(HY, GetHandleId(tm), HY_KEY_OWNER, owner)
        call SaveBoolean(HY, GetHandleId(owner), 4336821, false)
        call TimerStart(tm, .1, true, function OnMarksmanshipTick)

        set tm = null
        set owner = null
    endfunction

    function MarksmanshipOnGetScepterUpgrade takes nothing returns nothing
        call RegisterUnitAttackFunc("MarksmanshipUpgradeOnDamaged", 0)
    endfunction

    function MarksmanshipOnLostScepterUpgrade takes nothing returns nothing
    endfunction

endscope
