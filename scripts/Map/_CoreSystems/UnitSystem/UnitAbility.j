
library UnitAbility requires AbilityUtils, UnitLimitation
    
    globals
        private trigger SpellEffectTrig   = null
        private trigger EndCooldownTrig   = null
        private trigger StartCooldownTrig = null

        private trigger AddAbilityTrig    = null
        private trigger RemoveAbilityTrig = null

        private key NEXT_COOLDOWN
        private key ABSOLUTE_COOLDOWN

        // 熊灵的
        private key SPIRIT_BEAR_ITEM_ABILITY

        // 死亡单位延迟升级光环技能队列
        private key DEFER_ABIL_TICK
    endglobals

    function GetUnitAbility takes unit whichUnit, integer abilId returns ability
        return MHUnit_GetAbility(whichUnit, abilId, false)
    endfunction

    function DisableEndCooldownTrigger takes nothing returns nothing
        call DisableTrigger(EndCooldownTrig)
    endfunction
    function EnableEndCooldownTrigger takes nothing returns nothing
        call EnableTrigger(EndCooldownTrig)
    endfunction

    function DisableStartCooldownTrigger takes nothing returns nothing
        call DisableTrigger(StartCooldownTrig)
    endfunction
    function EnableStartCooldownTrigger takes nothing returns nothing
        call EnableTrigger(StartCooldownTrig)
    endfunction

    function SetUnitAbilityCharges takes unit u, integer aid, integer value returns nothing
        call MHAbility_SetChargeCount(u, aid, value)
    endfunction
    function GetUnitAbilityCharges takes unit u, integer aid returns integer
        return MHAbility_GetChargeCount(u, aid)
    endfunction

    // 前后摇
    function SetUnitAbilityCastpoint takes unit whichUnit, integer abilId, real costpoint returns nothing
        call MHAbility_SetCastpoint(whichUnit, abilId, costpoint)
    endfunction
    function SetUnitAbilityBackswing takes unit whichUnit, integer abilId, real backswing returns nothing
        call MHAbility_SetBackswing(whichUnit, abilId, backswing)
    endfunction

    private function DisableAbility takes unit whichUnit, integer abilId, boolean flag, boolean hideUI returns nothing
        if GetAbilityBaseIdById(abilId) == 'AOre' then
            call MHAbility_DisableEx(whichUnit, abilId, flag)
            if hideUI then
                call MHAbility_Hide(whichUnit, abilId, flag)
            endif
        else
            call MHAbility_Disable(whichUnit, abilId, flag, hideUI)
        endif
    endfunction
    function UnitDisableAbility takes unit whichUnit, integer abilId, boolean hideUI returns nothing
        call DisableAbility(whichUnit, abilId, true, hideUI)
    endfunction
    function UnitDisableAbilityFixOnExpired takes nothing returns nothing
        local SimpleTick tick           = SimpleTick.GetExpired()
        local unit       whichUnit
        local integer    abilId
        local boolean    hideUI
        
        set whichUnit = SimpleTickTable[tick].unit['u']   
        set abilId    = SimpleTickTable[tick].integer['a']
        set hideUI    = SimpleTickTable[tick].boolean['b']

        call DisableAbility(whichUnit, abilId, true, hideUI)

        call tick.Destroy()

        set whichUnit = null
    endfunction
    // 额外安全性检查，对于施法事件时，延迟0s后再执行
    function UnitDisableAbilitySafe takes unit whichUnit, integer abilId, boolean hideUI returns nothing
        local SimpleTick tick
        if ( GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT or GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT) and GetSpellAbilityId() == abilId then
            set tick = SimpleTick.CreateEx()
            call tick.Start(0., false, function UnitDisableAbilityFixOnExpired)
            set SimpleTickTable[tick].unit['u'] = whichUnit
            set SimpleTickTable[tick].integer['a'] = abilId
            set SimpleTickTable[tick].boolean['b'] = hideUI
        else
            call DisableAbility(whichUnit, abilId, true, hideUI)
        endif
    endfunction
    function UnitEnableAbility takes unit whichUnit, integer abilId, boolean hideUI returns nothing
        call DisableAbility(whichUnit, abilId, false, hideUI)
    endfunction
    
    private function HideAbility takes unit whichUnit, integer abilId, boolean flag returns nothing
        call MHAbility_Hide(whichUnit, abilId, flag)
    endfunction
    function UnitShowAbility takes unit whichUnit, integer abilId returns nothing
        call MHAbility_Hide(whichUnit, abilId, false)
    endfunction
    function UnitHideAbility takes unit whichUnit, integer abilId returns nothing
        call MHAbility_Hide(whichUnit, abilId, true)
    endfunction

    // 只是禁用命令发动 但不影响当前施法
    function UnitEnableAbilityEx takes unit whichUnit, integer abilId, boolean hideUI returns nothing
        call MHAbility_DisableEx(whichUnit, abilId, false)
        if hideUI then
            call HideAbility(whichUnit, abilId, false)
        endif
    endfunction
    function UnitDisableAbilityEx takes unit whichUnit, integer abilId, boolean hideUI returns nothing
        call MHAbility_DisableEx(whichUnit, abilId, true)
        if hideUI then
            call HideAbility(whichUnit, abilId, true)
        endif
    endfunction

    function UnitAddPermanentAbility takes unit whichUnit, integer ab returns boolean
        return UnitAddAbility(whichUnit, ab) and UnitMakeAbilityPermanent(whichUnit, true, ab)
    endfunction

    // 判断是否为 War3 1.27a CAbilityAura 基类（全部 15 个子类共享 CAbilityAura::IncLevel/DecLevel 0x6f3fd570/0x6f3e7f50，
    // 在单位死亡时 [this+0x94] 为 NULL 会导致 0x6f046394 读取 0x0000000C 崩溃）
    function IsAbilityAuraBaseId takes integer baseId returns boolean
        return baseId == 'Aasl' or baseId == 'AOac' or baseId == 'ACac' or baseId == 'AIcd' /*
            */ or baseId == 'AOae' or baseId == 'SCae' or baseId == 'ACae' or baseId == 'AIae' /*
            */ or baseId == 'AHab' or baseId == 'ACba' or baseId == 'AImr' /*
            */ or baseId == 'AHad' or baseId == 'ACav' or baseId == 'AIad' or baseId == 'AIda' /*
            */ or baseId == 'AUau' or baseId == 'ACua' or baseId == 'AIau' /*
            */ or baseId == 'AUav' or baseId == 'ACvp' or baseId == 'AIav' /*
            */ or baseId == 'AEar' or baseId == 'ACat' or baseId == 'AIar' /*
            */ or baseId == 'AEah' or baseId == 'ACah' or baseId == 'Aakb' /*
            */ or baseId == 'Aoar' or baseId == 'Aarm' or baseId == 'Aabr' /*
            */ or baseId == 'Aapl' or baseId == 'Aap1' or baseId == 'Aap2' or baseId == 'Aap3' /*
            */ or baseId == 'Aasp'
    endfunction

    function IsAbilityAuraById takes integer abilId returns boolean
        if abilId == 0 then
            return false
        endif
        return IsAbilityAuraBaseId(abilId) or IsAbilityAuraBaseId(GetAbilityBaseIdById(abilId))
    endfunction

    private function DeferredAbilityLevelOnTick takes nothing returns nothing
        local SimpleTick tick = SimpleTick.GetExpired()
        local unit       u    = SimpleTickTable[tick].unit['u']
        local integer    h    = GetHandleId(u)
        local integer    n
        local integer    i
        local integer    aid
        local integer    lv

        if u == null or GetUnitTypeId(u) == 0 then
            if h != 0 then
                call Table[h].integer.remove(DEFER_ABIL_TICK)
            endif
            call tick.Destroy()
            set u = null
            return
        endif

        if UnitAlive(u) then
            set n = SimpleTickTable[tick].integer['n']
            set i = 1
            loop
                exitwhen i > n
                set aid = SimpleTickTable[tick].integer[i]
                set lv  = SimpleTickTable[tick].integer[aid]
                if aid != 0 and lv > 0 and GetUnitAbilityLevel(u, aid) > 0 and GetUnitAbilityLevel(u, aid) != lv then
                    call SetUnitAbilityLevel(u, aid, lv)
                endif
                set i = i + 1
            endloop
            call Table[h].integer.remove(DEFER_ABIL_TICK)
            call tick.Destroy()
        endif
        set u = null
    endfunction

    // 安全设置永久技能等级：存活立即生效；死亡时若为光环类技能则延迟到复活后自动补齐，防止 Game.dll 空指针崩溃
    function UnitSetAbilityLevelWhenAlive takes unit whichUnit, integer abilId, integer level returns nothing
        local integer    h
        local SimpleTick tick
        local integer    n

        if whichUnit == null or abilId == 0 or level <= 0 then
            return
        endif

        set h = GetHandleId(whichUnit)
        if UnitAlive(whichUnit) then
            if Table[h].integer.has(DEFER_ABIL_TICK) then
                set tick = Table[h].integer[DEFER_ABIL_TICK]
                if SimpleTickTable[tick].integer.has(abilId) then
                    set SimpleTickTable[tick].integer[abilId] = level
                endif
            endif
            call SetUnitAbilityLevel(whichUnit, abilId, level)
            return
        endif

        if not IsAbilityAuraById(abilId) then
            call SetUnitAbilityLevel(whichUnit, abilId, level)
            return
        endif

        if GetUnitAbilityLevel(whichUnit, abilId) == level then
            return
        endif

        set tick = Table[h].integer[DEFER_ABIL_TICK]
        if tick == 0 then
            set tick = SimpleTick.CreateEx()
            set Table[h].integer[DEFER_ABIL_TICK] = tick
            set SimpleTickTable[tick].unit['u'] = whichUnit
            set SimpleTickTable[tick].integer['n'] = 0
            call tick.Start(0.25, true, function DeferredAbilityLevelOnTick)
        endif
        if not SimpleTickTable[tick].integer.has(abilId) then
            set n = SimpleTickTable[tick].integer['n'] + 1
            set SimpleTickTable[tick].integer['n'] = n
            set SimpleTickTable[tick].integer[n] = abilId
        endif
        set SimpleTickTable[tick].integer[abilId] = level
    endfunction

    function UnitAddPermanentAbilitySetLevel takes unit whichUnit, integer id, integer level returns nothing
        if not UnitAlive(whichUnit) and IsAbilityAuraById(id) then
            return
        endif
        if GetUnitAbilityLevel(whichUnit, id) == 0 then
            call UnitAddPermanentAbility(whichUnit, id)
        endif
        call SetUnitAbilityLevel(whichUnit, id, level)
    endfunction
    
    function GetAbilityCooldownRemaining takes ability whichAbility returns real
        return MHAbility_GetAbilityCooldown(whichAbility)
    endfunction

    function GetUnitAbilityCooldown takes unit whichUnit, integer abilId returns real
        return MHAbility_GetCustomLevelDataReal(whichUnit, abilId, GetUnitAbilityLevel(whichUnit, abilId), ABILITY_LEVEL_DEF_DATA_COOLDOWN)
    endfunction
    function GetUnitAbilityCooldownRemaining takes unit whichUnit, integer abilId returns real
        return MHAbility_GetCooldown(whichUnit, abilId)
    endfunction

    function GetUnitAbilityManaCost takes unit whichUnit, integer abilId returns integer
        return MHAbility_GetCustomLevelDataInt(whichUnit, abilId, GetUnitAbilityLevel(whichUnit, abilId), ABILITY_LEVEL_DEF_DATA_MANA_COST)
    endfunction

    function EndUnitAbilityCooldown takes unit whichUnit, integer abilId returns nothing
        call MHAbility_SetCooldown(whichUnit, abilId, 0.)
    endfunction

    function SetAbilityCooldownFixOnExpired takes nothing returns nothing
        local SimpleTick tick           = SimpleTick.GetExpired()
        local ability    whichAbility
        local real       cooldown

        set whichAbility = SimpleTickTable[tick].ability['a']
        set cooldown     = SimpleTickTable[tick].real['C']

        call MHAbility_SetAbilityCooldown(whichAbility, cooldown)

        call tick.Destroy()

        set whichAbility = null
    endfunction
    function SetAbilityCooldownAbsoluteFixOnExpired takes nothing returns nothing
        local SimpleTick tick           = SimpleTick.GetExpired()
        local ability    whichAbility
        local real       cooldown

        set whichAbility = SimpleTickTable[tick].ability['a']
        set cooldown     = SimpleTickTable[tick].real['C']

        call DisableTrigger(StartCooldownTrig)
        call MHAbility_SetAbilityCooldown(whichAbility, cooldown)
        call EnableTrigger(StartCooldownTrig)

        call tick.Destroy()

        set whichAbility = null
    endfunction
    
    // 设置技能冷却
    function SetAbilityCooldown takes ability whichAbility, real cooldown returns nothing
        local SimpleTick tick
        if whichAbility == null then
            return
        endif
        if ( GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT or GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT) and GetSpellAbility() == whichAbility then
            set tick = SimpleTick.CreateEx()
            call tick.Start(0., false, function SetAbilityCooldownFixOnExpired)
            set SimpleTickTable[tick].ability['a'] = whichAbility
            set SimpleTickTable[tick].real['C']    = cooldown
        else
            call MHAbility_SetAbilityCooldown(whichAbility, cooldown)
        endif
    endfunction
    // 设置技能冷却(无视冷却缩减)
    function SetAbilityCooldownAbsolute takes ability whichAbility, real cooldown returns nothing
        local SimpleTick tick
        if whichAbility == null then
            return
        endif
        if ( GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT or GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT) and GetSpellAbility() == whichAbility then
            set tick = SimpleTick.CreateEx()
            call tick.Start(0., false, function SetAbilityCooldownAbsoluteFixOnExpired)
            set SimpleTickTable[tick].ability['a'] = whichAbility
            set SimpleTickTable[tick].real['C']    = cooldown
        else
            call DisableTrigger(StartCooldownTrig)
            call MHAbility_SetAbilityCooldown(whichAbility, cooldown)
            call EnableTrigger(StartCooldownTrig)
        endif
    endfunction

    function SetUnitAbilityCooldown takes unit whichUnit, integer abilId, real cooldown returns nothing
        local ability whichAbility = MHUnit_GetAbility(whichUnit, abilId, false)
        if whichAbility == null then
            return
        endif
        call SetAbilityCooldown(whichAbility, cooldown)
        set whichAbility = null
    endfunction
    function SetUnitAbilityCooldownAbsolute takes unit whichUnit, integer abilId, real cooldown returns nothing
        local ability whichAbility = MHUnit_GetAbility(whichUnit, abilId, false)
        if whichAbility == null then
            return
        endif
        call SetAbilityCooldownAbsolute(whichAbility, cooldown)
        set whichAbility = null
    endfunction

    function ReduceAbilityFixOnExpired takes nothing returns nothing
        local SimpleTick tick           = SimpleTick.GetExpired()
        local ability    whichAbility
        local real       reduceCooldown

        set whichAbility   = SimpleTickTable[tick].ability['a']
        set reduceCooldown = SimpleTickTable[tick].real['r']
    
        call MHAbility_SetAbilityCooldown(whichAbility, GetAbilityCooldownRemaining(whichAbility) - reduceCooldown)

        call tick.Destroy()

        set whichAbility = null
    endfunction
    // 减少技能冷却时间
    function ReduceAbilityCooldown takes ability whichAbility, real reduceCooldown returns nothing
        local SimpleTick tick
        if whichAbility == null then
            return
        endif
        if ( GetTriggerEventId() == EVENT_UNIT_SPELL_EFFECT or GetTriggerEventId() == EVENT_PLAYER_UNIT_SPELL_EFFECT) and GetSpellAbility() == whichAbility then
            set tick = SimpleTick.CreateEx()
            call tick.Start(0., false, function ReduceAbilityFixOnExpired)
            set SimpleTickTable[tick].ability['a'] = whichAbility
            set SimpleTickTable[tick].real['r']    = reduceCooldown
        else
            call SetAbilityCooldownAbsolute(whichAbility, GetAbilityCooldownRemaining(whichAbility) - reduceCooldown) 
        endif
    endfunction
    function ReduceUnitAbilityCooldown takes unit whichUnit, integer abilId, real reduceCooldown returns nothing
        local ability whichAbility = MHUnit_GetAbility(whichUnit, abilId, false)
        if whichAbility == null then
            return
        endif
        call ReduceAbilityCooldown(whichAbility, reduceCooldown)
        set whichAbility = null
    endfunction

    function StartAbilityCooldown takes ability whichAbility returns nothing
        local integer level        
        local real    cooldown     
        if whichAbility == null then
            return
        endif
        set level    = GetAbilityLevel(whichAbility)
        set cooldown = MHAbility_GetAbilityCustomLevelDataReal(whichAbility, level, ABILITY_LEVEL_DEF_DATA_COOLDOWN)
        call SetAbilityCooldownAbsolute(whichAbility, cooldown)
    endfunction
    function StartAbilityCooldownAbsolute takes ability whichAbility returns nothing
        local real    cooldown     
        if whichAbility == null then
            return
        endif
        set cooldown = MHAbility_GetAbilityCustomLevelDataReal(whichAbility, GetAbilityLevel(whichAbility), ABILITY_LEVEL_DEF_DATA_COOLDOWN)
        call SetAbilityCooldownAbsolute(whichAbility, cooldown)
    endfunction
    
    // 指定当前冷却时间进入绝对冷却时间(不触发冷却缩减)
    function StartAbilityCooldownAbsoluteEx takes ability whichAbility, real cooldown returns nothing
        if whichAbility == null then
            return
        endif
        // call MHAbility_SetAbilityCustomLevelDataReal(whichAbility, GetAbilityLevel(whichAbility), ABILITY_LEVEL_DEF_DATA_COOLDOWN, cooldown)
        call SetAbilityCooldownAbsolute(whichAbility, cooldown)
    endfunction

    function StartUnitAbilityCooldown takes unit whichUnit, integer abilId returns nothing
        local ability whichAbility = MHUnit_GetAbility(whichUnit, abilId, false)
        if whichAbility == null then
            return
        endif
        call StartAbilityCooldown(whichAbility)
        set whichAbility = null
    endfunction
    function StartUnitAbilityCooldownAbsolute takes unit whichUnit, integer abilId returns nothing
        local ability whichAbility = MHUnit_GetAbility(whichUnit, abilId, false)
        if whichAbility == null then
            return
        endif
        call StartAbilityCooldownAbsolute(whichAbility)
        set whichAbility = null
    endfunction
    
    function GetUnitCooldownReduceMultiplier takes unit whichUnit returns real
        if GetUnitAbilityLevel(whichUnit, 'A39S') == 1 then
            return 0.25
        endif
        return 0.
    endfunction
    function GetUnitManaCostReduceMultiplier takes unit whichUnit returns real
        return 0.
    endfunction

    function SetUnitAbilityLevelCooldown takes unit whichUnit, ability whichAbility, integer level, real cooldown returns nothing
        local real multiplier
        if whichUnit == null or whichAbility == null then
           return
        endif
        set multiplier = ( 1. - GetUnitCooldownReduceMultiplier(whichUnit) )
        call MHAbility_SetAbilityCustomLevelDataReal(whichAbility, level, ABILITY_LEVEL_DEF_DATA_COOLDOWN, cooldown * multiplier)
    endfunction
    function SetUnitAbilityLevelCooldownAbsolute takes unit whichUnit, ability whichAbility, integer level, real cooldown returns nothing
        if whichUnit == null or whichAbility == null then
           return
        endif
        call MHAbility_SetAbilityCustomLevelDataReal(whichAbility, level, ABILITY_LEVEL_DEF_DATA_COOLDOWN, cooldown)
    endfunction
    function SetAbilityLevelCooldownAbsolute takes ability whichAbility, integer level, real cooldown returns nothing
        if whichAbility == null then
           return
        endif
        call MHAbility_SetAbilityCustomLevelDataReal(whichAbility, level, ABILITY_LEVEL_DEF_DATA_COOLDOWN, cooldown)
    endfunction

    // 更新单个技能
    function UnitAbilityUpdateData takes unit whichUnit, ability whichAbility returns nothing
        local integer abilId   = GetAbilityId(whichAbility)
        local integer maxLevel = GetAbilityMaxLevelById(abilId)
        local real    cooldown
        local integer manaCost
        local integer i
        local real    cooldownMultiplier = ( 1. - GetUnitCooldownReduceMultiplier(whichUnit) )
        local real    manaCostMultiplier = ( 1. - GetUnitManaCostReduceMultiplier(whichUnit) )

        // 如果没有数值，则无需更新
        if cooldownMultiplier == 1. and manaCostMultiplier == 1. then
            return
        endif

        set i = 1
        loop
            exitwhen i > maxLevel

            set cooldown = MHAbility_GetLevelDefDataReal(abilId, i, ABILITY_LEVEL_DEF_DATA_COOLDOWN)
            if cooldown > 0. then
                call MHAbility_SetAbilityCustomLevelDataReal(whichAbility, i, ABILITY_LEVEL_DEF_DATA_COOLDOWN, cooldown * cooldownMultiplier)
            endif

            set manaCost = MHAbility_GetLevelDefDataInt(abilId, i, ABILITY_LEVEL_DEF_DATA_MANA_COST)
            if manaCost != 0 then
                call MHAbility_SetAbilityCustomLevelDataInt(whichAbility, i, ABILITY_LEVEL_DEF_DATA_MANA_COST, R2I(manaCost * manaCostMultiplier))
            endif

            set i = i + 1
        endloop
    endfunction

    private function UpdateDataOnEnum takes nothing returns nothing
        local unit    whichUnit   = MHUnit_GetEnumUnit()
        local ability enumAbility = MHUnit_GetEnumAbility()
        local integer abilId      = GetAbilityId(enumAbility)
        local integer maxLevel    = GetAbilityMaxLevelById(abilId)
        local real    cooldown
        local integer manaCost
        local integer i
        local real    cooldownMultiplier = ( 1. - GetUnitCooldownReduceMultiplier(whichUnit) )
        local real    manaCostMultiplier = ( 1. - GetUnitManaCostReduceMultiplier(whichUnit) )

        set i = 1
        loop
            exitwhen i > maxLevel

            set cooldown = MHAbility_GetLevelDefDataReal(abilId, i, ABILITY_LEVEL_DEF_DATA_COOLDOWN)
            if cooldown > 0. then
                call MHAbility_SetAbilityCustomLevelDataReal(enumAbility, i, ABILITY_LEVEL_DEF_DATA_COOLDOWN, cooldown * cooldownMultiplier)
                //call BJDebugMsg("|cffffff00 技能[" + Id2String(abilId) + "] " +  "(" + I2S(i) + ")"  +  " " + GetObjectName(abilId) + " cooldown:" + R2S(cooldown) + " new cooldown:" + R2S(cooldown * multiplier))
            endif

            set manaCost = MHAbility_GetLevelDefDataInt(abilId, i, ABILITY_LEVEL_DEF_DATA_MANA_COST)
            if manaCost != 0 then
                call MHAbility_SetAbilityCustomLevelDataInt(enumAbility, i, ABILITY_LEVEL_DEF_DATA_MANA_COST, R2I(manaCost * manaCostMultiplier))
            endif

            set i = i + 1
        endloop

        set enumAbility = null
        set whichUnit   = null
    endfunction

    // 更新单位所有技能
    function UnitAllAbilityUpdateData takes unit whichUnit returns nothing
        local real    cooldownMultiplier = ( 1. - GetUnitCooldownReduceMultiplier(whichUnit) )
        local real    manaCostMultiplier = ( 1. - GetUnitManaCostReduceMultiplier(whichUnit) )

        if whichUnit == null then
            call ThrowWarning(true, "UnitAbility", "UnitAllAbilityUpdateData", "unit", 0, "whichUnit == null")
            return
        endif

        // 如果没有数值，则无需更新
        if cooldownMultiplier == 1. and manaCostMultiplier == 1. then
            return
        endif

        call MHUnit_EnumAbility(whichUnit, function UpdateDataOnEnum)
    endfunction

    private function OnEndCooldown takes nothing returns boolean
        local unit    whichUnit    = MHEvent_GetUnit()
        local ability whichAbility = MHEvent_GetAbilityHandle()
        local integer id     = MHEvent_GetAbility()

        set Event.INDEX = Event.INDEX + 1
        set Event.TriggerAbilityId[Event.INDEX] = id
        call AnyUnitEvent.ExecuteEvent(whichUnit, ANY_UNIT_EVENT_ABILITY_END_COOLDOWN)
        set Event.INDEX = Event.INDEX - 1

        if Table[GetHandleId(whichAbility)].item.has(SPIRIT_BEAR_ITEM_ABILITY) then
            call SetItemDroppable(Table[GetHandleId(whichAbility)].item[SPIRIT_BEAR_ITEM_ABILITY], true)
            call Table[GetHandleId(whichAbility)].item.remove(SPIRIT_BEAR_ITEM_ABILITY)
        endif

        set whichAbility = null
        set whichUnit    = null
        return false
    endfunction

    private function OnStartCooldown takes nothing returns boolean
        local unit    whichUnit    = MHEvent_GetUnit()
        local ability whichAbility = MHEvent_GetAbilityHandle()
        local integer id           = MHEvent_GetAbility()
        local real    cooldown     = GetAbilityCooldownRemaining(whichAbility)
        local boolean isChanged    = false

        //if HasOctarineCore and GetUnitAbilityLevel(whichUnit, 'A39S') == 1  then
        //    set cooldown = cooldown * 0.75
        //    set isChanged = true
        //endif
