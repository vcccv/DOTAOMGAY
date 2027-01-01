// 模型缩放时间到期 删除Buff
function SetUnitModelScaleByDuration__Remove takes nothing returns boolean
	local trigger trig = GetTriggeringTrigger()
	local integer h = GetHandleId(trig)
	local unit whichUnit = LoadUnitHandle(HY, h, 1)
	local real fixScale
	local trigger addTrig = null
	local trigger reduceTrig = null
	local timer tempTimer = null
	// 缩放触发器
	set addTrig = LoadTriggerHandle( HY, h, 30 )
	set reduceTrig = LoadTriggerHandle( HY, h, 31 )
	if addTrig == null and reduceTrig == null then
		// 常规状态, 清空缩放和计时器
		set fixScale = LoadReal( HY, h, 20 )
		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) - fixScale )
		set tempTimer = LoadTimerHandle( HY, h, 41 )
		call FlushChildHashtable( HY, GetHandleId( tempTimer ) )
		call DestroyTimer( tempTimer )
	endif
	if addTrig != null then
		// 放大状态
		set fixScale = LoadReal( HY, GetHandleId( addTrig ), 0 )
		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) - fixScale )
		// 修正缩放 然后删除放大触发
		set tempTimer = LoadTimerHandle( HY, h, 41 )
		call FlushChildHashtable( HY, GetHandleId( tempTimer ) )
		call DestroyTimer( tempTimer )
		set tempTimer = null
		call FlushChildHashtable( HY, GetHandleId( addTrig ) )
		call DestroyTrigger( addTrig )
		set addTrig = null
	endif
	if reduceTrig != null then
		// 缩小状态
		set fixScale = LoadReal( HY, GetHandleId( reduceTrig ), 0 )
		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) - fixScale )
		// 修正缩放 然后删除缩小触发
		call FlushChildHashtable( HY, GetHandleId( reduceTrig ) )
		call DestroyTrigger( reduceTrig )
		set reduceTrig = null
	endif
	call DestroyTimer( LoadTimerHandle( HY, h, 40 ) ) // 持续时间计时器
	// 清除key
	call RemoveSavedHandle( ExtraHT, GetHandleId( whichUnit ), LoadInteger( HY, h, 10 ) )
	// debug call SingleDebug( "移除Buff 当前缩放" + R2S( GetUnitCurrentScale(whichUnit) ) + " key " + I2S( LoadInteger( HY, h, 10 ) ) + GetUnitName( whichUnit ) )
	call FlushChildHashtable( HY, h )
	call DestroyTrigger( trig )

	set trig = null
	set whichUnit = null

	return false
endfunction

// 减少模型大小
function SetUnitModelScaleReduce__CallBack takes nothing returns boolean
	local trigger t = GetTriggeringTrigger()
	local integer h = GetHandleId(t)
	local integer iEvalCount = GetTriggerEvalCount(t)
	local unit whichUnit = LoadUnitHandle(HY, h, 1)
	local real addScale = LoadReal( HY, h, 20 )
	local real currentScale = LoadReal(HY, h, 0 )
	if iEvalCount > 40 then
		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) )
		call FlushChildHashtable(HY, h)
		call DestroyTrigger(t)
	else
		set currentScale = currentScale - addScale
		call SaveReal( HY, h, 0, currentScale )
		call SetUnitCurrentScaleEx(whichUnit, GetUnitCurrentScale(whichUnit) - addScale)
	endif
	set t = null
	set whichUnit = null
	return false
endfunction

function SetUnitModelScaleReduce takes nothing returns nothing
	local timer expiredTimer = GetExpiredTimer()
	local integer h = GetHandleId( expiredTimer )
	local trigger reduceTrig = CreateTrigger()
	local real addScale = LoadReal( HY, h, 20 )
	local integer removeTrigId = LoadInteger( HY, h, 10 )
	local unit whichUnit = LoadUnitHandle( HY, h, 1 )

	call RemoveSavedHandle( HY, removeTrigId, 41 )
	call SaveTriggerHandle( HY, removeTrigId, 31, reduceTrig )
	call FlushChildHashtable( HY, h )
	call DestroyTimer( expiredTimer )
	set expiredTimer = null

	set h = GetHandleId( reduceTrig )
	call TriggerRegisterTimerEvent( reduceTrig, .025, true )
	call TriggerAddCondition( reduceTrig, Condition(function SetUnitModelScaleReduce__CallBack) )
	call SaveReal( HY, h, 20, addScale )
	call SaveReal( HY, h, 0, addScale * 40 )
	call SaveUnitHandle( HY, h, 1, whichUnit )

	set whichUnit = null
	set reduceTrig = null

endfunction

