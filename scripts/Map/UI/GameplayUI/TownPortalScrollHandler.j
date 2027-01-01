library TownPortalScrollHandler requires Communication, TownPortalScrollFrame, UnitAbility
    
    globals
        constant integer TOWN_PORTAL_SCROLL_ABILITY_ID = 'A1R5'
        private key CHARGES
    endglobals

    private function GetHotkey takes nothing returns integer
        return PlayerSettings.GetTownPortalScrollHotkey()
    endfunction

    function GetUnitTownPortalScrollCooldown takes unit whichUnit returns real
        return GetUnitAbilityCooldown(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID)
    endfunction
    function SetUnitTownPortalScrollCooldown takes unit whichUnit, real cooldown returns nothing
        call SetUnitAbilityCooldown(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, cooldown)
    endfunction

    function SetUnitTownPortalScrollLevel takes unit whichUnit, integer level returns nothing
        call SetUnitAbilityLevel(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, level)
    endfunction

    function GetUnitTownPortalScrollCharges takes unit whichUnit returns integer
        return Table[GetHandleId(whichUnit)].integer[CHARGES]
    endfunction
    function SetUnitTownPortalScrollCharges takes unit whichUnit, integer charges returns nothing
        local integer oldCharges = GetUnitTownPortalScrollCharges(whichUnit)

        if oldCharges > 0 and charges == 0 then
            call UnitDisableAbility(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, false)
        elseif oldCharges == 0 and charges > 0 then
            call UnitEnableAbility(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, false)
        endif
        
        set Table[GetHandleId(whichUnit)].integer[CHARGES] = charges
    endfunction
    function UnitAddTownPortalScrollCharges takes unit whichUnit, integer charges returns nothing
        call SetUnitTownPortalScrollCharges(whichUnit, GetUnitTownPortalScrollCharges(whichUnit) + charges)
    endfunction
    function UnitSubTownPortalScrollCharges takes unit whichUnit, integer charges returns nothing
        call SetUnitTownPortalScrollCharges(whichUnit, GetUnitTownPortalScrollCharges(whichUnit) - charges)
    endfunction

    function UnitAddTownPortalScrollAbility takes unit whichUnit returns nothing
        local integer pid = GetPlayerId(GetOwningPlayer(whichUnit))

        // 英雄，或熊灵
        if IsHeroUnitId(GetUnitTypeId(whichUnit)) or IsUnitSpiritBear(whichUnit) then
            if UnitAddPermanentAbility(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID) then
                call MHAbility_FlagOperator(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, FLAG_OPERATOR_ADD, 0x20)
                call MHAbility_SetCastpoint(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, 0.)
                call MHAbility_SetBackswing(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, 0.)
                // 开局先禁用
                call UnitDisableAbility(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, false)
            endif
        endif
    endfunction

    // 没有安全判定的版本，用于给ItemHolder添加
    function UnitAddTownPortalScrollAbilityUnSafe takes unit whichUnit returns nothing
        local integer pid = GetPlayerId(GetOwningPlayer(whichUnit))

        if UnitAddPermanentAbility(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID) then
            call MHAbility_FlagOperator(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, FLAG_OPERATOR_ADD, 0x20)
            call MHAbility_SetCastpoint(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, 0.)
            call MHAbility_SetBackswing(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, 0.)
            // 开局先禁用
            call UnitDisableAbility(whichUnit, TOWN_PORTAL_SCROLL_ABILITY_ID, false)
        endif
    endfunction

    private function GetSelfCastX takes unit trigUnit returns real
        local real x
        if IsPlayerSentinel(GetOwningPlayer(trigUnit)) then
            set x = GetRectCenterX(gg_rct_SentinelRevivalPoint)
        else
            set x = GetRectCenterX(gg_rct_ScourgeRevivalPoint)
        endif
        return x
    endfunction
    private function GetSelfCastY takes unit trigUnit returns real
        local real y
        if IsPlayerSentinel(GetOwningPlayer(trigUnit)) then
            set y = GetRectCenterY(gg_rct_SentinelRevivalPoint)
        else
            set y = GetRectCenterY(gg_rct_ScourgeRevivalPoint)
        endif
        return y
    endfunction

    private function CanUseLocalScroll takes unit selectedUnit returns boolean
        if selectedUnit == null or GetUnitTownPortalScrollCharges(selectedUnit) <= 0 then
            return false
        endif
        return GetOwningPlayer(selectedUnit) == GetLocalPlayer() or GetPlayerAlliance(GetOwningPlayer(selectedUnit), GetLocalPlayer(), ALLIANCE_SHARED_CONTROL)
    endfunction

    // 点击按钮和再次按键共用同一处选点、距离和排队判断。
    private function TownPortalScroll_SelfCast takes unit selectedUnit returns nothing
        local real x = GetSelfCastX(selectedUnit)
        local real y = GetSelfCastY(selectedUnit)
        local integer flag = LOCAL_ORDER_FLAG_ALONE + LOCAL_ORDER_FLAG_ITEM
        if IsUnitInRangeXY(selectedUnit, x, y, 1500.) then
            call SendErrorMessage("已经在泉水范围内")
            return
        endif
        if MHMsg_IsKeyDown(OSKEY_SHIFT) then
            set flag = flag + LOCAL_ORDER_FLAG_QUEUE
        endif
        if GetUnitAbilityLevel(selectedUnit, TOWN_PORTAL_SCROLL_ABILITY_ID) == 1 then
            call MHMsg_SendSelectorOrder(x, y, ORDER_massteleport, flag)
        else
            call MHMsg_SendIndicatorOrder(null, x, y, ORDER_massteleport, flag)
        endif
        call MHUI_PlayNativeSound("InterfaceClick")
    endfunction

    function TownPortalScrollHandler_OnKeyDownASync takes integer pressedKey returns boolean
        local unit selectedUnit
        if pressedKey != GetHotkey() or GetHotkey() == -1 then
            return false
        endif
        set selectedUnit = MHPlayer_GetSelectUnit()
        if not CanUseLocalScroll(selectedUnit) then
            set selectedUnit = null
            return false
        endif
        call MHEvent_SetKey(-1)
        if MHMsg_IsIndicatorOn(INDICATOR_TYPE_TARGET_MODE) and MHUIData_GetTargetModeAbility() == TOWN_PORTAL_SCROLL_ABILITY_ID then
            call TownPortalScroll_SelfCast(selectedUnit)
        else
            call MHMsg_CallTargetMode(TOWN_PORTAL_SCROLL_ABILITY_ID, ORDER_massteleport, 0x100002)
            call MHUI_PlayNativeSound("InterfaceClick")
        endif
        set selectedUnit = null
        return true
    endfunction

    function TownPortalScrollButtonOnClickASync takes nothing returns nothing
        local unit    selectedUnit
        local integer charges

        if MHEvent_GetKey() != MOUSE_BUTTON_TYPE_LEFT then
            return
        endif

        if SettingsPanelBlocksGameplayInput() then
            return
        endif

        set selectedUnit = MHPlayer_GetSelectUnit()
        if selectedUnit == null then
            return
        endif

        set charges = GetUnitTownPortalScrollCharges(selectedUnit)
        if MHMsg_IsKeyDown(OSKEY_ALT) then
            // 选中商店时
            if MHUnit_GetShopTarget(selectedUnit, GetLocalPlayer()) != null then
                set selectedUnit = MHUnit_GetShopTarget(selectedUnit, GetLocalPlayer())
            endif
            call Communication_OnTownPortalScrollPing(selectedUnit, GetUnitAbility(selectedUnit, TOWN_PORTAL_SCROLL_ABILITY_ID), charges)
        elseif not CanUseLocalScroll(selectedUnit) then
            set selectedUnit = null
            return
        elseif MHUIData_GetTargetModeAbility() == TOWN_PORTAL_SCROLL_ABILITY_ID and MHMsg_IsIndicatorOn(INDICATOR_TYPE_TARGET_MODE) then
            call TownPortalScroll_SelfCast(selectedUnit)
        else
            call MHUI_PlayNativeSound("InterfaceClick")
            if GetUnitAbilityLevel(selectedUnit, TOWN_PORTAL_SCROLL_ABILITY_ID) == 1 then
                // ABILITY_CAST_TYPE_POINT + ABILITY_CAST_TYPE_ALONE
                call MHMsg_CallTargetMode(TOWN_PORTAL_SCROLL_ABILITY_ID, ORDER_massteleport, 0x100002)
            else
                // ABILITY_CAST_TYPE_POINT + ABILITY_CAST_TYPE_TARGET + ABILITY_CAST_TYPE_ALONE
                call MHMsg_CallTargetMode(TOWN_PORTAL_SCROLL_ABILITY_ID, ORDER_massteleport, 0x100006)
            endif
        endif
        set selectedUnit = null
    endfunction
    
    function TownPortalScroll_Update takes nothing returns nothing
        local unit    selectedUnit      = MHPlayer_GetSelectUnit()
        local unit    sourceUnit        = null
        local ability townPortalAbility = null
        local integer charges
        local integer manaCost
        local boolean control
        
        if MHUnit_GetShopTarget(selectedUnit, GetLocalPlayer()) != null then
            set sourceUnit = MHUnit_GetShopTarget(selectedUnit, GetLocalPlayer())
        else
            set sourceUnit = selectedUnit
        endif
        if GetUnitAbilityLevel(sourceUnit, TOWN_PORTAL_SCROLL_ABILITY_ID) > 0 then
            if not IsTownPortalScrollFrameVisible() then
                call ShowTownPortalScrollFrame(true)
            endif

            set control = GetPlayerAlliance(GetOwningPlayer(sourceUnit), GetLocalPlayer(), ALLIANCE_SHARED_CONTROL)  

            set townPortalAbility = GetUnitAbility(sourceUnit, TOWN_PORTAL_SCROLL_ABILITY_ID)
            set manaCost = GetAbilityManaCost(townPortalAbility)
            set charges  = GetUnitTownPortalScrollCharges(sourceUnit)
            call TownPortalScrollFrameUpdateToolTip(townPortalAbility)
            call EnableShowTownPortalScrollButton(control and charges > 0 and sourceUnit == selectedUnit)
            if control then
                call SetTownPortalScrollCooldownRemaining(GetAbilityCooldown(townPortalAbility), GetAbilityCooldownRemaining(townPortalAbility))
                call SetTownPortalScrollButtonRequireManaState(GetUnitState(sourceUnit, UNIT_STATE_MANA) < manaCost)
            else
                call SetTownPortalScrollCooldownRemaining(0, 0)
                call SetTownPortalScrollButtonRequireManaState(false)
            endif
            call SetTownPortalScrollCharges(charges)
            set townPortalAbility = null
        elseif IsTownPortalScrollFrameVisible() then
            call ShowTownPortalScrollFrame(false)
        endif

        set sourceUnit   = null
        set selectedUnit = null
    endfunction

    function TownPortalScrollHandler_Init takes nothing returns nothing
        call GetTownPortalScrollButton().RegisterEventByCode(EVENT_ID_FRAME_MOUSE_CLICK, function TownPortalScrollButtonOnClickASync, false)
    endfunction

endlibrary
