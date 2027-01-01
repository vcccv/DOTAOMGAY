scope CommandHandlers

    private function Error takes string message returns nothing
        call InterfaceErrorForPlayer(GetLocalPlayer(), message)
    endfunction

    private function Position takes integer limit returns integer
        local string arg = GetChatCommandArgAt(1)
        local integer i = S2I(arg)
        if i < 1 or i > limit or I2S(i) != arg then
            call Error("请输入 1 到 " + I2S(limit) + " 之间的整数。")
            return 0
        endif
        return i
    endfunction

    // 所有参数先入本机待写列表。# 和没提供的末尾参数都保持原样。
    private function Change takes integer index, integer action returns nothing
        local integer total = GetChatCommandArgsCount()
        local integer children = 0
        local integer i = 2
        local integer value
        local integer id
        local string arg
        local string changed = ""
        local SubAbility sb
        local boolean valid
        if index > 0 then
            set children = GetSkillSubAbilityCountByIndex(index)
        endif
        if action == 'A2E5' then
            // 神杖的第二轮是独立按钮，不改变偷取技能等玩法使用的子技能注册。
            set children = 1
        endif
        if total < 2 or total > 2 + children then
            call Error("请输入主键，后面最多可跟 " + I2S(children) + " 个子技能键。用 # 跳过。")
            return
        endif
        call BeginLocalHotkeyChange()
        loop
            exitwhen i > total
            set arg = GetChatCommandArgAt(i)
            if arg != "#" then
                set value = Str2Key(arg)
                if value == 0 then
                    call Error("快捷键只能是单个英文字母。整条指令未生效。")
                    return
                endif
                set id = action
                if i == 2 then
                    set valid = QueueLocalHotkey(id, value, HOTKEY_CHAT)
                elseif action == 'A2E5' then
                    set id = 'A43Q'
                    set valid = QueueLocalHotkey(id, value, HOTKEY_CHAT)
                else
                    set sb = GetSkillSubAbilityByIndex(index, i - 2)
                    set id = sb.abilityId
                    set valid = sb != 0
                    loop
                        exitwhen sb == 0
                        if not QueueLocalHotkey(sb.abilityId, value, HOTKEY_CHAT) then
                            set valid = false
                        endif
                        set sb = sb.next
                    endloop
                endif
                if not valid then
                    call Error("该按钮没有可改的快捷键。整条指令未生效。")
                    return
                endif
                if action == 'A10R' and i == 3 then
                    set changed = changed + " 吞噬的第一个子技能[|cffffcc00" + Key2Str(value) + "|r]"
                else
                    set changed = changed + " " + GetObjectName(id) + "[|cffffcc00" + Key2Str(value) + "|r]"
                endif
            endif
            set i = i + 1
        endloop
        if changed == "" then
            call Error("已跳过所有按钮，快捷键保持不变。")
            return
        endif
        if not CommitLocalHotkeys() then
            call Error("快捷键写入失败，已撤销本次改动。")
            return
        endif
        call RefreshLocalCommandHotkeys()
        if index > 0 then
            call RefreshLocalSkillPreview(index)
            call CheckAbilityHotkeyConflictsByIndex(index)
        else
            call CheckLocalChildConflicts(action)
        endif
        if MHPlayer_GetSelectUnit() != null then
            call MHUnit_UpdateInfoBar(MHPlayer_GetSelectUnit())
        endif
        call DisplayTextToPlayer(GetLocalPlayer(), 0, 0, "本局快捷键" + changed + "。已指定的固定格优先。")
    endfunction

    function ChatCommand_SetAbilityHotkeyBySlot takes nothing returns nothing
        local player p = GetTriggerPlayer()
        local integer slot
        local integer index
        if p != GetLocalPlayer() then
            return
        endif
        set slot = Position(4 + ExtraSkillsCount)
        if slot == 0 then
            return
        endif
        set index = GetPlayerSkillIndexBySolt(p, slot)
        if index < 1 or index > MaxHeroSkillsNumber or HeroSkill_BaseId[index] == 0 then
            call Error("该技能尚未选择。可用 -si 查看编号。")
            return
        endif
        call Change(index, HeroSkill_BaseId[index])
    endfunction

    private function ChangeButton takes unit selected, integer commandButton returns nothing
        local integer id
        local integer index
        local integer action
        if selected == null or commandButton == 0 or MHFrame_IsHidden(commandButton) then
            call Error("请先选中单位和有效按钮。")
            return
        endif
        set id = MHUIData_GetCommandButtonAbility(commandButton)
        if id == 0 then
            call Error("此位置没有技能。按钮从左往右，底排 1～4，中排 5～8，顶排 9～12。")
            return
        endif
        if id >= 'ZT00' and id <= 'ZT03' then
            set index = LocalPreviewSkillIndex(id)
            if index == 0 then
                call Error("此选技预览已失效，请重新打开酒馆。")
                return
            endif
            call Change(index, HeroSkill_BaseId[index])
            return
        endif
        if selected == PickSkillDummyUnit[GetPlayerId(GetLocalPlayer())] or id == 'AHer' or IsShopCommandButton(id) or (id >= 'ZT10' and id <= 'ZT13') or IsUnitShop(selected) then
            call Error("请选择可施放的技能按钮或酒馆技能预览。")
            return
        endif
        if GetOwningPlayer(selected) != GetLocalPlayer() and not GetPlayerAlliance(GetOwningPlayer(selected), GetLocalPlayer(), ALLIANCE_SHARED_CONTROL) then
            call Error("请选择自己可以控制的单位。")
            return
        endif
        if MHUIData_GetCommandButtonOrderId(commandButton) == 0 or IsLocalBaseCommandOrder(MHUIData_GetCommandButtonOrderId(commandButton)) or GetUnitAbilityLevel(selected, id) <= 0 or GetAbilityHotkeyById(id) == 0 then
            call Error("该位置没有可以改键的技能。")
            return
        endif
        set action = GetHotkeyActionId(id)
        set index = GetSkillIndexByBaseId(action)
        call Change(index, action)
    endfunction

    function ChatCommand_SetSkillHotkeyByIndex takes nothing returns nothing
        local integer slot
        if GetTriggerPlayer() != GetLocalPlayer() then
            return
        endif
        set slot = Position(12)
        if slot > 0 then
            call ChangeButton(MHPlayer_GetSelectUnit(), MHUI_GetSkillBarButtonEx(ModuloInteger(slot - 1, 4), 2 - ((slot - 1) / 4)))
        endif
    endfunction
endscope