//
        //if isChanged then
        //    call BJDebugMsg("冷却真的改了啊不骗你现在是：" + R2S(cooldown))
        //    call MHAbility_SetAbilityCooldown(whichAbility, cooldown)
        //endif

        set whichAbility = null
        set whichUnit    = null
        return false
    endfunction


    globals
        private key ABILITY_ADD_KEY
        private key ABILITY_REMOVE_KEY
    endglobals
    
    function RegisterAbilityAddMethod takes integer abilId, string func returns nothing
        set Table[ABILITY_ADD_KEY].string[abilId] = func
        call ThrowWarning(C2I(MHGame_GetCode(func)) == 0, "AbilityUtils", "RegisterAbilityAddMethod", Id2String(abilId), abilId, "func == 0")
    endfunction
    function RegisterAbilityRemoveMethod takes integer abilId, string func returns nothing
        set Table[ABILITY_REMOVE_KEY].string[abilId] = func
        call ThrowWarning(C2I(MHGame_GetCode(func)) == 0, "AbilityUtils", "RegisterAbilityRemoveMethod", Id2String(abilId), abilId, "func == 0")
    endfunction
    function ResgiterAbilityMethodSimple takes integer abilId, string addMethod, string removeMethod returns nothing
        call RegisterAbilityAddMethod(abilId, addMethod)
        call RegisterAbilityRemoveMethod(abilId, removeMethod)
    endfunction
    function ResgiterAbilityMethodSimpleByIndex takes integer skillIndex, string addMethod, string removeMethod returns nothing
        call RegisterAbilityAddMethod   (HeroSkill_BaseId[skillIndex], addMethod)
        call RegisterAbilityRemoveMethod(HeroSkill_BaseId[skillIndex], removeMethod)
        if HeroSkill_SpecialId[skillIndex] != 0 then
            call RegisterAbilityAddMethod   (HeroSkill_SpecialId[skillIndex], addMethod)
            call RegisterAbilityRemoveMethod(HeroSkill_SpecialId[skillIndex], removeMethod)
        endif
    endfunction

    // 发动技能效果
    private function OnSpellEffect takes nothing returns boolean
        local unit    whichUnit    = GetTriggerUnit()
        local ability whichAbility = GetSpellAbility()
        local integer baseId       = MHTool_GetHandleType(whichAbility)
        
        //call BJDebugMsg("OnSpellEffect:" + MHString_FromId(baseId))

        set whichAbility = null
        set whichUnit    = null
        return false
    endfunction

    private function OnAbilityAdd takes nothing returns boolean
        local unit    whichUnit    = MHEvent_GetUnit()
        local ability whichAbility = MHEvent_GetAbilityHandle()
        local integer abilId       = MHEvent_GetAbility()
        local integer baseId       = MHTool_GetHandleType(whichAbility)

        if Table[ABILITY_ADD_KEY].string.has(abilId) then
            set Event.INDEX = Event.INDEX + 1
            set Event.TrigUnit[Event.INDEX] = whichUnit
            set Event.TriggerAbilityId[Event.INDEX] = abilId
            set Event.TriggerAbility[Event.INDEX] = whichAbility
            //call MHGame_ExecuteFunc(Table[ABILITY_ADD_KEY].string[abilId])
            call ExecuteFunc(Table[ABILITY_ADD_KEY].string[abilId])
            set Event.INDEX = Event.INDEX - 1
        endif

        // 如果是工程升级，则更新所有技能。
        if baseId == 'ANeg' then
            call UnitAllAbilityUpdateData(whichUnit)
        elseif MHGame_CheckInherit(baseId, 'buff') and IsUnitTruesightImmunity(whichUnit) and ( IsTrueImmunityBuffBaseId(baseId) ) then
            call TruesightImmunityOnAddBuff(whichUnit, whichAbility)
        elseif HasOctarineCore and GetUnitAbilityLevel(whichUnit, 'A39S') == 1  then
            call UnitAbilityUpdateData(whichUnit, whichAbility)
        endif

        set whichAbility = null
        set whichUnit    = null
        return false
    endfunction

    private function OnAbilityRemove takes nothing returns boolean
        local unit    whichUnit    = MHEvent_GetUnit()
        local ability whichAbility = MHEvent_GetAbilityHandle()
        local integer abilId       = MHEvent_GetAbility()
        local integer baseId       = MHTool_GetHandleType(whichAbility)

        if Table[ABILITY_REMOVE_KEY].string.has(abilId) then
            set Event.INDEX = Event.INDEX + 1
            set Event.TrigUnit[Event.INDEX] = whichUnit
            set Event.TriggerAbilityId[Event.INDEX] = abilId
            set Event.TriggerAbility[Event.INDEX] = whichAbility
            //call MHGame_ExecuteFunc(Table[ABILITY_REMOVE_KEY].string[abilId])
            call ExecuteFunc(Table[ABILITY_REMOVE_KEY].string[abilId])
            set Event.INDEX = Event.INDEX - 1
        endif

        // 如果是工程升级，则更新所有技能。
        if GetAbilityBaseIdById(abilId) == 'ANeg' then
            call UnitAllAbilityUpdateData(whichUnit)
        elseif MHGame_CheckInherit(baseId, 'buff') and IsUnitTruesightImmunity(whichUnit) and ( IsTrueImmunityBuffBaseId(baseId) ) then
            call TruesightImmunityOnRemoveBuff(whichUnit, whichAbility)
        endif
        call Table[GetHandleId(whichAbility)].flush()
        
        set whichAbility = null
        set whichUnit    = null
        return false
    endfunction

    function SpiritBearOnUseItem takes unit whichUnit, item whichItem returns nothing
        local ability whichAbility = MHItem_GetAbility(whichItem, 1)
        local real    cooldown
    
        if whichAbility != null then
            set cooldown = GetAbilityCooldown(whichAbility)
            if cooldown > 0. then
                set Table[GetHandleId(whichAbility)].item[SPIRIT_BEAR_ITEM_ABILITY] = whichItem
                call SetItemDroppable(whichItem, false)
            endif
        endif
    
        set whichAbility = null
    endfunction

    function SetStatUpDefData takes integer level, real data returns nothing
        call MHAbility_SetLevelDefDataReal('A0NR', level, ABILITY_LEVEL_DEF_DATA_DATA_A, data)
        call MHAbility_SetLevelDefDataReal('A0NR', level, ABILITY_LEVEL_DEF_DATA_DATA_B, data)
        call MHAbility_SetLevelDefDataReal('A0NR', level, ABILITY_LEVEL_DEF_DATA_DATA_C, data)
    endfunction

    function UnitAbility_Init takes nothing returns nothing
        set SpellEffectTrig = CreateTrigger()
        call TriggerRegisterAnyUnitEvent(SpellEffectTrig, EVENT_PLAYER_UNIT_SPELL_EFFECT)
        call TriggerAddCondition(SpellEffectTrig, Condition(function OnSpellEffect))

        set AddAbilityTrig = CreateTrigger()
        call TriggerAddCondition(AddAbilityTrig, Condition(function OnAbilityAdd))
        call MHAbilityAddEvent_Register(AddAbilityTrig)

        set RemoveAbilityTrig = CreateTrigger()
        call TriggerAddCondition(RemoveAbilityTrig, Condition(function OnAbilityRemove))
        call MHAbilityRemoveEvent_Register(RemoveAbilityTrig)

        set EndCooldownTrig = CreateTrigger()
        call MHAbilityEndCooldownEvent_Register(EndCooldownTrig)
        call TriggerAddCondition(EndCooldownTrig, Condition(function OnEndCooldown))

        set StartCooldownTrig = CreateTrigger()
        call MHAbilityStartCooldownEvent_Register(StartCooldownTrig)
        call TriggerAddCondition(StartCooldownTrig, Condition(function OnStartCooldown))

        // 黄点初始化
        call MHAbility_SetDefDataInt('A0NR', ABILITY_DEF_DATA_MAX_LEVEL , 8)
        call MHAbility_SetDefDataInt('A0NR', ABILITY_DEF_DATA_LEVEL_SKIP, 2)
        call SetStatUpDefData(1, 2 )
        call SetStatUpDefData(2, 5 )
        call SetStatUpDefData(3, 8 )
        call SetStatUpDefData(4, 10)
        call SetStatUpDefData(5, 13)
        call SetStatUpDefData(6, 15)
        call SetStatUpDefData(7, 17)
        call SetStatUpDefData(8, 20)
    endfunction

endlibrary
