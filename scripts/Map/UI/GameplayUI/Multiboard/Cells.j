// 多面板项目操作
function SetMultiboardItemText takes multiboard mb, integer c, integer r, string s returns nothing
	local multiboarditem mbt = null
	set mbt = MultiboardGetItem(mb, r -1, c -1)
	call MultiboardSetItemValue(mbt, s)
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction
// c = 列; r = 行
function SetMultiboardItemIcon takes multiboard mb, integer c, integer r, string s returns nothing
	local multiboarditem mbt = null
	set mbt = MultiboardGetItem(mb, r -1, c -1)
	call MultiboardSetItemIcon(mbt, s)
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction
function SetMultiboardItemStyle takes multiboard mb, integer c, integer r, boolean showValue, boolean showIcon returns nothing
	local multiboarditem mbt = null
	set mbt = MultiboardGetItem(mb, r -1, c -1)
	call MultiboardSetItemStyle(mbt, showValue, showIcon)
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction
function SetMultiboardItemValueColor takes multiboard mb, integer c, integer r, real V1X, real g, real b, real a returns nothing
	local multiboarditem mbt = null
	set mbt = MultiboardGetItem(mb, r -1, c -1)
	call MultiboardSetItemValueColor(mbt, PercentTo255(V1X), PercentTo255(g), PercentTo255(b), PercentTo255(100. -a))
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction
function SetMultiboardItemWidth takes multiboard mb, integer c, integer r, real w returns nothing
	local multiboarditem mbt = null
	set mbt = MultiboardGetItem(mb, r -1, c -1)
	call MultiboardSetItemWidth(mbt, w /  100 )
	call MultiboardReleaseItem(mbt)
	set mbt = null
endfunction
