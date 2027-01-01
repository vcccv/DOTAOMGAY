scope MagneticField

    globals
        private constant integer HT_KEY_OWNER_PLAYER = 0
        private constant integer HT_KEY_GROUP = 1
        private constant integer HT_KEY_FX = 2
        private constant integer HT_KEY_REMAINING_TICKS = 0
        private constant integer HT_KEY_HERO_AS = 1
        private constant integer HT_KEY_CENTER_X = 0
        private constant integer HT_KEY_CENTER_Y = 1

        private integer enumHeroAS
        private integer enumStructAS
    endglobals

    private function OnEnumApplyFilter takes nothing returns boolean
        local integer fieldKey
        local integer h
        local unit ally = GetFilterUnit()
        if IsUnitAlly(ally, Temp__Player) and (IsUnitType(ally, UNIT_TYPE_HERO) or IsUnitType(ally, UNIT_TYPE_STRUCTURE)) and not IsUnitWard(ally) and UnitAlive(ally) then
            call GroupAddUnit(BK, ally)
            if IsUnitInGroup(ally, IK) == false then
                set h = GetHandleId(ally)
                set fieldKey = StringHash("field_count")
                call UnitAddAbilityLevel1ToTimed(ally, 'C028', 'D028', -1)
                if IsUnitType(ally, UNIT_TYPE_HERO) then
                    call UnitAddStateBonus(ally, enumHeroAS, UNIT_BONUS_ATTACK_SPEED)
                else
                    call UnitAddStateBonus(ally, enumStructAS, UNIT_BONUS_ATTACK_SPEED)
                endif
                call SaveInteger(ObjectHashTable, h, fieldKey, LoadInteger(ObjectHashTable, h, fieldKey) + 1)
                call UnitAddAbility(ally, 'A515')
                call UnitMakeAbilityPermanent(ally, true, 'A515')
                call UnitMakeAbilityPermanent(ally, true, 'ACes')
                set ally = null
                return false
            endif
            call GroupRemoveUnit(IK, ally)
        endif
        set ally = null
        return false
    endfunction

    private function OnTick takes nothing returns nothing
        local unit ally = null
        local timer tm = GetExpiredTimer()
        local integer fieldKey = StringHash("field_count")
        local integer h = GetHandleId(tm)
        local integer remaining = LoadInteger(ObjectHashTable, h, HT_KEY_REMAINING_TICKS)
        local integer heroAS = LoadInteger(ObjectHashTable, h, HT_KEY_HERO_AS)
        set IK = LoadGroupHandle(ObjectHashTable, h, HT_KEY_GROUP)
        if remaining == 0 then
            call DestroyEffect(LoadEffectHandle(ObjectHashTable, h, HT_KEY_FX))
            loop
                set ally = FirstOfGroup(IK)
            exitwhen ally == null
                set h = GetHandleId(ally)
                set remaining = LoadInteger(ObjectHashTable, h, fieldKey)
                if remaining == 1 then
                    call UnitRemoveAbility(ally, 'A515')
                    call WHV(ally, 'D028')
                endif
                call SaveInteger(ObjectHashTable, h, fieldKey, remaining - 1)
                if IsUnitType(ally, UNIT_TYPE_HERO) then
                    call UnitSubStateBonus(ally, heroAS, UNIT_BONUS_ATTACK_SPEED)
                else
                    call UnitSubStateBonus(ally, heroAS / 2, UNIT_BONUS_ATTACK_SPEED)
                endif
                call GroupRemoveUnit(IK, ally)
            endloop
            call DeallocateGroup(IK)
            call DestroyTimerAndFlushHT_P(tm)
            set tm = null
            return
        endif
        call SaveInteger(ObjectHashTable, h, HT_KEY_REMAINING_TICKS, remaining - 1)
        set Temp__Player = LoadPlayerHandle(ObjectHashTable, h, HT_KEY_OWNER_PLAYER)
        set enumHeroAS = heroAS
        set enumStructAS = heroAS / 2
        call GroupEnumUnitsInArea(AK, LoadReal(ObjectHashTable, h, HT_KEY_CENTER_X), LoadReal(ObjectHashTable, h, HT_KEY_CENTER_Y), 275, Condition(function OnEnumApplyFilter))
        loop
            set ally = FirstOfGroup(IK)
        exitwhen ally == null
            set h = GetHandleId(ally)
            set remaining = LoadInteger(ObjectHashTable, h, fieldKey)
            if remaining == 1 then
                call UnitRemoveAbility(ally, 'A515')
                call WHV(ally, 'D028')
            endif
            call SaveInteger(ObjectHashTable, h, fieldKey, remaining - 1)
            if IsUnitType(ally, UNIT_TYPE_HERO) then
                call UnitSubStateBonus(ally, heroAS, UNIT_BONUS_ATTACK_SPEED)
            else
                call UnitSubStateBonus(ally, heroAS / 2, UNIT_BONUS_ATTACK_SPEED)
            endif
            call GroupRemoveUnit(IK, ally)
        endloop
        loop
            set ally = FirstOfGroup(BK)
        exitwhen ally == null
            call GroupRemoveUnit(BK, ally)
            call GroupAddUnit(IK, ally)
        endloop
        set ally = null
        set tm = null
    endfunction

    function MagneticFieldOnSpellEffect takes nothing returns nothing
        local timer tm = CreateTimer()
        local unit caster = GetTriggerUnit()
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local integer h = GetHandleId(tm)
        local integer abilLevel = GetUnitAbilityLevel(caster, 'A2LM')
        call SavePlayerHandle(ObjectHashTable, h, HT_KEY_OWNER_PLAYER, GetOwningPlayer(caster))
        call SaveGroupHandle(ObjectHashTable, h, HT_KEY_GROUP, AllocationGroup(483))
        call SaveEffectHandle(ObjectHashTable, h, HT_KEY_FX, AddSpecialEffect("war3mapImported\\MagneticField04.mdl", x, y))
        call SaveInteger(ObjectHashTable, h, HT_KEY_REMAINING_TICKS, 30 + 5 * abilLevel)
        call SaveInteger(ObjectHashTable, h, HT_KEY_HERO_AS, 40 + 10 * abilLevel)
        call SaveReal(ObjectHashTable, h, HT_KEY_CENTER_X, x)
        call SaveReal(ObjectHashTable, h, HT_KEY_CENTER_Y, y)
        call TimerStart(tm, .1, true, function OnTick)
        call EnableAttackEffectByTime(0, 6)
        set tm = null
        set caster = null
    endfunction

endscope
