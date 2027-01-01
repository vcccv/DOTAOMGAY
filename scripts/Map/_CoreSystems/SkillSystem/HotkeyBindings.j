library HotkeyBindings initializer Init requires ScepterUpgradeSystem
    // 只在同步初始化时分配表。玩家的默认值、本局改键和待写列表仅供本地 UI 使用。
    // 不以这些值决定技能授予、同步指令、触发器或计时器的创建。
    globals
        private hashtable bindings = InitHashtable()
        private constant integer LEARN_ID = 1
        private constant integer ALT_ID   = 2
        private constant integer ROOT_ID  = 3
        private constant integer DEFAULT_KEY = 100
        private constant integer CHAT_KEY    = 200
        constant integer HOTKEY_CHAT  = 0
        constant integer HOTKEY_CAST  = 1
        constant integer HOTKEY_LEARN = 2
        private boolean changed = false
        private integer count = 0
        private integer array ids
        private integer array fields
        private integer array previous
        private integer array desired
        private boolean array remember
    endglobals

    private function Link takes integer base, integer role, integer other returns nothing
        call SaveInteger(bindings, base, role, other)
        call SaveInteger(bindings, other, ROOT_ID, base)
    endfunction

    private function Init takes nothing returns nothing
        // 工程升级 DataC1 的第二个 ID。技能图标、学习按钮可以属于不同对象。
        call Link('A083', LEARN_ID, 'A40B')
        call Link('A065', LEARN_ID, 'A527')
        call Link('AEfn', LEARN_ID, 'A333')
        call Link('A21M', LEARN_ID, 'A21L')
        call Link('A1IQ', LEARN_ID, 'A524')
        call Link('A0AR', LEARN_ID, 'A2AI')
        call Link('A1YX', LEARN_ID, 'A331')
        call Link('A08Q', LEARN_ID, 'A08E')
        call Link('P247', LEARN_ID, 'A086')
        call Link('A10R', LEARN_ID, 'A32Z')
        call Link('AHfa', LEARN_ID, 'A303')
        call Link('A32E', LEARN_ID, 'A32Y')
        // 以下状态由工程升级切换，不经过 ToggleSkill。
        call Link('A1C0', ALT_ID, 'A418')
        call Link('A08Q', ALT_ID, 'A08c')
    endfunction

    function GetHotkeyLearnId takes integer base returns integer
        local integer id = LoadInteger(bindings, base, LEARN_ID)
        if id != 0 then
            return id
        endif
        return base
    endfunction

    function GetHotkeyActionId takes integer id returns integer
        local integer base
        local ToggleSkill toggle
        local integer upgrade
        if id == 0 then
            return 0
        endif
        set base = LoadInteger(bindings, id, ROOT_ID)
        if base != 0 then
            return base
        endif
        set upgrade = GetScepterUpgradeIndexById(id)
        if upgrade > 0 then
            return ScepterUpgrade_BaseId[upgrade]
        endif
        set toggle = ToggleSkill.GetIndexById(id)
        if toggle > 0 and toggle.IsAlternateId(id) then
            return toggle.baseId
        endif
        return id
    endfunction

    function BeginLocalHotkeyChange takes nothing returns nothing
        set count = 0
        set changed = false
    endfunction

    function LocalHotkeysChanged takes nothing returns boolean
        return changed
    endfunction

    private function AddField takes integer id, integer field, integer value, boolean chat returns nothing
        local integer current = GetAbilityIntegerFieldById(id, field)
        // 不给无键的被动图标、学习壳、关闭态增加命令。
        if current < 'A' or current > 'Z' then
            return
        endif
        if not HaveSavedInteger(bindings, id, DEFAULT_KEY + field) then
            call SaveInteger(bindings, id, DEFAULT_KEY + field, current)
        endif
        // 撤销固定格时先取本局的聊天改键，再回退到首次写入前的值。
        if value == 0 then
            set value = LoadInteger(bindings, id, CHAT_KEY + field)
            if value == 0 then
                set value = LoadInteger(bindings, id, DEFAULT_KEY + field)
            endif
        endif
        set count = count + 1
        set ids[count] = id
        set fields[count] = field
        set previous[count] = current
        set desired[count] = value
        set remember[count] = chat
    endfunction

    private function AddObject takes integer id, integer value, integer mode returns nothing
        if id == 0 then
            return
        endif
        if mode != HOTKEY_LEARN then
            call AddField(id, ABILITY_DEF_DATA_HOTKEY, value, mode == HOTKEY_CHAT)
            call AddField(id, ABILITY_DEF_DATA_UNHOTKEY, value, mode == HOTKEY_CHAT)
        endif
        if mode != HOTKEY_CAST then
            call AddField(id, ABILITY_DEF_DATA_RESEARCH_HOTKEY, value, mode == HOTKEY_CHAT)
        endif
    endfunction

    // 子技能由调用方按各自的参数追加。这里只联动同一个动作的不同形态。
    function QueueLocalHotkey takes integer abilityId, integer value, integer mode returns boolean
        local integer base = GetHotkeyActionId(abilityId)
        local integer start = count
        local integer upgrade
        local integer learning
        local ToggleSkill toggle
        if base == 0 or ((value < 'A' or value > 'Z') and (value != 0 or mode == HOTKEY_CHAT)) then
            return false
        endif
        call AddObject(base, value, mode)
        set learning = LoadInteger(bindings, base, LEARN_ID)
        call AddObject(learning, value, mode)
        set upgrade = GetScepterUpgradeIndexById(base)
        if upgrade > 0 and ScepterUpgrade_UpgradedId[upgrade] != base then
            call AddObject(ScepterUpgrade_UpgradedId[upgrade], value, mode)
        endif
        set toggle = ToggleSkill.GetIndexById(base)
        if toggle > 0 then
            call AddObject(toggle.GetAlternateId(), value, mode)
        endif
        call AddObject(LoadInteger(bindings, base, ALT_ID), value, mode)
        return count > start
    endfunction

    private function NewTitle takes string text, integer before, integer after returns string
        local string oldTag = "|cffffcc00" + Key2Str(before) + "|r"
        local string newTag = "|cffffcc00" + Key2Str(after) + "|r"
        if text == null or text == "" then
            return text
        endif
        // 只替换按键本身，保留等级、配色及游戏中动态改写的其他文字。
        set text = MHString_Replace(text, "[" + oldTag + "]", "[" + newTag + "]")
        return MHString_Replace(text, "(" + oldTag + ")", "(" + newTag + ")")
    endfunction

    private function UpdateTitle takes integer id, integer field, integer before, integer after returns nothing
        local integer level = 1
        local integer levels
        local integer tip = ABILITY_LEVEL_DEF_DATA_TIP
        local string text
        local string updated
        if field == ABILITY_DEF_DATA_RESEARCH_HOTKEY then
            set text = GetAbilityStringFieldById(id, ABILITY_DEF_DATA_RESEARCH_TIP)
            set updated = NewTitle(text, before, after)
            if updated != text then
                call SetAbilityStringFieldById(id, ABILITY_DEF_DATA_RESEARCH_TIP, updated)
            endif
            return
        endif
        if field == ABILITY_DEF_DATA_UNHOTKEY then
            set tip = ABILITY_LEVEL_DEF_DATA_UN_TIP
        endif
        set levels = GetAbilityIntegerFieldById(id, ABILITY_DEF_DATA_MAX_LEVEL)
        loop
            exitwhen level > levels
            set text = GetAbilityStringLevelFieldById(id, level, tip)
            set updated = NewTitle(text, before, after)
            if updated != text then
                call SetAbilityStringLevelFieldById(id, level, tip, updated)
            endif
            set level = level + 1
        endloop
    endfunction

    // 先校验整组写入。若任何键读回失败，恢复本批原值，不改标题和聊天记录。
    function CommitLocalHotkeys takes nothing returns boolean
        local integer i = 1
        loop
            exitwhen i > count
            if previous[i] != desired[i] then
                call SetAbilityIntegerFieldById(ids[i], fields[i], desired[i])
                if GetAbilityIntegerFieldById(ids[i], fields[i]) != desired[i] then
                    loop
                        call SetAbilityIntegerFieldById(ids[i], fields[i], previous[i])
                        set i = i - 1
                        exitwhen i == 0
                    endloop
                    return false
                endif
            endif
            set i = i + 1
        endloop
        set i = 1
        loop
            exitwhen i > count
            if remember[i] then
                call SaveInteger(bindings, ids[i], CHAT_KEY + fields[i], desired[i])
            endif
            if previous[i] != desired[i] then
                set changed = true
                call UpdateTitle(ids[i], fields[i], previous[i], desired[i])
            endif
            set i = i + 1
        endloop
        return true
    endfunction
endlibrary
