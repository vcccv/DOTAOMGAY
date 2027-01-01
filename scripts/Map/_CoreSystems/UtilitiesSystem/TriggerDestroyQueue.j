library TriggerDestroyQueue initializer TriggerDestroyQueue_Init requires TimerUtils, Table, ErrorMessage

    globals
        private constant real    DESTROY_DELAY = 60.
        private constant real    CHECK_INTERVAL = 15.
        private constant integer BATCH_SIZE = 128

        // 用 Table 保存队列，避免长局高峰超过 JASS 数组上限。
        private constant key QUEUED_TRIGGER
        private constant key DEADLINE
        private constant key SLOT_BY_ID
        private integer head = 0
        private integer tail = 0
        private timer cleanupTimer = null
    endglobals

    function AddTriggerToDestroyQueue takes trigger t returns nothing
        local integer id
        local integer slot
        if t == null then
            return
        endif

        set id = GetHandleId(t)
        set slot = Table[SLOT_BY_ID][id]
        if slot != 0 then
            if not IsTriggerEnabled(t) then
                return
            endif
            // 曾被重新启用，旧槽位作废，本次禁用重新计算延迟。
            call Table[QUEUED_TRIGGER].trigger.remove(slot)
        endif

        call DisableTrigger(t)
        set tail = tail + 1
        set Table[QUEUED_TRIGGER].trigger[tail] = t
        set Table[DEADLINE].real[tail] = GameTimer.GetElapsed() + DESTROY_DELAY
        set Table[SLOT_BY_ID][id] = tail
        call ThrowWarning(tail - head == 8001, "TriggerDestroyQueue", "AddTriggerToDestroyQueue", null, 0, "Queue size > 8000")
    endfunction

    private function OnUpdate takes nothing returns nothing
        local real now = GameTimer.GetElapsed()
        local real interval = CHECK_INTERVAL
        local integer limit = head + BATCH_SIZE
        local trigger t

        // 入队时间有序，遇到第一个未到期的槽位即可停止。
        loop
            exitwhen head == tail or head == limit
            exitwhen Table[DEADLINE].real[head + 1] >= now
            set head = head + 1
            set t = Table[QUEUED_TRIGGER].trigger[head]
            call Table[QUEUED_TRIGGER].trigger.remove(head)
            call Table[DEADLINE].real.remove(head)
            if t != null then
                call Table[SLOT_BY_ID].remove(GetHandleId(t))
                if not IsTriggerEnabled(t) then
                    call DestroyTrigger(t)
                endif
            endif
        endloop
        set t = null

        if head == tail then
            set head = 0
            set tail = 0
        elseif head == limit then
            // 同时到期的触发器分批处理，避免一次轮询占用过多执行预算。
            set interval = .03
        endif
        call TimerStart(cleanupTimer, interval, false, function OnUpdate)
    endfunction

    function TriggerDestroyQueue_Init takes nothing returns nothing
        if cleanupTimer == null then
            set cleanupTimer = CreateTimer()
            call TimerStart(cleanupTimer, CHECK_INTERVAL, false, function OnUpdate)
        endif
    endfunction

endlibrary

// 必须放在队列实现之后，保证 OnUpdate 调用原生 DestroyTrigger。
#define DestroyTrigger(t) AddTriggerToDestroyQueue(t)
