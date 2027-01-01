scope FireRemnant

    globals
        constant integer SKILL_INDEX_FIRE_REMNANT = GetHeroSKillIndexBySlot(HERO_INDEX_EMBER_SPIRIT, 4)
        constant integer ACTIVATE_FIRE_REMNANT_ABILITY_ID = 'A2JL'
        constant key FIRE_REMNANT_KEY

        private constant integer HY_KEY_CASTER = 2
        private constant integer HY_KEY_CUR_TARGET_X = 6
        private constant integer HY_KEY_CUR_TARGET_Y = 7
        private constant integer HY_KEY_REMNANT = 19
        private constant integer HY_KEY_COUNTER = 34
        private constant integer HY_KEY_SPEED = 44
        private constant integer HY_KEY_TARGET_X = 47
        private constant integer HY_KEY_TARGET_Y = 48
        private constant integer HY_KEY_FX_RIGHT = 175
        private constant integer HY_KEY_FX_LEFT = 176
        private constant integer HY_KEY_FX_GROUND = 177
        private constant integer HY_KEY_REMNANT_COUNT = 746
        private constant integer HY_KEY_REMNANT_LIST_BASE = 1450

        private integer s_explodeLevel = 0
        private unit s_explodeCaster = null
        private real s_searchX = 0.
        private real s_searchY = 0.
        private real s_farthestDist = 0.
        private unit s_farthestRemnant = null
    endglobals

    private function OnEnumExplodeTarget takes nothing returns nothing
        local unit target = GetEnumUnit()
        call UnitDamageTargetEx(s_explodeCaster, target, 1, 50 + s_explodeLevel * 50)
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Weapons\\LordofFlameMissile\\LordofFlameMissile.mdl", target, "origin"))
        set target = null
    endfunction

    private function DetonateRemnant takes unit caster, unit remnant, real x, real y returns nothing
        local group enumGroup
        call KillUnit(remnant)
        call CreateTimedPointEffect("war3mapImported\\Firaga_2.mdx", x, y, 2)
        set enumGroup = AllocationGroup(468)
        set TempUnit = caster
        set s_explodeCaster = caster
        set s_explodeLevel = GetUnitAbilityLevel(caster, 'A2JK')
        call GroupEnumUnitsInArea(enumGroup, x, y, 450, Condition(function FilterLivingEnemyNotMagicImmune))
        call UnitRemoveAbility(caster, 'A04R')
        call ForGroup(enumGroup, function OnEnumExplodeTarget)
        call UnitAddPermanentAbility(caster, 'A04R')
        call DeallocateGroup(enumGroup)
        set enumGroup = null
    endfunction

    private function UnregisterRemnant takes unit caster, unit remnant returns nothing
        local integer h = GetHandleId(caster)
        local integer count = LoadInteger(HY, h, HY_KEY_REMNANT_COUNT)
        local unit entry
        local integer i = 1
        local integer j
        loop
            exitwhen i > count
            set entry = LoadUnitHandle(HY, h, HY_KEY_REMNANT_LIST_BASE + i)
            if entry == remnant then
                set count = count - 1
                call SaveUnitHandle(HY, h, HY_KEY_REMNANT_LIST_BASE + i, LoadUnitHandle(HY, h, HY_KEY_REMNANT_LIST_BASE + i + 1))
                call SaveInteger(HY, h, HY_KEY_REMNANT_COUNT, count)
                set j = i + 1
                loop
                    exitwhen j > count
                    call SaveUnitHandle(HY, h, HY_KEY_REMNANT_LIST_BASE + j, LoadUnitHandle(HY, h, HY_KEY_REMNANT_LIST_BASE + j + 1))
                    set j = j + 1
                endloop
            endif
            set i = i + 1
        endloop
        set entry = null
    endfunction

    private function UpdateRemnantTimeText takes unit remnant, real remainSec returns nothing
        local texttag tag = LoadTextTagHandle(HY, GetHandleId(remnant), 'time')
        call SetTextTagText(tag, I2S(R2I(remainSec)), .025)
        call SetTextTagPosUnit(tag, remnant, -32)
        call SetTextTagColor(tag, 255, 200, 0, 255)
        call SetTextTagVelocity(tag, 0, 0)
        call SetTextTagVisibility(tag, IsUnitAlly(remnant, LocalPlayer) or IsPlayerObserverEx(LocalPlayer))
        call SetTextTagPermanent(tag, true)
        set tag = null
    endfunction

    private function OnUpdateCharges takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit owner = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local integer charges = GetUnitAbilityCharges(owner, HeroSkill_BaseId[SKILL_INDEX_FIRE_REMNANT])
        local integer cooldown = LoadInteger(HY, h, HY_KEY_COUNTER)
        if charges < 3 then
            set cooldown = cooldown - 1
            call SaveInteger(HY, h, HY_KEY_COUNTER, cooldown)
            if cooldown == 0 then
                if charges == 0 then
                    call UnitEnableAbility(owner, HeroSkill_BaseId[SKILL_INDEX_FIRE_REMNANT], false)
                endif
                set charges = charges + 1
                call SetUnitAbilityCharges(owner, HeroSkill_BaseId[SKILL_INDEX_FIRE_REMNANT], charges)
                set cooldown = 35
                call SaveInteger(HY, h, HY_KEY_COUNTER, cooldown)
            endif
        endif
        set trig = null
        set owner = null
        return false
    endfunction

    function FireRemnantOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        local trigger trig
        local integer h
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif

        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call TriggerRegisterTimerEvent(trig, 1, true)
        call TriggerAddCondition(trig, Condition(function OnUpdateCharges))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, owner)
        call SaveInteger(HY, h, HY_KEY_COUNTER, 35)
        set Table[GetHandleId(owner)].trigger[FIRE_REMNANT_KEY] = trig
        set trig = null

        call UnitAddPermanentAbility(owner, ACTIVATE_FIRE_REMNANT_ABILITY_ID)
        call SetUnitAbilityCharges(owner, HeroSkill_BaseId[SKILL_INDEX_FIRE_REMNANT], 3)

        set owner = null
    endfunction

    function FireRemnantOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()
        local trigger trig
        if not IsUnitType(owner, UNIT_TYPE_HERO) then
            set owner = null
            return
        endif

        set trig = Table[GetHandleId(owner)].trigger[FIRE_REMNANT_KEY]
        call FlushChildHashtable(HY, GetHandleId(trig))
        call DestroyTrigger(trig)
        set trig = null

        call UnitRemoveAbility(owner, ACTIVATE_FIRE_REMNANT_ABILITY_ID)
        set owner = null
    endfunction

    function FireRemnantOnLearn takes nothing returns nothing
        local unit owner = GetTriggerUnit()
        call SetUnitAbilityLevel(owner, 'A2JL', GetUnitAbilityLevel(owner, 'A2JK'))
        set owner = null
    endfunction

    private function OnRemnantUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local unit remnant = LoadUnitHandle(HY, h, HY_KEY_REMNANT)
        local real curX = GetUnitX(remnant)
        local real curY = GetUnitY(remnant)
        local real tx = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local real angle = AngleBetweenXY(curX, curY, tx, ty) * bj_DEGTORAD
        local real nextX
        local real nextY
        local real dist = GetDistanceBetween(curX, curY, tx, ty)
        local real stepDist = GetHeroMoveSpeed(caster) * 2.5 * .02
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            call UnregisterRemnant(caster, remnant)
            call DestroyTextTag(LoadTextTagHandle(HY, GetHandleId(remnant), 'time'))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_RIGHT))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_LEFT))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_GROUND))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif dist < 2 then
            call UpdateRemnantTimeText(remnant, 45 - GetTriggerEvalCount(trig) * .02)
            call SetUnitAnimationByIndex(remnant, 1)
        else
            if dist < stepDist then
                set nextX = tx
                set nextY = ty
            else
                set nextX = curX + stepDist * Cos(angle)
                set nextY = curY + stepDist * Sin(angle)
            endif
            call SetUnitX(remnant, nextX)
            call SetUnitY(remnant, nextY)
        endif
        set trig = null
        set caster = null
        set remnant = null
        return false
    endfunction

    private function LaunchRemnant takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local real angle = AngleBetweenXY(GetUnitX(caster), GetUnitY(caster), GetSpellTargetX(), GetSpellTargetY()) * bj_DEGTORAD
        local integer h = GetHandleId(caster)
        local integer count = LoadInteger(HY, h, HY_KEY_REMNANT_COUNT)
        local unit remnant = CreateUnit(GetOwningPlayer(caster), 'h0E8', GetUnitX(caster), GetUnitY(caster), angle * bj_RADTODEG)
        local trigger trig
        set count = count + 1
        call SaveUnitHandle(HY, h, HY_KEY_REMNANT_LIST_BASE + count, remnant)
        call SaveInteger(HY, h, HY_KEY_REMNANT_COUNT, count)
        set trig = CreateTrigger()
        set h = GetHandleId(trig)
        call SetUnitVertexColor(remnant, 255, 255, 255, 75)
        call SetUnitTimeScale(remnant, 2)
        call SetUnitAnimationByIndex(remnant, 0)
        call TriggerRegisterTimerEvent(trig, .02, true)
        call TriggerAddCondition(trig, Condition(function OnRemnantUpdate))
        call TriggerRegisterDeathEvent(trig, remnant)
        call UnitApplyTimedLife(remnant, 'BTLF', 45)

        call SaveTextTagHandle(HY, GetHandleId(remnant), 'time', CreateTextTag())

        call SaveEffectHandle(HY, h, HY_KEY_FX_RIGHT, AddSpecialEffectTarget("war3mapImported\\Phoenix_Missile_smaller.mdx", remnant, "hand right alternate"))
        call SaveEffectHandle(HY, h, HY_KEY_FX_LEFT, AddSpecialEffectTarget("war3mapImported\\Phoenix_Missile_smaller.mdx", remnant, "hand left alternate"))
        call SaveEffectHandle(HY, h, HY_KEY_FX_GROUND, AddSpecialEffectTarget("war3mapImported\\FlameDash_Ground.mdx", remnant, "origin"))
        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveUnitHandle(HY, h, HY_KEY_REMNANT, remnant)
        call SaveReal(HY, h, HY_KEY_TARGET_X, CoordinateX50(GetSpellTargetX() * 1.))
        call SaveReal(HY, h, HY_KEY_TARGET_Y, CoordinateY50(GetSpellTargetY() * 1.))
        set caster = null
        set trig = null
        set remnant = null
    endfunction

    function FireRemnantOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local integer charges = GetUnitAbilityCharges(caster, HeroSkill_BaseId[SKILL_INDEX_FIRE_REMNANT])
        if charges > 0 then
            call LaunchRemnant()
            set charges = charges - 1
            call SetUnitAbilityCharges(caster, HeroSkill_BaseId[SKILL_INDEX_FIRE_REMNANT], charges)
            if charges == 0 then
                call UnitDisableAbility(caster, HeroSkill_BaseId[SKILL_INDEX_FIRE_REMNANT], false)
            endif
        else
            call InterfaceErrorForPlayer(GetOwningPlayer(caster), "充能点数不足")
        endif
        set caster = null
    endfunction

    private function RemnantFilter takes nothing returns boolean
        return GetUnitTypeId(GetFilterUnit()) == 'h0E8'
    endfunction

    private function OnEnumFarthestRemnant takes nothing returns nothing
        local unit candidate = GetEnumUnit()
        local real dist = GetDistanceBetween(GetUnitX(candidate), GetUnitY(candidate), s_searchX, s_searchY)
        if dist > s_farthestDist and IsUnitDeath(candidate) == false then
            set s_farthestRemnant = candidate
            set s_farthestDist = dist
        endif
        set candidate = null
    endfunction

    private function FindFarthestRemnant takes unit caster, real x, real y returns unit
        local group enumGroup = AllocationGroup(469)
        set s_farthestRemnant = null
        set s_farthestDist = -1
        set s_searchX = x
        set s_searchY = y
        call GroupEnumUnitsOfPlayer(enumGroup, GetOwningPlayer(caster), Condition(function RemnantFilter))
        call ForGroup(enumGroup, function OnEnumFarthestRemnant)
        call DeallocateGroup(enumGroup)
        set enumGroup = null
        return s_farthestRemnant
    endfunction

    private function CalcDashSpeed takes unit caster, unit remnant returns real
        local real dist = GetUnitDistanceEx(caster, remnant)
        local real duration = dist / 1300.
        if duration > .4 then
            return dist / .4
        endif
        return 1300.
    endfunction

    private function OnDashUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local real castX = LoadReal(HY, h, HY_KEY_TARGET_X)
        local real castY = LoadReal(HY, h, HY_KEY_TARGET_Y)
        local unit remnant = LoadUnitHandle(HY, h, HY_KEY_REMNANT)
        local real curX = GetUnitX(caster)
        local real curY = GetUnitY(caster)
        local real tx = LoadReal(HY, h, HY_KEY_CUR_TARGET_X)
        local real ty = LoadReal(HY, h, HY_KEY_CUR_TARGET_Y)
        local real angle
        local real nextX
        local real nextY
        local real dist
        local real speed = LoadReal(HY, h, HY_KEY_SPEED)
        local real stepDist = speed * .02
        if remnant != null then
            set tx = GetUnitX(remnant)
            set ty = GetUnitY(remnant)
            call SaveReal(HY, h, HY_KEY_CUR_TARGET_X, tx * 1.)
            call SaveReal(HY, h, HY_KEY_CUR_TARGET_Y, ty * 1.)
        endif
        set angle = AngleBetweenXY(curX, curY, tx, ty) * bj_DEGTORAD
        set dist = GetDistanceBetween(curX, curY, tx, ty)
        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            // 4319 为激活火之余烬状态键
            call SaveInteger(HY, GetHandleId(caster), 4319, 2)
            call ResetUnitVertexColor(caster)
            call SetUnitVertexColorEx(caster, -1, -1, -1, 255)
            call SetUnitTimeScale(caster, 1)
            call SetUnitAnimationByIndex(caster, 0)

            call UnitDecNoPathingCount(caster)
            call UnitDecInvulnerableCount(caster)
            call UnitRemoveAbility(caster, 'A04R')
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_RIGHT))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_LEFT))
            call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_GROUND))
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)
        elseif dist < stepDist then
            call SetUnitX(caster, tx)
            call SetUnitY(caster, ty)
            call KillTreeByCircle(tx, ty, 100)
            call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            call DetonateRemnant(caster, remnant, tx, ty)
            set remnant = FindFarthestRemnant(caster, castX, castY)
            if remnant == null then
                // 4319 为激活火之余烬状态键
                call SaveInteger(HY, GetHandleId(caster), 4319, 2)
                call ResetUnitVertexColor(caster)
                call SetUnitVertexColorEx(caster, -1, -1, -1, 255)
                call SetUnitTimeScale(caster, 1)
                call SetUnitAnimationByIndex(caster, 1)

                call UnitDecNoPathingCount(caster)
                call UnitDecInvulnerableCount(caster)

                call UnitRemoveAbility(caster, 'A04R')
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_RIGHT))
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_LEFT))
                call DestroyEffect(LoadEffectHandle(HY, h, HY_KEY_FX_GROUND))
                call FlushChildHashtable(HY, h)
                call DestroyTrigger(trig)
            else
                call SaveUnitHandle(HY, h, HY_KEY_REMNANT, remnant)
                call SaveReal(HY, h, HY_KEY_SPEED, CalcDashSpeed(caster, remnant) * 1.)
                call SaveReal(HY, h, HY_KEY_CUR_TARGET_X, GetUnitX(remnant) * 1.)
                call SaveReal(HY, h, HY_KEY_CUR_TARGET_Y, GetUnitY(remnant) * 1.)
            endif
        else
            call SetUnitAnimationByIndex(caster, 0)
            set nextX = curX + stepDist * Cos(angle)
            set nextY = curY + stepDist * Sin(angle)
            if IsUnitType(caster, UNIT_TYPE_HERO) then
                call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            endif
            call SetUnitX(caster, nextX)
            call SetUnitY(caster, nextY)
            call SaveBoolean(OtherHashTable, GetHandleId(caster), 99, true)
            call KillTreeByCircle(nextX, nextY, 100)
            call SetUnitFacing(caster, angle * bj_RADTODEG)
        endif
        set trig = null
        set caster = null
        set remnant = null
        return false
    endfunction

    private function OnRefundMana takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        call SetUnitState(caster, UNIT_STATE_MANA, GetUnitState(caster, UNIT_STATE_MANA) + 100)
        call FlushChildHashtable(HY, h)
        call DestroyTrigger(trig)
        set trig = null
        set caster = null
        return false
    endfunction

    function ActivateFireRemnantOnSpellEffect takes nothing returns nothing
        local unit caster = GetTriggerUnit()
        local trigger trig
        local integer h = GetHandleId(caster)
        local integer count = LoadInteger(HY, h, HY_KEY_REMNANT_COUNT)
        local unit remnant = null
        // 4319 为激活火之余烬状态键
        if count > 0 and LoadInteger(HY, h, 4319) != 1 then
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call SetUnitVertexColorEx(caster, 255, 0, 0, 75)
            call SetUnitTimeScale(caster, 2)
            call SetUnitAnimationByIndex(caster, 0)

            call UnitIncNoPathingCount(caster)
            call UnitIncInvulnerableCount(caster)

            call UnitAddPermanentAbility(caster, 'A04R')

            call SaveInteger(HY, GetHandleId(caster), 4319, 1)
            call TriggerRegisterTimerEvent(trig, .02, true)
            call TriggerAddCondition(trig, Condition(function OnDashUpdate))
            call TriggerRegisterDeathEvent(trig, caster)
            call SaveEffectHandle(HY, h, HY_KEY_FX_RIGHT, AddSpecialEffectTarget("war3mapImported\\Phoenix_Missile_smaller.mdx", caster, "hand right alternate"))
            call SaveEffectHandle(HY, h, HY_KEY_FX_LEFT, AddSpecialEffectTarget("war3mapImported\\Phoenix_Missile_smaller.mdx", caster, "hand left alternate"))
            call SaveEffectHandle(HY, h, HY_KEY_FX_GROUND, AddSpecialEffectTarget("war3mapImported\\FlameDash_Ground.mdx", caster, "origin"))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
            call SaveReal(HY, h, HY_KEY_TARGET_X, GetSpellTargetX() * 1.)
            call SaveReal(HY, h, HY_KEY_TARGET_Y, GetSpellTargetY() * 1.)
            set remnant = FindFarthestRemnant(caster, GetSpellTargetX(), GetSpellTargetY())
            call SaveUnitHandle(HY, h, HY_KEY_REMNANT, remnant)
            call SaveReal(HY, h, HY_KEY_SPEED, CalcDashSpeed(caster, remnant) * 1.)
            call SaveReal(HY, h, HY_KEY_CUR_TARGET_X, GetUnitX(remnant) * 1.)
            call SaveReal(HY, h, HY_KEY_CUR_TARGET_Y, GetUnitY(remnant) * 1.)
        else
            set trig = CreateTrigger()
            set h = GetHandleId(trig)
            call TriggerRegisterTimerEvent(trig, .0, false)
            call TriggerAddCondition(trig, Condition(function OnRefundMana))
            call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        endif
        set trig = null
        set caster = null
        set remnant = null
    endfunction

endscope
