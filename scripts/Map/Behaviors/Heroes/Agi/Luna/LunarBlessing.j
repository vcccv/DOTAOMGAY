scope LunarBlessing

    globals
        private constant integer LUNAR_BLESSING_ABILITY_ID = 'A062'
        private constant integer BUFF_ABILITY_ID = 'C032'
        private constant integer BUFF_ID = 'D032'
        private constant integer NIGHT_VISION_TECH_ID = 'R00I'

        private constant integer HT_KEY_OWNER = 0
        private constant integer HT_KEY_BONUS = 0
        private constant integer HT_KEY_GROUP = 1
    endglobals

    private function OnEnumAllyHero takes nothing returns boolean
        local integer countKey
        local integer h
        local unit ally = GetFilterUnit()

        if IsUnitType(ally, UNIT_TYPE_HERO) and IsUnitAlly(ally, Temp__Player) and UnitAlive(ally) then
            call GroupAddUnit(BK, ally)
            if IsUnitInGroup(ally, IK) == false then
                set h = GetHandleId(ally)
                set countKey = StringHash("lunar_count")
                call UnitAddAbilityLevel1ToTimed(ally, BUFF_ABILITY_ID, BUFF_ID, -1)
                call UnitAddStateBonus(ally, XK[1], UNIT_BONUS_ATTACK_DAMAGE)
                call SaveInteger(ObjectHashTable, h, countKey, LoadInteger(ObjectHashTable, h, countKey) + 1)
                set ally = null
                return false
            endif
            call GroupRemoveUnit(IK, ally)
            if LoadBoolean(ObjectHashTable, 99999, 99998) then
                call UnitAddStateBonus(ally, XK[1], UNIT_BONUS_ATTACK_DAMAGE)
                call UnitSubStateBonus(ally, XK[0], UNIT_BONUS_ATTACK_DAMAGE)
            endif
        endif

        set ally = null
        return false
    endfunction

    private function OnAuraTick takes nothing returns nothing
        local timer t = GetExpiredTimer()
        local integer countKey = StringHash("lunar_count")
        local integer h = GetHandleId(t)
        local unit owner = LoadUnitHandle(ObjectHashTable, h, HT_KEY_OWNER)
        local unit first

        set IK = LoadGroupHandle(ObjectHashTable, h, HT_KEY_GROUP)
        set XK[0] = LoadInteger(ObjectHashTable, h, HT_KEY_BONUS)
        if IsUnitDeath(owner) then
            set first = FirstOfGroup(IK)
            if first != null then
                loop
                    set h = GetHandleId(first)
                    call SaveInteger(ObjectHashTable, h, countKey, LoadInteger(ObjectHashTable, h, countKey) - 1)
                    if LoadInteger(ObjectHashTable, h, countKey) == 0 then
                        call WHV(first, BUFF_ID)
                    endif
                    call UnitSubStateBonus(first, XK[0], UNIT_BONUS_ATTACK_DAMAGE)
                    call GroupRemoveUnit(IK, first)
                    set first = FirstOfGroup(IK)
                exitwhen first == null
                endloop
            endif
            set owner = null
            set first = null
            set t = null
            return
        endif

        set XK[1] = GetUnitAbilityLevel(owner, LUNAR_BLESSING_ABILITY_ID) * 8 + 6
        set Temp__Player = GetOwningPlayer(owner)
        if XK[0] != XK[1] then
            call SaveBoolean(ObjectHashTable, 99999, 99998, true)
            call SaveInteger(ObjectHashTable, h, HT_KEY_BONUS, XK[1])
        else
            call SaveBoolean(ObjectHashTable, 99999, 99998, false)
        endif
        call GroupEnumUnitsInArea(AK, GetWidgetX(owner), GetWidgetY(owner), 900, Condition(function OnEnumAllyHero))
        loop
            set first = FirstOfGroup(IK)
        exitwhen first == null
            set h = GetHandleId(first)
            call SaveInteger(ObjectHashTable, h, countKey, LoadInteger(ObjectHashTable, h, countKey) - 1)
            if LoadInteger(ObjectHashTable, h, countKey) == 0 then
                call WHV(first, BUFF_ID)
            endif
            call UnitSubStateBonus(first, XK[0], UNIT_BONUS_ATTACK_DAMAGE)
            call GroupRemoveUnit(IK, first)
        endloop
        loop
            set first = FirstOfGroup(BK)
        exitwhen first == null
            call GroupRemoveUnit(BK, first)
            call GroupAddUnit(IK, first)
        endloop

        set owner = null
        set first = null
        set t = null
    endfunction

    function LunarBlessingOnLearn takes nothing returns nothing
        local timer t = CreateTimer()
        local unit owner = GetTriggerUnit()
        local unit first
        local integer h = GetHandleId(t)

        call SaveBoolean(ObjectHashTable, 99999, 99998, true)
        set IK = CreateGroup()
        set Temp__Player = GetOwningPlayer(owner)
        set XK[0] = 0
        set XK[1] = GetUnitAbilityLevel(owner, LUNAR_BLESSING_ABILITY_ID) * 8 + 6
        call SaveUnitHandle(ObjectHashTable, h, HT_KEY_OWNER, owner)
        call SaveGroupHandle(ObjectHashTable, h, HT_KEY_GROUP, IK)
        call SaveInteger(ObjectHashTable, h, HT_KEY_BONUS, XK[1])
        call GroupEnumUnitsInArea(AK, GetWidgetX(owner), GetWidgetY(owner), 900, Condition(function OnEnumAllyHero))
        loop
            set first = FirstOfGroup(BK)
        exitwhen first == null
            call GroupRemoveUnit(BK, first)
            call GroupAddUnit(IK, first)
        endloop
        call SetPlayerTechResearched(Temp__Player, NIGHT_VISION_TECH_ID, 1)
        call TimerStart(t, .25, true, function OnAuraTick)

        set owner = null
        set first = null
        set t = null
    endfunction

endscope
