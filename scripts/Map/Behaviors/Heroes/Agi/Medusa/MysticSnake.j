scope MysticSnake

    globals
        private constant integer MYSTIC_SNAKE_ABILITY_ID = 'A0G2'
        private constant integer SNAKE_MISSILE_UNIT_ID = 'h090'
        private constant integer STONE_GAZE_PURE_ABILITY_ID = 'A2S5'

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_LEVEL = 5
        private constant integer HY_KEY_MISSILE = 19
        private constant integer HY_KEY_TARGET = 30
        private constant integer HY_KEY_RESERVED = 34
        private constant integer HY_KEY_HIT_GROUP = 187
        private constant integer HY_KEY_STOLEN_MANA = 222
        private constant integer HY_KEY_MANA_JUMPS = 223
        private constant integer HY_KEY_HIT_JUMPS = 224

        private unit enumBestTarget = null
        private unit enumCurrentTarget = null
        private unit enumCaster = null
        private group enumHitGroup = null
        private real enumBestDist = 0.
    endglobals

    private function FindNextBounceFilter takes nothing returns boolean
        local unit candidate = GetFilterUnit()
        local real dist

        if IsUnitType(candidate, UNIT_TYPE_STRUCTURE) == false and IsUnitDeath(candidate) == false and not IsUnitWard(candidate) and IsUnitAlly(candidate, GetOwningPlayer(enumCurrentTarget)) and IsUnitInGroup(candidate, enumHitGroup) == false and IsUnitVisibleToPlayer(candidate, GetOwningPlayer(enumCaster)) then
            set dist = GetDistanceBetween(GetUnitX(candidate), GetUnitY(candidate), GetUnitX(enumCurrentTarget), GetUnitY(enumCurrentTarget))
            if dist < enumBestDist then
                set enumBestTarget = candidate
                set enumBestDist = dist
            endif
        endif

        set candidate = null
        return false
    endfunction

    private function OnSnakeTick takes nothing returns boolean
        local trigger t = GetTriggeringTrigger()
        local integer h = GetHandleId(t)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit missile = LoadUnitHandle(HY, h, HY_KEY_MISSILE)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local real stolenMana = LoadReal(HY, h, HY_KEY_STOLEN_MANA)
        local real manaJumps = LoadReal(HY, h, HY_KEY_MANA_JUMPS)
        local real hitJumps = LoadReal(HY, h, HY_KEY_HIT_JUMPS)
        local real drainedMana
        local group g
        local real angle
        local real x
        local real y
        local boolean blocked = false

        set angle = Atan2(GetUnitY(target) - GetUnitY(missile), GetUnitX(target) - GetUnitX(missile))
        if caster == target then
            set x = GetUnitX(missile) + 25 * Cos(angle)
            set y = GetUnitY(missile) + 25 * Sin(angle)
        else
            set x = GetUnitX(missile) + 24 * Cos(angle)
            set y = GetUnitY(missile) + 24 * Sin(angle)
        endif
        call SetUnitX(missile, x)
        call SetUnitY(missile, y)

        if GetDistanceBetween(x, y, GetUnitX(target), GetUnitY(target)) < 60 then
            call SetUnitX(missile, GetUnitX(target))
            call SetUnitY(missile, GetUnitY(target))
            if caster == target then
                call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) + stolenMana)
                call KillUnit(missile)
                call DeallocateGroup(hitGroup)
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(t)
            else
                if IsUnitVisibleToPlayer(target, GetOwningPlayer(missile)) then
                    set blocked = UnitHasSpellShield(target)
                    if blocked == false then
                        if GetUnitAbilityLevel(target, STONE_GAZE_PURE_ABILITY_ID) > 0 then
                            call UnitDamageTargetEx(caster, target, 3, (.35 * hitJumps + 1.) * (40 + 40 * level))
                        else
                            call UnitDamageTargetEx(caster, target, 1, (.35 * hitJumps + 1.) * (40 + 40 * level))
                        endif
                        set hitJumps = hitJumps + 1
                        if GetUnitState(target, UNIT_STATE_MANA) > 0 then
                            set drainedMana = RMinBJ(GetUnitState(target, UNIT_STATE_MANA), (.35 * manaJumps + 1.) * (5 + 15 * level))
                            call SetUnitState(target, UNIT_STATE_MANA, GetUnitState(target, UNIT_STATE_MANA) - drainedMana)
                            call PlaySoundAtPosition(snd_MysticSnakeManaDrain, GetUnitX(target), GetUnitY(target))
                            set stolenMana = stolenMana + drainedMana
                            set manaJumps = manaJumps + 1
                        endif
                    else
                        call UnitRemoveSpellShield(target)
                    endif
                endif
                call SaveReal(HY, h, HY_KEY_STOLEN_MANA, stolenMana * 1.)
                call SaveReal(HY, h, HY_KEY_HIT_JUMPS, hitJumps * 1.)
                call SaveReal(HY, h, HY_KEY_MANA_JUMPS, manaJumps * 1.)
                set g = AllocationGroup(360)
                set enumBestTarget = null
                set enumCurrentTarget = target
                set enumHitGroup = hitGroup
                set enumBestDist = 99999
                set enumCaster = caster
                call GroupEnumUnitsInArea(g, GetUnitX(target), GetUnitY(target), 500, Condition(function FindNextBounceFilter))
                call DeallocateGroup(g)
                if enumBestTarget == null or hitJumps == 2 + level or blocked then
                    call SaveUnitHandle(HY, h, HY_KEY_TARGET, caster)
                else
                    call SaveUnitHandle(HY, h, HY_KEY_TARGET, enumBestTarget)
                    call GroupAddUnit(hitGroup, enumBestTarget)
                endif
                set enumBestTarget = null
                set enumCurrentTarget = null
                set enumHitGroup = null
                set enumCaster = null
            endif
        endif

        set t = null
        set caster = null
        set target = null
        set missile = null
        set g = null
        set hitGroup = null
        return false
    endfunction

    private function LaunchMysticSnake takes unit caster, unit target, integer level returns nothing
        local trigger t = CreateTrigger()
        local integer h = GetHandleId(t)
        local group hitGroup = AllocationGroup(361)
        local unit missile = CreateUnit(GetOwningPlayer(caster), SNAKE_MISSILE_UNIT_ID, GetUnitX(caster), GetUnitY(caster), GetUnitFacing(caster))

        call PlaySoundAtPosition(snd_MysticSnakeCast, GetUnitX(caster), GetUnitY(caster))
        call TriggerRegisterTimerEvent(t, .03, true)
        call TriggerAddCondition(t, Condition(function OnSnakeTick))
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, hitGroup)
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_MISSILE, missile)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_RESERVED, 0)
        call SaveReal(HY, h, HY_KEY_STOLEN_MANA, .0)
        call SaveReal(HY, h, HY_KEY_HIT_JUMPS, .0)
        call SaveReal(HY, h, HY_KEY_MANA_JUMPS, .0)
        call GroupAddUnit(hitGroup, target)

        set missile = null
        set hitGroup = null
        set t = null
    endfunction

    function MysticSnakeOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local unit target = GetSpellTargetUnit()
        local integer level = GetUnitAbilityLevel(caster, MYSTIC_SNAKE_ABILITY_ID)

        if IsUnitDummy(caster) and HaveSavedHandle(HY, GetHandleId(caster), 0) then
            set caster = LoadUnitHandle(HY, GetHandleId(caster), 0)
        endif
        if UnitHasSpellShield(target) == false then
            call LaunchMysticSnake(caster, target, level)
        endif

        set caster = null
        set target = null
    endfunction

endscope
