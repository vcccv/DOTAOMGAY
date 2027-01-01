//字体淡出 持续一秒
function SetTopMessageText_FadeOut takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer c = GetTriggerEvalCount(t)
	local integer frame = LoadInteger(HY, h, 0)
	if c > 40 then
		call TriggerEvaluate(LoadTriggerHandle(HY, h, 0)) //结束后运行一次父级触发器
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		call DzFrameSetAlpha(frame, 255 - R2I(6.375 * c)) //淡出
	endif
	set t = null
	return false
endfunction

function SetTopMessageText_CallBack takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer frame = LoadInteger(HY, h, 0)
	local trigger newtrg
	if not HaveSavedHandle(HY, h, 0) then 
	    set newtrg = CreateTrigger() //淡出触发器
    	call SaveTriggerHandle(HY, h, 0, newtrg) //存入父级触发器淡出结束后会运行本触发
    	set h = GetHandleId(newtrg)
    	call SaveInteger(HY, h, 0, frame) //frame
    	call SaveTriggerHandle(HY, h, 0, t) //存入触发器
    	call TriggerRegisterTimerEvent(newtrg, 0.025, true) //一秒回调40次
		call TriggerAddCondition(newtrg, Condition( function SetTopMessageText_FadeOut))
		set newtrg = null
	else
	 	//清除数据并隐藏Frame
    	call DzFrameSetText(frame, "" )
    	call DzFrameShow(frame, false)
    	call DzFrameSetAlpha(frame, 255)
		set TopMessageTextTrg[LoadInteger(HY, h, 1)] = null
    	call FlushChildHashtable(HY, h)
    	call DestroyTrigger(t)
	endif
	set t = null
	return false
endfunction

function SetTopMessageTextById takes string s, real time, integer i returns nothing
	local integer h
	set TopMessageTextTrg[i] = CreateTrigger()
	set h = GetHandleId(TopMessageTextTrg[i])
	call SaveInteger(HY, h, 0, UIFrame__Text[i])
	call SaveInteger(HY, h, 1, i)
	call DzFrameShow(UIFrame__Text[i], true)
	call DzFrameSetAlpha(UIFrame__Text[i], 255)
	call DzFrameSetText(UIFrame__Text[i], s )
	call TriggerRegisterTimerEvent(TopMessageTextTrg[i], time - 1, false) //-1 后的时间是淡化开始
	call TriggerAddCondition(TopMessageTextTrg[i], Condition( function SetTopMessageText_CallBack))
endfunction

function RemoveTopMsgTriggerByIndex takes integer i returns nothing
	local trigger t = TopMessageTextTrg[i]
	local integer h = GetHandleId(t)
	local integer frame = UIFrame__Text[i]
	local trigger newtrg
	if HaveSavedHandle(HY, h, 0) then
		set newtrg = LoadTriggerHandle(HY, h, 0)
		call FlushChildHashtable(HY, GetHandleId(newtrg))
		call DestroyTrigger(newtrg)
		set newtrg = null
	endif
	call DzFrameSetText(frame, "" )
	call DzFrameShow(frame, false)
	call DzFrameSetAlpha(frame, 255)
	call FlushChildHashtable(HY, h)
	call DestroyTrigger(t)
	set TopMessageTextTrg[i] = null
	set t = null
endfunction

//将其从队列中移除
function QueuedTopMsgRemoveByIndex takes integer i returns nothing
	local integer h 
	local integer frame
	local trigger newtrg
	local integer k = i + 1
	call RemoveTopMsgTriggerByIndex(i)
	loop
		set TopMessageTextTrg[i] = TopMessageTextTrg[k]
		//call BJDebugMsg(I2S(k) +"移动至"+I2S(i))
		if TopMessageTextTrg[i] != null then
			set h = GetHandleId(TopMessageTextTrg[i])
			call SaveInteger(HY, h, 0, UIFrame__Text[k])
			call SaveInteger(HY, h, 1, i)
			if HaveSavedHandle(HY, h, 0) then
				set newtrg = LoadTriggerHandle(HY, h, 0)
				call SaveInteger(HY, GetHandleId(newtrg), 0, UIFrame__Text[k])
			endif
		endif
		if TopMessageTextTrg[k] == null then
			call DzFrameSetText(UIFrame__Text[i], "" )
			call DzFrameSetAlpha(UIFrame__Text[i], 255)
			//call DzFrameShow(UIFrame__Text[i], false)
		else
			call DzFrameSetText(UIFrame__Text[i], DzFrameGetText(UIFrame__Text[k]) )
			call DzFrameSetAlpha(UIFrame__Text[i], DzFrameGetAlpha(UIFrame__Text[k]))
		endif
		set TopMessageTextTrg[k] = null
		exitwhen i == 5
		set i = i + 1
		set k = i + 1
	endloop
	set TopMessageTextTrg[k] = null
	set newtrg = null
endfunction

// 设置顶部消息
function SetTopMessageText takes string s, real time returns nothing
	local integer i = 5
	// ui系统重构之前的权宜之计
	call DisplayTimedTextToAllPlayer(AllPlayerForce, time, s)
	return
	if TopMessageTextTrg[6] != null then
		call QueuedTopMsgRemoveByIndex(1)
		call SetTopMessageTextById(s, time, 6)
		//call BJDebugMsg("将一移除队列并设置第六个")
		return
	endif
	loop
		if TopMessageTextTrg[i] != null and i != 6 then
			call SetTopMessageTextById(s, time, i + 1)
			return
		endif
		set i = i - 1
	exitwhen i == 0
	endloop
	call SetTopMessageTextById(s, time, 1)
	//call BJDebugMsg("设置第一个")
endfunction
