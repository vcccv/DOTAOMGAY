scope WalrusPunch

    //***************************************************************************
    //*
    //*  海象挥击 / 海象飞踢
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_WALRUS_PUNCH = GetHeroSKillIndexBySlot(HERO_INDEX_TUSKARR, 4)
        constant integer WALRUS_KICK_ABILITY_ID = 'A3DF'

        private constant key WALRUS_PUNCH_KEY

        private constant integer HY_KEY_LEVEL = 0
        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_TARGET = 17
        private constant integer HY_KEY_WEAPON_FX = 32
        private constant integer HY_KEY_FROST_FX = 175

        private constant integer HY_KEY_KICK_STEP = 0
        private constant integer HY_KEY_KICK_ANGLE = 1
        private constant integer HY_KEY_KICK_DEST_X = 6
        private constant integer HY_KEY_KICK_DEST_Y = 7
        private constant integer HY_KEY_KICK_CUR_X = 23
        private constant integer HY_KEY_KICK_CUR_Y = 24
        private constant integer HY_KEY_KICK_TICK = 34
    endglobals

    private function OnKnockupTick takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer tick = GetTriggerEvalCount(trig)

        if tick < 50 then
            if IsUnitModelFlying(target) == false then
                call SetUnitFlyHeight(target, 700 * tick / 50, 0)
            endif
        elseif tick < 100 then
            if IsUnitModelFlying(target) == false then
                call SetUnitFlyHeight(target, 700 - 700 * (tick - 50) / 50, 0)
            endif
        else
            if IsUnitModelFlying(target) == false then
                call SetUnitFlyHeight(target, GetUnitDefaultFlyHeight(target), 0)
            endif
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FROST_FX))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
            call CNX(target, 'A204', 1, 1 + level, 'B0DY')
            call SetPlayerAbilityAvailableEx(GetOwningPlayer(target), 'A204', false)
        endif

        set trig = null
        set target = null
        return false
    endfunction

    private function ApplyPunchEffect takes unit attacker, unit target, integer level returns nothing
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call CommonTextTag("WALRUS PUNCH !!", 3.5, attacker, .03, 255, 0, 0, 255)
        call PlaySoundAtPosition(snd_WalrusPunch, GetUnitX(target), GetUnitY(target))
        call CommonUnitAddStun(target, 1., false)
        if IsUnitModelFlying(target) == false then
            call UnitAddPermanentAbility(target, 'Amrf')
            call UnitRemoveAbility(target, 'Amrf')
        endif
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\FrostBolt\\FrostBoltMissile.mdl", target, "overhead"))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\FrostBolt\\FrostBoltMissile.mdl", target, "head"))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\FrostBolt\\FrostBoltMissile.mdl", target, "left,hand"))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\FrostBolt\\FrostBoltMissile.mdl", target, "right,hand"))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\FrostBolt\\FrostBoltMissile.mdl", target, "chest"))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Other\\FrostBolt\\FrostBoltMissile.mdl", target, "origin"))

        call TriggerRegisterTimerEvent(trig, .01, true)
        call TriggerAddCondition(trig, Condition(function OnKnockupTick))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, attacker)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveEffectHandle(HY, h, HY_KEY_FROST_FX, AddSpecialEffectTarget("Abilities\\Spells\\Undead\\FreezingBreath\\FreezingBreathMissile.mdl", target, "chest"))
        set trig = null
    endfunction

    private function OnBuffExpiredOrHit takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local effect fx = LoadEffectHandle(HY, h, HY_KEY_WEAPON_FX)

        if GetTriggerEventId() != EVENT_GAME_TIMER_EXPIRED and target != null then
            call ApplyPunchEffect(caster, target, LoadInteger(HY, h, HY_KEY_LEVEL))
        endif

        call Table[GetHandleId(caster)].trigger.remove(WALRUS_PUNCH_KEY)
        call DestroyEffect(fx)
        call UnitRemoveAbility(caster, 'A1UH')
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)

        set trig = null
        set caster = null
        set target = null
        set fx = null
        return false
    endfunction

    function WalrusPunchOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)

        call TriggerRegisterTimerEvent(trig, 10, false)
        call TriggerAddCondition(trig, Condition(function OnBuffExpiredOrHit))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, null)
        call SaveEffectHandle(HY, h, HY_KEY_WEAPON_FX, AddSpecialEffectTarget("war3mapImported\\WalrusPunchWeaponFX.mdx", caster, GetHeroWeaponAttachPointName(caster)))
        call UnitAddPermanentAbility(caster, 'A1UH')
        call SaveInteger(HY, h, HY_KEY_LEVEL, GetUnitAbilityLevel(caster, GetSpellAbilityId()))

        set Table[GetHandleId(caster)].trigger[WALRUS_PUNCH_KEY] = trig

        if not Mode__BalanceOff and GetUnitAbilityLevel(caster, 'A0DL') > 0 then
            call SetUnitAbilityLevel(caster, 'A1UL', 2)
        endif
        call UnitMakeAbilityPermanent(caster, true, 'A1UL')

        set trig = null
        set caster = null
    endfunction

    function WalrusPunchOnLaunch takes nothing returns nothing
        local trigger trig

        if GetUnitAbilityLevel(DESource, 'A1UL') > 0 and MHAbility_IsFlag(DESource, 'A1UL', 0x200) then
            set trig = Table[GetHandleId(DESource)].trigger[WALRUS_PUNCH_KEY]
            if trig != null then
                call SaveUnitHandle(HY, GetHandleId(trig), HY_KEY_TARGET, DETarget)
                call CXX(DESource, 'A1UH', GetUnitAbilityLevel(DESource, 'A1UH'), .1)
                set trig = null
            endif
        endif
    endfunction

    function WalrusPunchOnDamaged takes nothing returns nothing
        local trigger trig

        if Table[GetHandleId(DESource)].trigger.has(WALRUS_PUNCH_KEY) then
            set trig = Table[GetHandleId(DESource)].trigger[WALRUS_PUNCH_KEY]
            if LoadUnitHandle(HY, GetHandleId(trig), HY_KEY_TARGET) == DETarget then
                call TriggerEvaluate(trig)
            endif
            set trig = null
        endif
    endfunction

    function WalrusPunchOnInitializer takes nothing returns nothing
        call RegisterUnitAttackFunc("WalrusPunchOnLaunch", -3)
        call RegisterUnitAttackFunc("WalrusPunchOnDamaged", 3)
    endfunction

    function WalrusPunchOnGetScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        if not UnitAddPermanentAbility(owner, WALRUS_KICK_ABILITY_ID) then
            call UnitEnableAbility(owner, WALRUS_KICK_ABILITY_ID, true)
        endif
        set owner = null
    endfunction

    function WalrusPunchOnLostScepterUpgrade takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        call UnitDisableAbility(owner, WALRUS_KICK_ABILITY_ID, true)
        set owner = null
    endfunction

    private function OnKickSlideUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit target = LoadUnitHandle(HY, h, HY_KEY_TARGET)
        local real destX = LoadReal(HY, h, HY_KEY_KICK_DEST_X)
        local real destY = LoadReal(HY, h, HY_KEY_KICK_DEST_Y)
        local real angle = LoadReal(HY, h, HY_KEY_KICK_ANGLE)
        local real curX = LoadReal(HY, h, HY_KEY_KICK_CUR_X)
        local real curY = LoadReal(HY, h, HY_KEY_KICK_CUR_Y)
        local real stepDist = LoadReal(HY, h, HY_KEY_KICK_STEP)
        local real nx = curX + stepDist * Cos(angle)
        local real ny = curY + stepDist * Sin(angle)
        local boolean finished = false

        if GetDistanceBetween(nx, ny, destX, destY) < (5 + stepDist) then
            set nx = destX
            set ny = destY
            set finished = true
        endif
        set nx = CoordinateX50(nx)
        set ny = CoordinateY50(ny)

        if GetTriggerEventId() == EVENT_WIDGET_DEATH or GetUnitAbilityLevel(target, 'B08V') > 0 or GetTriggerEvalCount(trig) > 200 then
            set finished = true
        else
            call SetUnitPosition(target, nx, ny)
            call SetUnitX(target, nx)
            call SetUnitY(target, ny)
            call KillTreeByCircle(nx, ny, 120)
            call SaveReal(HY, h, HY_KEY_KICK_CUR_X, nx * 1.)
            call SaveReal(HY, h, HY_KEY_KICK_CUR_Y, ny * 1.)
        endif

        if finished then
            call SetUnitPathing(target, true)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        endif

        set target = null
        set trig = null
        return false
    endfunction

    private function ApplyKick takes nothing returns nothing
        local unit target = GetSpellTargetUnit()
        local unit caster = GetTriggerUnit()
        local trigger trig = CreateTrigger()
        local integer h = GetHandleId(trig)
        local real angle = AngleBetweenUnit(caster, target) * bj_DEGTORAD
        local real destX = GetUnitX(caster)
        local real destY = GetUnitY(caster)
        local integer i = -1
        local boolean foundSpot = false
        local real knockDist = 900

        loop
            exitwhen foundSpot or i == 23
            set i = i + 1
            set destX = CoordinateX50(GetUnitX(target) + (knockDist - i * 25) * Cos(angle))
            set destY = CoordinateY50(GetUnitY(target) + (knockDist - i * 25) * Sin(angle))
            if IsPointInRegion(TerrainCliffRegion, destX * 1., destY * 1.) == false then
                set foundSpot = true
            endif
        endloop

        call SetUnitPathing(target, false)
        call TriggerRegisterTimerEvent(trig, .03, true)
        call TriggerRegisterDeathEvent(trig, target)
        call TriggerAddCondition(trig, Condition(function OnKickSlideUpdate))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_TARGET, target)
        call SaveReal(HY, h, HY_KEY_KICK_DEST_X, destX * 1.)
        call SaveReal(HY, h, HY_KEY_KICK_DEST_Y, destY * 1.)
        call SaveReal(HY, h, HY_KEY_KICK_CUR_X, GetUnitX(target) * 1.)
        call SaveReal(HY, h, HY_KEY_KICK_CUR_Y, GetUnitY(target) * 1.)
        call SaveInteger(HY, h, HY_KEY_KICK_TICK, 0)
        call SaveReal(HY, h, HY_KEY_KICK_STEP, 900 * .03)
        call SaveReal(HY, h, HY_KEY_KICK_ANGLE, angle)

        call UnitAddAbilityToTimed(target, 'A3DG', 1, 5, 'B3DG')
        call UnitDamageTargetEx(caster, target, 1, 200)

        set target = null
        set caster = null
        set trig = null
    endfunction

    function WalrusKickOnSpellEffect takes nothing returns nothing
        if not UnitHasSpellShield(GetSpellTargetUnit()) then
            call ApplyKick()
        endif
    endfunction

    function WalrusKickOnSpellCast takes nothing returns nothing
        local unit caster = GetTriggerUnit()

        if GetSpellTargetUnit() == Roshan then
            call EXStopUnit(caster)
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), GetObjectName('n0K9'))
        else
            call AddTimedEffectToUnit("Abilities\\Weapons\\FrostWyrmMissile\\FrostWyrmMissile.mdl", caster, "hand", .2)
        endif
        set caster = null
    endfunction

endscope
