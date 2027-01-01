scope Tombstone

    globals
        private constant integer TOMBSTONE_ABILITY_ID = 'A15V'
        private constant integer ZOMBIE_UNIT_ID = 'n0F5'
        private constant integer DEATHLUST_BUFF_ID = 'B0AN'

        private constant integer HY_KEY_TOMBSTONE = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_WAS_VISIBLE = 265
        private constant integer HY_KEY_ACOLYTE_1 = 266
        private constant integer HY_KEY_ACOLYTE_2 = 267
        private constant integer HY_KEY_ACOLYTE_3 = 268
        private constant integer HY_KEY_ZOMBIE = 269
        private constant integer HY_KEY_INVIS_TICK_1 = 270
        private constant integer HY_KEY_INVIS_TICK_2 = 271
        private constant integer HY_KEY_INVIS_TICK_3 = 272

        private player enumOwnerPlayer = null
        private integer enumLevel = 0
        private unit array deathlustDummies
    endglobals

    private function OnZombieTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local unit zombie = LoadUnitHandle(HY, h, HY_KEY_ZOMBIE)

        if GetTriggerEventId() == EVENT_UNIT_DEATH or GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            if GetTriggerUnit() == target then
                call KillUnit(zombie)
            endif
        elseif IsGameEnd then
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call PauseUnit(zombie, true)
        elseif GetTriggerEventId() == EVENT_UNIT_ISSUED_ORDER or GetTriggerEventId() == EVENT_UNIT_ISSUED_POINT_ORDER or GetTriggerEventId() == EVENT_UNIT_ISSUED_TARGET_ORDER then
            call DisableTrigger(t)
            call IssueTargetOrderById(zombie, 851983, target)
            call EnableTrigger(t)
        elseif (GetWidgetLife(target) < 100 * enumLevel or GetWidgetLife(target) / GetUnitState(target, UNIT_STATE_MAX_LIFE) < enumLevel * .05 + .15) and GetUnitAbilityLevel(zombie, DEATHLUST_BUFF_ID) == 0 then
            call IssueTargetOrderById(deathlustDummies[GetPlayerId(GetOwningPlayer(zombie))], 852101, zombie)
        elseif IsUnitVisibleToPlayer(target, GetOwningPlayer(zombie)) == false then
            if LoadBoolean(HY, h, HY_KEY_INVIS_TICK_1) then
                if LoadBoolean(HY, h, HY_KEY_INVIS_TICK_2) then
                    if LoadBoolean(HY, h, HY_KEY_INVIS_TICK_3) then
                        call FlushChildHashtable(HY, h)
                        call DestroyTrigger(t)
                        call KillUnit(zombie)
                    else
                        call SaveBoolean(HY, h, HY_KEY_INVIS_TICK_3, true)
                    endif
                else
                    call SaveBoolean(HY, h, HY_KEY_INVIS_TICK_2, true)
                endif
            else
                call SaveBoolean(HY, h, HY_KEY_INVIS_TICK_1, true)
            endif
        else
            call SaveBoolean(HY, h, HY_KEY_INVIS_TICK_1, false)
            call SaveBoolean(HY, h, HY_KEY_INVIS_TICK_2, false)
            call SaveBoolean(HY, h, HY_KEY_INVIS_TICK_3, false)
        endif

        set t = null
        set target = null
        set zombie = null
        return false
    endfunction

    private function OnEnumSpawnZombie takes nothing returns boolean
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local unit target = GetEnumUnit()
        local unit zombie = CreateUnit(enumOwnerPlayer, ZOMBIE_UNIT_ID, GetUnitX(target), GetUnitY(target), 0)

        call IssueTargetOrderById(zombie, 851983, target)
        call TriggerRegisterDeathEvent(t, target)
        call TriggerRegisterUnitEvent(t, zombie, EVENT_UNIT_DEATH)
        call TriggerRegisterUnitEvent(t, zombie, EVENT_UNIT_ISSUED_ORDER)
        call TriggerRegisterUnitEvent(t, zombie, EVENT_UNIT_ISSUED_POINT_ORDER)
        call TriggerRegisterUnitEvent(t, zombie, EVENT_UNIT_ISSUED_TARGET_ORDER)
        call TriggerRegisterTimerEvent(t, .5, true)
        call TriggerAddCondition(t, Condition(function OnZombieTick))
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveUnitHandle(HY, h, HY_KEY_ZOMBIE, zombie)
        call SaveInteger(HY, h, HY_KEY_LEVEL, enumLevel)

        set t = null
        set target = null
        set zombie = null
        return false
    endfunction

    private function KillZombieFilter takes nothing returns boolean
        if GetUnitTypeId(GetFilterUnit()) == ZOMBIE_UNIT_ID and GetWidgetLife(GetFilterUnit()) > 1 then
            call KillUnit(GetFilterUnit())
        endif
        return false
    endfunction

    private function KillAllZombiesForPlayer takes player ownerPlayer returns nothing
        local group g = AllocationGroup(323)
        call GroupEnumUnitsOfPlayer(g, ownerPlayer, Condition(function KillZombieFilter))
        call DeallocateGroup(g)
        set g = null
    endfunction

    private function OnTombstoneTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit tombstone = LoadUnitHandle(HY, h, HY_KEY_TOMBSTONE)
        local unit acolyte1 = LoadUnitHandle(HY, h, HY_KEY_ACOLYTE_1)
        local unit acolyte2 = LoadUnitHandle(HY, h, HY_KEY_ACOLYTE_2)
        local unit acolyte3 = LoadUnitHandle(HY, h, HY_KEY_ACOLYTE_3)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local group g
        local player enemyPlayer

        if IsPlayerSentinel(GetOwningPlayer(tombstone)) then
            set enemyPlayer = ScourgePlayers[0]
        else
            set enemyPlayer = SentinelPlayers[0]
        endif
        if GetTriggerEventId() == EVENT_UNIT_DEATH then
            if LoadBoolean(HY, h, HY_KEY_WAS_VISIBLE) then
                call CreateFogModifierTimedForPlayer(enemyPlayer, .4, GetUnitX(tombstone), GetUnitY(tombstone), 600)
            endif
            call DestroyEffect(AddSpecialEffect("Objects\\Spawnmodels\\Undead\\UDeathMedium\\UDeath.mdl", GetUnitX(tombstone), GetUnitY(tombstone)))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(t)
            call S9V(tombstone, 2)
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Undead\\Darksummoning\\DarkSummonTarget.mdl", GetUnitX(acolyte1), GetUnitY(acolyte1)))
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Undead\\Darksummoning\\DarkSummonTarget.mdl", GetUnitX(acolyte2), GetUnitY(acolyte2)))
            call DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Undead\\Darksummoning\\DarkSummonTarget.mdl", GetUnitX(acolyte3), GetUnitY(acolyte3)))
            call RemoveUnit(acolyte1)
            call RemoveUnit(acolyte2)
            call RemoveUnit(acolyte3)
            call KillAllZombiesForPlayer(GetOwningPlayer(tombstone))
        else
            if IsUnitVisibleToPlayer(tombstone, enemyPlayer) then
                call SaveBoolean(HY, h, HY_KEY_WAS_VISIBLE, true)
            endif
            set g = AllocationGroup(324)
            set TempUnit = tombstone
            set enumOwnerPlayer = GetOwningPlayer(tombstone)
            set enumLevel = level
            call GroupEnumUnitsInArea(g, GetUnitX(tombstone), GetUnitY(tombstone), 400 + 200 * level, Condition(function DGX))
            if IsGameEnd == false then
                call ForGroup(g, function OnEnumSpawnZombie)
            endif
            call DeallocateGroup(g)
            set g = null
        endif

        set t = null
        set tombstone = null
        set acolyte1 = null
        set acolyte2 = null
        set acolyte3 = null
        set enemyPlayer = null
        return false
    endfunction

    private function OnTombstoneDamaged takes nothing returns boolean
        local integer h = GetHandleId(GetTriggeringTrigger())

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call RemoveSavedBoolean(HY, h, 0)
            call DestroyTrigger(GetTriggeringTrigger())
        elseif IsUnitIdType(GetUnitTypeId(GetEventDamageSource()), UNIT_TYPE_HERO) == false or GetUnitAbilityLevel(GetEventDamageSource(), 'A1W4') > 0 then
            if GetUnitTypeId(GetEventDamageSource()) == 'n01G' or GetUnitAbilityLevel(GetEventDamageSource(), 'A1W4') > 0 then
                if LoadBoolean(HY, h, 0) == false then
                    call SaveBoolean(HY, h, 0, true)
                    call UnitDamageTargetEx(GetEventDamageSource(), GetTriggerUnit(), 10, 1)
                    call SaveBoolean(HY, h, 0, false)
                endif
            else
                call SetUnitToReduceDamage(GetTriggerUnit(), .5)
            endif
        endif
        return false
    endfunction

    function TombstoneOnSpellEffect takes nothing returns nothing
        local real x = GetSpellTargetX()
        local real y = GetSpellTargetY()
        local unit caster = GetTriggerUnit()
        local unit tombstone
        local real dx
        local real dy
        local real facing
        local unit acolyte1
        local unit acolyte2
        local unit acolyte3
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local integer level = GetUnitAbilityLevel(caster, TOMBSTONE_ABILITY_ID)
        local integer pid
        local string animWork
        local string animGold
        local integer i = 1
        local integer synergyLevel = GetUnitAbilityLevel(PlayerHeroes[GetPlayerId(GetOwningPlayer(caster))], 'A0A8')

        if level == 1 then
            set tombstone = CreateUnit(GetOwningPlayer(caster), 'n0FJ', x, y, 0)
        elseif level == 2 then
            set tombstone = CreateUnit(GetOwningPlayer(caster), 'n0FI', x, y, 0)
        elseif level == 3 then
            set tombstone = CreateUnit(GetOwningPlayer(caster), 'n0F6', x, y, 0)
        else
            set tombstone = CreateUnit(GetOwningPlayer(caster), 'n0FH', x, y, 0)
        endif
        call SetUnitAnimation(tombstone, "birth")
        if synergyLevel > 0 then
            call UnitAddPermanentAbility(tombstone, 'A1AC')
        endif
        call PlaySoundAtPosition(snd_Tombstone, x, y)
        set pid = GetPlayerId(GetOwningPlayer(tombstone))
        if deathlustDummies[pid] == null then
            set deathlustDummies[pid] = CreateUnit(GetOwningPlayer(tombstone), 'e01V', x, y, 0)
            call UnitAddPermanentAbility(deathlustDummies[pid], 'A176')
        endif
        call SetUnitPosition(tombstone, CoordinateX50(x), CoordinateY50(y))
        call UnitApplyTimedLife(tombstone, 'BTLF', 10 + 5 * level)
        call KillTreeByCircle(x, y, 300)

        set dx = x + 200 * Cos(0 * bj_DEGTORAD)
        set dy = y + 200 * Sin(0 * bj_DEGTORAD)
        set facing = AngleBetweenXY(dx, dy, x, y)
        set acolyte1 = CreateUnit(GetOwningPlayer(tombstone), 'h07H', dx, dy, facing)
        set animGold = "Stand Work Gold"
        call SetUnitAnimation(acolyte1, animGold)

        set dx = x + 200 * Cos(120 * bj_DEGTORAD)
        set dy = y + 200 * Sin(120 * bj_DEGTORAD)
        set facing = AngleBetweenXY(dx, dy, x, y)
        set acolyte2 = CreateUnit(GetOwningPlayer(tombstone), 'h07H', dx, dy, facing)
        call SetUnitAnimation(acolyte2, animGold)

        set dx = x + 200 * Cos(240 * bj_DEGTORAD)
        set dy = y + 200 * Sin(240 * bj_DEGTORAD)
        set facing = AngleBetweenXY(dx, dy, x, y)
        set acolyte3 = CreateUnit(GetOwningPlayer(tombstone), 'h07H', dx, dy, facing)
        call SetUnitAnimation(acolyte3, animGold)

        set animWork = "Stand Work"
        call SetUnitAnimation(tombstone, animWork)
        set i = 1
        loop
            call QueueUnitAnimation(acolyte1, animGold)
            call QueueUnitAnimation(acolyte2, animGold)
            call QueueUnitAnimation(acolyte3, animGold)
            call QueueUnitAnimation(tombstone, animWork)
            set i = i + 1
        exitwhen i > 17
        endloop

        call TriggerRegisterUnitEvent(t, tombstone, EVENT_UNIT_DEATH)
        if synergyLevel > 0 then
            call TriggerRegisterTimerEvent(t, 3.1 - 0.4 * synergyLevel, true)
        else
            call TriggerRegisterTimerEvent(t, 3, true)
        endif
        call TriggerAddCondition(t, Condition(function OnTombstoneTick))
        call SaveUnitHandle(HY, h, HY_KEY_TOMBSTONE, tombstone)
        call SaveUnitHandle(HY, h, HY_KEY_ACOLYTE_1, acolyte1)
        call SaveUnitHandle(HY, h, HY_KEY_ACOLYTE_2, acolyte2)
        call SaveUnitHandle(HY, h, HY_KEY_ACOLYTE_3, acolyte3)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveBoolean(HY, h, HY_KEY_WAS_VISIBLE, false)
        call TriggerEvaluate(t)

        set t = CreateTrigger()
        call TriggerRegisterUnitEvent(t, tombstone, EVENT_UNIT_DAMAGED)
        call TriggerRegisterDeathEvent(t, tombstone)
        call TriggerAddCondition(t, Condition(function OnTombstoneDamaged))

        set caster = null
        set tombstone = null
        set acolyte1 = null
        set acolyte2 = null
        set acolyte3 = null
        set t = null
    endfunction

    private function HandleZombieHit takes nothing returns nothing
        if IsUnitType(DESource, UNIT_TYPE_HERO) or IsUnitType(DESource, UNIT_TYPE_STRUCTURE) or GetUnitAbilityLevel(DETarget, 'AZ00') == 1 then
            call KillUnit(DETarget)
        else
            call UnitAddAbility(DETarget, 'AZ00')
        endif
    endfunction

    function TombstoneZombieOnAttack takes nothing returns nothing
        if GetUnitTypeId(DETarget) == ZOMBIE_UNIT_ID then
            call HandleZombieHit()
        endif
    endfunction

    function TombstoneOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("TombstoneZombieOnAttack", 0)
    endfunction

endscope
