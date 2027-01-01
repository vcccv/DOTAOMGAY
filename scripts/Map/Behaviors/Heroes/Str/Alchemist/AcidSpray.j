scope AcidSpray

    //***************************************************************************
    //*
    //*  酸性喷雾
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_ACID_SPRAY = GetHeroSKillIndexBySlot(HERO_INDEX_ALCHEMIST, 1)

        private constant integer HT_KEY_CASTER = 0
        private constant integer HT_KEY_ACTIVE_GROUP = 1
        private constant integer HT_KEY_FX = 2
        private constant integer HT_KEY_PLAYER = 3
        private constant integer HT_KEY_TICK_COUNT = 0
        private constant integer HT_KEY_DAMAGE = 1
        private constant integer HT_KEY_ARMOR_LOSS = 2
        private constant integer HT_KEY_CENTER_X = 0
        private constant integer HT_KEY_CENTER_Y = 1

        private constant integer HT_KEY_DEFERRED_ARMOR = 0
        private constant integer HT_KEY_DEFERRED_UNIT = 2

        private group activeGroup
        private group nextGroup
        private unit zoneCaster
        private player zoneOwner
        private integer tickDamage
        private integer armorLoss
    endglobals

    private function OnZoneEnum takes nothing returns boolean
        local integer countKey
        local integer h
        local unit target = GetFilterUnit()

        if UnitAlive(target) and IsUnitEnemy(target, zoneOwner) and not IsUnitWard(target) and IsUnitType(target, UNIT_TYPE_STRUCTURE) == false and GetUnitTypeId(target) != 'n0F5' then
            call GroupAddUnit(nextGroup, target)
            call UnitDamageTargetEx(zoneCaster, target, 2, tickDamage)
            if IsUnitInGroup(target, activeGroup) == false then
                set h = GetHandleId(target)
                set countKey = StringHash("acidspray_count")
                call UnitSubStateBonus(target, armorLoss, UNIT_BONUS_ARMOR)
                call UnitAddAbilityLevel1ToTimed(target, 'C014', 'D014', -1)
                call SaveInteger(ObjectHashTable, h, countKey, LoadInteger(ObjectHashTable, h, countKey) + 1)
                set target = null
                return false
            endif
            call GroupRemoveUnit(activeGroup, target)
        endif

        set target = null
        return false
    endfunction

    private function OnDeferredArmorRestore takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(ObjectHashTable, h, HT_KEY_DEFERRED_UNIT)

        if E8X(target) == false then
            if LoadInteger(ObjectHashTable, GetHandleId(target), StringHash("acidspray_count")) == 0 then
                call WHV(target, 'D014')
            endif
            call UnitAddStateBonus(target, LoadInteger(ObjectHashTable, h, HT_KEY_DEFERRED_ARMOR), UNIT_BONUS_ARMOR)
            call DisableTrigger(trig)
            call DestroyTrigger(trig)
            call FlushChildHashtable(ObjectHashTable, h)
        endif

        set target = null
        set trig = null
        return false
    endfunction

    private function OnSprayTick takes nothing returns nothing
        local unit first = null
        local timer tm = GetExpiredTimer()
        local integer h = GetHandleId(tm)
        local integer countKey = StringHash("acidspray_count")
        local integer ticks = LoadInteger(ObjectHashTable, h, HT_KEY_TICK_COUNT) + 1
        local integer targetH
        local integer refCount
        local trigger deferTrig
        local integer deferH

        set armorLoss = LoadInteger(ObjectHashTable, h, HT_KEY_ARMOR_LOSS)
        set activeGroup = LoadGroupHandle(ObjectHashTable, h, HT_KEY_ACTIVE_GROUP)

        call SaveInteger(ObjectHashTable, h, HT_KEY_TICK_COUNT, ticks)
        set zoneOwner = LoadPlayerHandle(ObjectHashTable, h, HT_KEY_PLAYER)
        set zoneCaster = LoadUnitHandle(ObjectHashTable, h, HT_KEY_CASTER)
        set nextGroup = AllocationGroup(127)
        set tickDamage = LoadInteger(ObjectHashTable, h, HT_KEY_DAMAGE)
        call GroupEnumUnitsInArea(AK, LoadReal(ObjectHashTable, h, HT_KEY_CENTER_X), LoadReal(ObjectHashTable, h, HT_KEY_CENTER_Y), 625, Condition(function OnZoneEnum))

        loop
            set first = FirstOfGroup(activeGroup)
            exitwhen first == null
            set targetH = GetHandleId(first)
            set refCount = LoadInteger(ObjectHashTable, targetH, countKey)
            if refCount == 1 then
                call WHV(first, 'D014')
            endif
            call SaveInteger(ObjectHashTable, targetH, countKey, refCount - 1)
            call UnitAddStateBonus(first, armorLoss, UNIT_BONUS_ARMOR)
            call GroupRemoveUnit(activeGroup, first)
        endloop

        call DeallocateGroup(activeGroup)
        set activeGroup = nextGroup
        set nextGroup = null
        set zoneCaster = null
        set zoneOwner = null
        call SaveGroupHandle(ObjectHashTable, h, HT_KEY_ACTIVE_GROUP, activeGroup)

        // 第 16 秒先结算最后一跳，再返还本次喷雾的减甲，不影响仍重叠的区域。
        if ticks >= 16 then
            call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, HT_KEY_FX))
            loop
                set first = FirstOfGroup(activeGroup)
                exitwhen first == null
                set targetH = GetHandleId(first)
                set refCount = LoadInteger(ObjectHashTable, targetH, countKey)
                if E8X(first) == false then
                    if refCount == 1 then
                        call WHV(first, 'D014')
                    endif
                    call UnitAddStateBonus(first, armorLoss, UNIT_BONUS_ARMOR)
                else
                    set deferTrig = CreateTrigger()
                    call TriggerRegisterTimerEvent(deferTrig, 1, true)
                    call TriggerAddCondition(deferTrig, Condition(function OnDeferredArmorRestore))
                    set deferH = GetHandleId(deferTrig)
                    call SaveInteger(ObjectHashTable, deferH, HT_KEY_DEFERRED_ARMOR, armorLoss)
                    call SaveUnitHandle(ObjectHashTable, deferH, HT_KEY_DEFERRED_UNIT, first)
                    set deferTrig = null
                endif
                call SaveInteger(ObjectHashTable, targetH, countKey, refCount - 1)
                call GroupRemoveUnit(activeGroup, first)
            endloop
            call DeallocateGroup(activeGroup)
            call DestroyTimerAndFlushHT_P(tm)
        endif

        set activeGroup = null
        set first = null
        set deferTrig = null
        set tm = null
    endfunction

    function AcidSprayOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local unit caster = GetTriggerUnit()
        local integer level = GetUnitAbilityLevel(caster, 'A0IL')
        local integer h = GetHandleId(tm)
        local real tx = GetSpellTargetX()
        local real ty = GetSpellTargetY()

        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_CASTER, caster)
        call SaveGroupHandle(ObjectHashTable, h, HT_KEY_ACTIVE_GROUP, AllocationGroup(127))
        call SaveEffectHandle(ObjectHashTable, h, HT_KEY_FX, AddSpecialEffect("effects\\Radioactivecloud_2c.mdl", tx, ty))
        call SavePlayerHandle(ObjectHashTable, h, HT_KEY_PLAYER, GetOwningPlayer(caster))
        call SaveInteger(ObjectHashTable, h, HT_KEY_TICK_COUNT, 0)
        call SaveInteger(ObjectHashTable, h, HT_KEY_DAMAGE, level * 6 + 8)
        call SaveInteger(ObjectHashTable, h, HT_KEY_ARMOR_LOSS, level + 3)
        call SaveReal(ObjectHashTable, h, HT_KEY_CENTER_X, tx)
        call SaveReal(ObjectHashTable, h, HT_KEY_CENTER_Y, ty)
        call TimerStart(tm, 1, true, function OnSprayTick)

        set tm = null
        set caster = null
    endfunction

endscope
