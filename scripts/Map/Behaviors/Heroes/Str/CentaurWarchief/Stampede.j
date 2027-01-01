scope Stampede

    //***************************************************************************
    //*
    //*  奔袭冲撞
    //*
    //***************************************************************************
    globals
        constant integer SKILL_INDEX_STAMPEDE = GetHeroSKillIndexBySlot(HERO_INDEX_CENTAUR_WARCHIEF, 4)

        private constant integer HY_KEY_COUNT = 0
        private constant integer HY_KEY_DAMAGE_MULT = 1
        private constant integer HY_KEY_LEVEL = 2
        private constant integer HY_KEY_CASTER = 10
        private constant integer HY_KEY_ALLY_GROUP = 0
        private constant integer HY_KEY_HIT_GROUP = 1
    endglobals

    private function OnUpdate takes nothing returns boolean
        local trigger trig = GetTriggeringTrigger()
        local integer h = GetHandleId(trig)
        local integer count = LoadInteger(HY, h, HY_KEY_COUNT)
        local unit caster = LoadUnitHandle(HY, h, HY_KEY_CASTER)
        local group allyGroup = LoadGroupHandle(HY, h, HY_KEY_ALLY_GROUP)
        local group hitGroup = LoadGroupHandle(HY, h, HY_KEY_HIT_GROUP)
        local group g
        local real x
        local real y
        local real area = 175.
        local unit ally
        local unit first
        local real damage
        local integer level = LoadInteger(HY, h, HY_KEY_LEVEL)
        local integer size
        local integer i

        if GetTriggerEventId() == EVENT_WIDGET_DEATH then
            set ally = GetTriggerUnit()
            call UnitRemoveAbility(ally, 'B0GB')
            call UnitRemoveAbility(ally, 'B0GH')
            call DestroyEffect(LoadEffectHandle(HY, h, GetHandleId(ally)))
            call GroupRemoveUnit(allyGroup, ally)

            set ally = null
            set caster = null
            set hitGroup = null
            set allyGroup = null
            set trig = null
            return false
        elseif count == 76 then
            // 清空了再销毁
            set i = 1
            set size = GroupGetSize(allyGroup)
            loop
                exitwhen i > size
                set ally = GroupUnitAt(allyGroup, i)
                call DestroyEffect(LoadEffectHandle(HY, h, GetHandleId(ally)))
                set i = i + 1
            endloop
            set ally = null

            call DeallocateGroup(allyGroup)
            call DeallocateGroup(hitGroup)
            call FlushChildHashtable(HY, h)
            call DestroyTrigger(trig)

            set caster = null
            set hitGroup = null
            set allyGroup = null
            set trig = null
            return false
        endif

        set g = AllocationGroup(45)
        set damage = LoadInteger(HY, h, HY_KEY_DAMAGE_MULT) * GerHeroMainAttributesValue(caster)

        set i = 1
        set size = GroupGetSize(allyGroup)
        loop
            exitwhen i > size
            set ally = GroupUnitAt(allyGroup, i)
            if UnitAlive(ally) then
                set x = GetUnitX(ally)
                set y = GetUnitY(ally)
                call GroupEnumUnitsInRange(g, x, y, area + MAX_UNIT_COLLISION, null)
                loop
                    set first = FirstOfGroup(g)
                    exitwhen first == null
                    call GroupRemoveUnit(g, first)

                    if UnitAlive(first) and not IsUnitInGroup(first, hitGroup) and IsUnitInRangeXY(first, x, y, area) and IsUnitEnemy(caster, GetOwningPlayer(first)) and not IsUnitMagicImmune(first) and not IsUnitWard(first) and not IsUnitType(first, UNIT_TYPE_STRUCTURE) then
                        call GroupAddUnit(hitGroup, first)
                        call UnitAddAbilityLevel1ToTimed(first, 'C017', 'D017', 1. + .5 * level)
                        call UnitDamageTargetEx(caster, first, 1, damage)
                    endif
                endloop
            endif
            set i = i + 1
        endloop
        set ally = null

        call DeallocateGroup(g)
        call SaveInteger(HY, h, HY_KEY_COUNT, count + 1)
        call KillTreeByCircle(GetUnitX(caster), GetUnitY(caster), 150)

        set g = null
        set trig = null
        set caster = null
        set allyGroup = null
        set hitGroup = null
        return false
    endfunction

    function CentaurWarchiefStampedeBuffOnAdd takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        call UnitAddMoveSpeedBonusPercent(owner, 1000)
        call UnitIncNoPathingCount(owner)
        set owner = null
    endfunction

    function CentaurWarchiefStampedeBuffOnRemove takes nothing returns nothing
        local unit owner = Event.GetTriggerUnit()

        call UnitSubMoveSpeedBonusPercent(owner, 1000)
        call UnitDecNoPathingCount(owner)
        set owner = null
    endfunction

    // 还要重写，一个单位组解决而不是独立单位组独立tick
    function StampedeOnSpellEffect takes nothing returns nothing
        local unit caster = GetRealSpellUnit(GetTriggerUnit())
        local integer level = GetUnitAbilityLevel(caster, GetSpellAbilityId())
        local boolean isUpgraded = GetSpellAbilityId() == 'A384'
        local sound snd
        local group g
        local player casterPlayer = GetOwningPlayer(caster)
        local integer i
        local unit first
        local group allyGroup
        local trigger trig
        local integer h
        local integer buffId = 'B0GB'

        // 死亡驱散
        if isUpgraded then
            set buffId = 'B0GH'
        endif
        set trig = CreateTrigger()
        set h = GetHandleId(trig)

        set snd = CreateSound("abilities\\Spells\\Other\\Stampede\\StampedeCaster1.wav", false, false, false, 10, 10, "DefaultEAXON")
        call StartSound(snd)
        call KillSoundWhenDone(snd)
        set snd = null

        call RegisterAbilityAddMethod('B0GB', "CentaurWarchiefStampedeBuffOnAdd")
        call RegisterAbilityRemoveMethod('B0GB', "CentaurWarchiefStampedeBuffOnRemove")
        call RegisterAbilityAddMethod('B0GH', "CentaurWarchiefStampedeBuffOnAdd")
        call RegisterAbilityRemoveMethod('B0GH', "CentaurWarchiefStampedeBuffOnRemove")

        set g = AllocationGroup(96)
        set allyGroup = AllocationGroup(97)
        set i = 0
        loop
            if IsPlayerAlly(casterPlayer, Player(i)) and IsPlayerUser(Player(i)) then
                call GroupEnumUnitsOfPlayer(g, Player(i), null)
                loop
                    set first = FirstOfGroup(g)
                    exitwhen first == null
                    call GroupRemoveUnit(g, first)

                    if not IsUnitDummy(first) and UnitAlive(first) and not IsUnitWard(first) and not IsUnitCourier(first) and not IsUnitType(first, UNIT_TYPE_STRUCTURE) then
                        call UnitAddBuffByPolarity(caster, first, buffId, level, 3.75, true, BUFF_LEVEL3)
                        call TriggerRegisterDeathEvent(trig, first)
                        call GroupAddUnit(allyGroup, first)
                        call SaveEffectHandle(HY, h, GetHandleId(first), AddSpecialEffectTarget("war3mapImported\\SandBreathDamageSmall.mdx", first, GetHeroFootAttachPointName(first)))
                    endif
                endloop
            endif

            set i = i + 1
            exitwhen i == bj_MAX_PLAYERS
        endloop

        call TriggerAddCondition(trig, Condition(function OnUpdate))
        call TriggerRegisterTimerEvent(trig, .05, true)

        call SaveUnitHandle(HY, h, HY_KEY_CASTER, caster)
        call SaveGroupHandle(HY, h, HY_KEY_HIT_GROUP, AllocationGroup(139))
        call SaveInteger(HY, h, HY_KEY_COUNT, 0)
        call SaveInteger(HY, h, HY_KEY_DAMAGE_MULT, 3)
        call SaveInteger(HY, h, HY_KEY_LEVEL, level)
        call SaveGroupHandle(HY, h, HY_KEY_ALLY_GROUP, allyGroup)

        call DeallocateGroup(g)

        set g = null
        set allyGroup = null
        set trig = null
        set caster = null
        set casterPlayer = null
    endfunction

endscope
