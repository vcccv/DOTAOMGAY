
// 包含了HotkeySystem和HideCommandButton
library UnitInfoUpdate requires PlayerSettingsLib, HotkeyBindings, ObserverSentryWard

    globals
        private real UPDATE_TIME_OUT = 1.

        private integer array SkillBarButton
        private integer array ItemButton

        private integer array SkillBarCooldownText
        private integer array ItemBarCooldownText

        private integer array ItemBarLeftChargesFrame
        private integer array ItemBarLeftChargesString
        private integer array ItemBarLeftChargesTexture

        private boolean array IsLeftChargesVisible

        private key BASE_COMMAND_ORDER

        private integer array BaseCommandOriginalButtonX
        private integer array BaseCommandOriginalButtonY
        private integer array BaseCommandButtonDataList
        private integer MaxBaseCommandButtonData = 0

        private constant integer MAX_HIDE_BASE_COMMAND_BUTTON_COUNT = 4

        private boolean IsReplayMode = false
    endglobals

    function IsLocalBaseCommandOrder takes integer order returns boolean
        return Table[BASE_COMMAND_ORDER].boolean[order]
    endfunction
    // 商品的 order 是出售对象的 ID，绝不能当作技能字段写回。
    function IsShopCommandButton takes integer id returns boolean
        return id == 'Asel' or id == 'Asud' or id == 'Asei' or id == 'Asid' or id == 'Amai'
    endfunction

    private function SaveBaseCommandOrder takes integer order returns nothing
        set Table[BASE_COMMAND_ORDER].boolean[order] = true
    endfunction
    
    // CCommandButton + 0x190 = CCommandButtonData
    private function HaveSavedBaseCommandOrderButtonData takes integer order returns boolean
        return Table[BASE_COMMAND_ORDER].integer.has(order)
    endfunction
    private function SaveBaseCommandOrderButtonData takes integer order, integer commandButtonData returns integer
        if commandButtonData == 0 then
            return 0
        endif
        set MaxBaseCommandButtonData = MaxBaseCommandButtonData + 1
        set BaseCommandButtonDataList[MaxBaseCommandButtonData] = commandButtonData
        set Table[BASE_COMMAND_ORDER].integer[order] = commandButtonData
        return commandButtonData
    endfunction

    private function GetBaseCommandOrderButtonData takes nothing returns nothing
        local integer i
        local integer orderId

        if MaxBaseCommandButtonData >= MAX_HIDE_BASE_COMMAND_BUTTON_COUNT then
            return
        endif

        set i = 1
        loop
            exitwhen i > 12
            set orderId = MHUIData_GetCommandButtonOrderId(SkillBarButton[i])
            if IsLocalBaseCommandOrder(orderId) and orderId != ORDER_attack and not HaveSavedBaseCommandOrderButtonData(orderId) then
                call SaveBaseCommandOrderButtonData(orderId, ReadRealMemory(SkillBarButton[i] + 0x190))
            endif
            
            set i = i + 1
        endloop
    endfunction

    private function HideCommandButton takes integer i, boolean hideState returns nothing
        if BaseCommandButtonDataList[i] == 0 then
            return
        endif

        if hideState then
            set BaseCommandOriginalButtonX[i] = ReadRealMemory(BaseCommandButtonDataList[i] + 0x59C)
            set BaseCommandOriginalButtonY[i] = ReadRealMemory(BaseCommandButtonDataList[i] + 0x5A0)
            call WriteRealMemory(BaseCommandButtonDataList[i] + 0x59C, 0  )
            call WriteRealMemory(BaseCommandButtonDataList[i] + 0x5A0, -11)
        else
            call WriteRealMemory(BaseCommandButtonDataList[i] + 0x59C, BaseCommandOriginalButtonX[i])
            call WriteRealMemory(BaseCommandButtonDataList[i] + 0x5A0, BaseCommandOriginalButtonY[i])
        endif
    endfunction

    globals
        private boolean prevHide = false
    endglobals

    private function UpdateCommandBarHideState takes nothing returns nothing
        local integer i
        local boolean hideSetting = PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.HIDE_COMMAND_BUTTON)

        call GetBaseCommandOrderButtonData()

        if hideSetting != prevHide then
            set i = 1
            loop
                exitwhen i > MAX_HIDE_BASE_COMMAND_BUTTON_COUNT
    
                if BaseCommandButtonDataList[i] != 0 then
                    call HideCommandButton(i, hideSetting)
                endif
    
                set i = i + 1
            endloop

            // 如果成功获取了所有的命令按钮，才会更新上一次状态
            if MaxBaseCommandButtonData >= MAX_HIDE_BASE_COMMAND_BUTTON_COUNT then
                set prevHide = hideSetting
            endif
            call MHUnit_UpdateInfoBar(MHPlayer_GetSelectUnit())
        endif
    
    endfunction

    globals
        private integer array boundAction
        private integer array boundMode
        private integer array wantedAction
        private integer array wantedMode
        private integer array wantedKey
        private boolean updating = false
    endglobals

    // 当前面板才有固定格优先权。先收回离开面板的组，再设置新格，避免换位时互相清除。
    function RefreshLocalCommandHotkeys takes nothing returns nothing
        local integer i = 1
        local integer id
        local integer order
        local integer commandButton
        local unit selected = MHPlayer_GetSelectUnit()
        local boolean active = selected != null and selected != PickSkillDummyUnit[User.LocalId] and PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.ENABLE_HOTKEY_SYSTEM)
        local boolean redraw = false
        if updating then
            set selected = null
            return
        endif
        set updating = true
        if active and PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.CHANGE_KEY_ONLY_HERO) and not IsUnitType(selected, UNIT_TYPE_HERO) then
            set active = false
        endif
        loop
            exitwhen i > 12
            set wantedAction[i] = 0
            set wantedMode[i] = HOTKEY_CAST
            set commandButton = SkillBarButton[i]
            if active and commandButton != 0 and not MHFrame_IsHidden(commandButton) then
                set id = MHUIData_GetCommandButtonAbility(commandButton)
                set order = MHUIData_GetCommandButtonOrderId(commandButton)
                set wantedKey[i] = PlayerSettings.GetHotkey(i)
                if id == 'AHer' and order > 0xFFFFFF then
                    set id = order
                    set wantedMode[i] = HOTKEY_LEARN
                    set wantedKey[i] = PlayerSettings.GetLearnHotkey(i)
                elseif id == 'AHer' or IsShopCommandButton(id) or order == 0 or IsLocalBaseCommandOrder(order) then
                    set id = 0
                endif
                if id != 0 and wantedKey[i] >= 'A' and wantedKey[i] <= 'Z' then
                    set wantedAction[i] = GetHotkeyActionId(id)
                endif
            endif
            if boundAction[i] != 0 and (boundAction[i] != wantedAction[i] or boundMode[i] != wantedMode[i]) then
                call BeginLocalHotkeyChange()
                if QueueLocalHotkey(boundAction[i], 0, boundMode[i]) and CommitLocalHotkeys() then
                    set boundAction[i] = 0
                    set redraw = redraw or LocalHotkeysChanged()
                endif
            endif
            set i = i + 1
        endloop
        set i = 1
        loop
            exitwhen i > 12
            if wantedAction[i] != 0 and (boundAction[i] == 0 or (boundAction[i] == wantedAction[i] and boundMode[i] == wantedMode[i])) then
                call BeginLocalHotkeyChange()
                if QueueLocalHotkey(wantedAction[i], wantedKey[i], wantedMode[i]) and CommitLocalHotkeys() then
                    set boundAction[i] = wantedAction[i]
                    set boundMode[i] = wantedMode[i]
                    set redraw = redraw or LocalHotkeysChanged()
                endif
            endif
            set i = i + 1
        endloop
        if selected != null and redraw then
            call MHUnit_UpdateInfoBar(selected)
        endif
        set updating = false
        set selected = null
    endfunction

    public function OnTickExpired takes nothing returns nothing
        call RefreshLocalCommandHotkeys()
        if MHPlayer_GetSelectUnit() != null then
            call UpdateCommandBarHideState()
        endif
    endfunction

    globals
        private boolean CooldownPrevShow = true
    endglobals

    private function CreateNewChargesFrame takes integer i returns nothing
        if ItemBarLeftChargesFrame[i] != 0 then
            return
        endif
        set ItemBarLeftChargesFrame[i]  = MHFrame_CreateSimple("NewChargesFrame", ItemButton[i], i)
        set ItemBarLeftChargesString[i] = MHFrame_GetByName("NewChargesString", i)
        set ItemBarLeftChargesTexture[i] = MHFrame_GetByName("NewChargesTexture", i)
        call MHFrame_Hide(ItemBarLeftChargesFrame[i], false)
        call MHFrame_Hide(ItemBarLeftChargesFrame[i], true)
        //call MHFrame_SetLayoutLayer(ItemBarLeftChargesFrame[i], LAYOUT_LAYER_ARTWORK_OVERLAY)
        call MHFrame_ClearAllPoints(MHFrame_GetByName("NewChargesTexture", i))
        call MHFrame_SetRelativePoint(MHFrame_GetByName("NewChargesTexture", i), FRAMEPOINT_BOTTOMLEFT, ItemButton[i], FRAMEPOINT_BOTTOMLEFT, 0.0006, -0.0006)
    endfunction
        
    // 技能栏加物品栏冷却时间
    function UnitInfoUpdate_OnUpdate takes nothing returns nothing
        local integer i
        local boolean showSetting
        local integer itemTypeId
        local item    whichItem
        local unit    whichUnit
        if IsReplayMode then
            return
        endif

        // 更新物品栏第二充能UI
        set i = 1
        loop
            exitwhen i > 6
            set whichItem  = MHUIData_GetCommandButtonItem(ItemButton[i])
            set itemTypeId = GetItemTypeId(whichItem)
            
            //call BJDebugMsg(I2S(i) + "号是了itemTypeId：" + I2S(itemTypeId) + "handle:" + I2S(GetHandleId(whichItem)))
            if itemTypeId == ItemRealId[Item_ObserverWardStackable] then
                if not IsLeftChargesVisible[i] then
                    call MHFrame_Hide(ItemBarLeftChargesTexture[i], false)
                    call MHFrame_Hide(ItemBarLeftChargesString[i] , false)
                    call MHFrame_Hide(ItemBarLeftChargesFrame[i]  , false)
                    set IsLeftChargesVisible[i] = true
                endif
                call MHFrame_SetText(ItemBarLeftChargesString[i], I2S(GetSentryWardStack(whichItem)))
                //call BJDebugMsg(I2S(i) + "号是了Item_ObserverWardStackable" + I2S(GetSentryWardStack(whichItem)))
            elseif itemTypeId == ItemRealId[Item_SentryWardStackable] then
                if not IsLeftChargesVisible[i] then
                    call MHFrame_Hide(ItemBarLeftChargesTexture[i], false)
                    call MHFrame_Hide(ItemBarLeftChargesString[i] , false)
                    call MHFrame_Hide(ItemBarLeftChargesFrame[i]  , false)
                    set IsLeftChargesVisible[i] = true
                endif
                call MHFrame_SetText(ItemBarLeftChargesString[i], I2S(GetObserverWardStack(whichItem)))
                //call BJDebugMsg(I2S(i) + "号是了Item_SentryWardStackable" + I2S(GetObserverWardStack(whichItem)))
            else
                if IsLeftChargesVisible[i] then
                    call MHFrame_Hide(ItemBarLeftChargesTexture[i], true)
                    call MHFrame_Hide(ItemBarLeftChargesString[i] , true)
                    call MHFrame_Hide(ItemBarLeftChargesFrame[i]  , true)
                    set IsLeftChargesVisible[i] = false
                endif
            endif
            set i = i + 1
        endloop
        set whichItem = null

        set showSetting = PlayerSettings[User.LocalId].IsSettingEnable(PlayerSettings.SHOW_COMMAND_BUTTON_COOLDOWN)
        if showSetting != CooldownPrevShow then
            set i = 1
            loop
                exitwhen i > 12
                call MHFrame_Hide(SkillBarCooldownText[i], not showSetting)
                set i = i + 1
            endloop

            set i = 1
            loop
                exitwhen i > 6
                call MHFrame_Hide(ItemBarCooldownText[i], not showSetting)
                set i = i + 1
            endloop

            set CooldownPrevShow = showSetting
        endif

        if not CooldownPrevShow then
            return
        endif

        set i = 1
        loop
            exitwhen i > 12
            if not MHFrame_IsHidden(SkillBarCooldownText[i]) then
                call MHFrame_SetText(SkillBarCooldownText[i], I2S(R2I(MHUIData_GetCommandButtonCooldown(SkillBarButton[i])) + 1))
            endif
            set i = i + 1
        endloop
        
        set i = 1
        loop
            exitwhen i > 6
            if not MHFrame_IsHidden(ItemBarCooldownText[i]) then
                call MHFrame_SetText(ItemBarCooldownText[i], I2S(R2I(MHUIData_GetCommandButtonCooldown(ItemButton[i])) + 1))
            endif
            set i = i + 1
        endloop
    endfunction
    // 
    private function OnSelection takes nothing returns boolean
        local unit selectedUnitSync  = GetTriggerUnit()
        local unit selectedUnitASync = MHPlayer_GetSelectUnit()

        // 如果不是秒切 就尝试更新快捷键
        if selectedUnitSync == selectedUnitASync then
            call RefreshLocalCommandHotkeys()
        endif

        set selectedUnitSync  = null
        set selectedUnitASync = null
        return false
    endfunction

    function UnitInfoUpdateFrame_Init takes nothing returns nothing
        local integer    i

        local integer framePtr
        
        set i = 1
        loop
            exitwhen i > 12
            set SkillBarButton[i] = MHUI_GetSkillBarButton(i)

            set framePtr = MHUIData_GetCommandButtonCooldownFrame(SkillBarButton[i])
            
            set SkillBarCooldownText[i] = MHFrame_CreateEx("TEXT", "SkillBarCooldownText" + I2S(i), "", framePtr, 10, i)
            call MHFrame_SetTextShadowOff(SkillBarCooldownText[i], 0.0016, 0.0016)
            call MHFrame_SetFont(SkillBarCooldownText[i], "Fonts\\arheigb_bd.ttf", 0.016, 0)
            call MHFrame_SetTextAlign(SkillBarCooldownText[i], TEXT_VERTEX_ALIGN_CENTER, TEXT_HORIZON_ALIGN_CENTER)
            call MHFrame_SetAllPoints(SkillBarCooldownText[i], framePtr)
            call MHFrame_Hide(framePtr, true)

            set i = i + 1
        endloop

        set i = 1
        loop
            exitwhen i > 6
            set ItemButton[i] = MHUI_GetItemBarButton(i)

            set ItemBarLeftChargesFrame[i]   = MHFrame_CreateSimple("NewChargesFrame", ItemButton[i], i)
            set ItemBarLeftChargesTexture[i] = MHFrame_GetByName("NewChargesTexture", i)
            set ItemBarLeftChargesString[i]  = MHFrame_GetByName("NewChargesString", i)
            call MHFrame_ClearAllPoints(ItemBarLeftChargesTexture[i])
            call MHFrame_SetRelativePoint(ItemBarLeftChargesTexture[i], FRAMEPOINT_BOTTOMLEFT, ItemButton[i], FRAMEPOINT_BOTTOMLEFT, 0.0006, 0.0006)

            call MHFrame_ClearAllPoints(ItemBarLeftChargesString[i])
            call MHFrame_SetRelativePoint(ItemBarLeftChargesString[i], FRAMEPOINT_CENTER, ItemBarLeftChargesTexture[i], FRAMEPOINT_CENTER, 0, -0.00042)

            call MHFrame_Hide(ItemBarLeftChargesTexture[i], true)
            call MHFrame_Hide(ItemBarLeftChargesString[i] , true)
            call MHFrame_Hide(ItemBarLeftChargesFrame[i]  , true)
            set IsLeftChargesVisible[i] = false
            
            set framePtr = MHUIData_GetCommandButtonCooldownFrame(ItemButton[i])

            set ItemBarCooldownText[i] = MHFrame_CreateEx("TEXT", "ItemBarCooldownText" + I2S(i), "", framePtr, 10, i)
            call MHFrame_SetTextShadowOff(ItemBarCooldownText[i], 0.0016, 0.0016)
            call MHFrame_SetFont(ItemBarCooldownText[i], "Fonts\\arheigb_bd.ttf", 0.016, 0)
            call MHFrame_SetTextAlign(ItemBarCooldownText[i], TEXT_VERTEX_ALIGN_CENTER, TEXT_HORIZON_ALIGN_CENTER)
            call MHFrame_SetAllPoints(ItemBarCooldownText[i], framePtr)
            call MHFrame_Hide(framePtr, true)
            
            set i = i + 1
        endloop
    endfunction

    function HotkeysSystem_Init takes nothing returns nothing
        local trigger    trig = CreateTrigger()
        local integer    i

        call SimpleTick.CreateEx().Start(UPDATE_TIME_OUT, true, function OnTickExpired)

        set IsReplayMode = MHGame_IsReplay()

        // 移动
        call SaveBaseCommandOrder(ORDER_move)
        // 停止
        call SaveBaseCommandOrder(ORDER_stop)
        // 保持原位
        call SaveBaseCommandOrder(ORDER_holdposition)
        // 攻击
        call SaveBaseCommandOrder(ORDER_attack)
        // 巡逻
        call SaveBaseCommandOrder(ORDER_patrol)
        call TriggerAddCondition(trig, Condition(function OnSelection))
        
        set i = 1
        loop
            exitwhen i > 15
            call TriggerRegisterPlayerSelectionEventBJ(trig, Player(i), true)
            set i = i + 1
        endloop
    endfunction

endlibrary