// 增加模型大小
function SetUnitModelScaleAdd__CallBack takes nothing returns boolean
	local trigger trig = GetTriggeringTrigger()
	local integer h = GetHandleId( trig )
	local integer iEvalCount = GetTriggerEvalCount( trig )
	local unit whichUnit = LoadUnitHandle( HY, h, 1 ) 
	local real addScale = LoadReal( HY, h, 20 )
	local real currentScale = LoadReal( HY, h, 0 )
	local timer durationTimer = null
	// 0.025 * 40   1秒内完成缩放
	if iEvalCount > 40 then
		// 缩放结束
		set durationTimer = CreateTimer()
		call TimerStart( durationTimer, LoadReal( HY, h, 21 ) - 2, false, function SetUnitModelScaleReduce )
		call SaveTimerHandle( HY, LoadInteger( HY, h, 10 ), 41, durationTimer ) // 将计时器存入移除触发器
		call RemoveSavedHandle( HY, LoadInteger( HY, h, 10 ), 30 )
		call SaveReal( HY, GetHandleId( durationTimer ), 20, LoadReal( HY, h, 20 ) ) // 存入变大缩放值
		call SaveInteger( HY, GetHandleId( durationTimer ), 10, LoadInteger( HY, h, 10 ) ) // 存入移除触发器句柄
		call SaveUnitHandle( HY, GetHandleId( durationTimer ), 1, whichUnit ) // 存入单位

		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) )
		call FlushChildHashtable( HY, h )
		call DestroyTrigger( trig )
		set durationTimer = null
	else
		set currentScale = currentScale + addScale
		call SaveReal( HY, h, 0, currentScale )
		call SetUnitCurrentScaleEx( whichUnit, GetUnitCurrentScale(whichUnit) + addScale )
	endif
	set trig = null
	set whichUnit = null
	return false
endfunction

// 缩放单位模型
// 添加Buff - 增大缩放 - 结束前1秒减小缩放 - 移除Buff
// 死亡或驱散 - 触发移除Buff触发器 
function AddUnitModelScalePercentByDuration takes unit whichUnit, real duration, real addScale, integer buffId, integer key returns nothing
	local trigger addTrig = null
	local integer h
	local real realScale = addScale * GetUnitModelScale(whichUnit)
	local real targetTime = duration + GetGameTime()
	local timer durationTimer = null
	local trigger removeTrig = null

	local real addValue = addScale * 0.025 // 计时器每次增加的数值
	// 是以基础模型大小的倍数增加
	if not HaveSavedHandle( ExtraHT, GetHandleId(whichUnit), key ) then
		// 没存触发器 添加效果

		set durationTimer = CreateTimer()
		set removeTrig = CreateTrigger()
		if duration > 3 then
			set addTrig = CreateTrigger()
			// 40 * 0.025 为 1秒缩放时间
			call TriggerRegisterTimerEvent( addTrig, .025, true )
			call TriggerAddCondition(addTrig, Condition(function SetUnitModelScaleAdd__CallBack))
			set h = GetHandleId( addTrig )
			call SaveInteger( HY, h, 10, GetHandleId( removeTrig ) ) // 存入移除触发器
			call SaveInteger( HY, h, 11, buffId )
			call SaveUnitHandle( HY, h, 1, whichUnit )
			call SaveReal( HY, h, 20, addValue * 1. ) // 计时器每次增加的缩放大小
			call SaveReal( HY, h, 21, duration ) // 持续时间
		else // 如果时间太短来不及变大变小, 那就直接瞬间改变
			call SetUnitScale(whichUnit, realScale, realScale, realScale)
		endif

		call TimerStart( durationTimer, duration, false, null )
		call TriggerRegisterTimerExpireEvent( removeTrig, durationTimer )
		call TriggerRegisterDeathEvent( removeTrig, whichUnit )
		call TriggerAddCondition( removeTrig, Condition(function SetUnitModelScaleByDuration__Remove) )

		// 传参
		set h = GetHandleId( removeTrig )
		call SaveUnitHandle( HY, h, 1, whichUnit )
		call SaveInteger( HY, h, 10, key )
		call SaveInteger( HY, h, 11, buffId )
		call SaveReal( HY, h, 20, addScale * 1. )
		//call SaveReal( HY, h, 21, targetTime )

		// ========================================
		call SaveTriggerHandle( HY, h, 30, addTrig )
		call SaveTimerHandle( HY, h, 40, durationTimer )

		// 将触发器绑定在单位身上
		call SaveTriggerHandle( ExtraHT, GetHandleId( whichUnit ), key, removeTrig )

		// debug call SingleDebug( "添加Buff 持续时间" + R2S( duration ) )
	else
		// 这个覆盖或者叠加之类的机制对缩放更改来说很尴尬
		// 想了一堆办法 最后决定还是不管缩放只管持续时间 毕竟暴雪原版嗜血也是这个尿性
		// debug call SingleDebug( "覆盖Buff 持续时间" + R2S( duration ) )
		set removeTrig = LoadTriggerHandle( ExtraHT, GetHandleId(whichUnit), key )
		set h = GetHandleId( removeTrig )
		set durationTimer = LoadTimerHandle( HY, h, 40 )
		if TimerGetRemaining( durationTimer ) < duration then
			// 如果buff的剩余时间 小于此次buff持续时间 就重置持续时间
			call TimerStart( durationTimer, duration, false, null )
			if HaveSavedHandle( HY, h, 41 ) then
				call TimerStart( LoadTimerHandle( HY, h, 41 ), duration - 2, false, function SetUnitModelScaleReduce )
			endif
		endif
	endif
	set removeTrig = null
	set durationTimer = null
endfunction
