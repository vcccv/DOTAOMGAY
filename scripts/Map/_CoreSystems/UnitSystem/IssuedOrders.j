function UPV takes unit u, string s returns nothing
	call SaveStr(OtherHashTable, GetHandleId(u),'ORDR', s)
endfunction
function UQV takes unit u returns boolean
	return LoadBoolean(OtherHashTable, GetHandleId(u),'ORDR')
endfunction
function USV takes unit u, integer UTV, real x, real y returns boolean
	local boolean b
	call SaveBoolean(OtherHashTable, GetHandleId(u),'ORDR', true)
	set b = IssuePointOrderById(u, UTV, x, y)
	call SaveBoolean(OtherHashTable, GetHandleId(u),'ORDR', false)
	return b
endfunction

// 立即停止一次单位的动作
function EXStopUnit takes unit u returns nothing
	call EXPauseUnit(u, true)
	call IssueImmediateOrderById(u, 851972)
	call EXPauseUnit(u, false)
endfunction
