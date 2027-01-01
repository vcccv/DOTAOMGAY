function YDWEId2S takes integer value returns string
	local string charMap = bj_AllString
	local string result = ""
	local integer remainingValue = value
	local integer charValue
	local integer byteno
	set byteno = 0
	loop
		set charValue = ModuloInteger(remainingValue, 256)
		set remainingValue = remainingValue / 256
		set result = SubString(charMap, charValue, charValue + 1) + result
		set byteno = byteno + 1
	exitwhen byteno == 4
	endloop
	return result
endfunction

function YDWES2Id takes string targetstr returns integer
	local string originstr = bj_AllString
	local integer strlength = StringLength(targetstr)
	local integer a = 0
	local integer b = 0
	local integer numx = 1
	local integer result = 0
	loop
	exitwhen b > strlength - 1
		set numx = R2I(Pow(256, strlength - 1 - b))
		set a = 1
		loop
		exitwhen a > 255
			if SubString(targetstr, b, b + 1) == SubString(originstr, a, a + 1) then
				set result = result + a * numx
				set a = 256
			endif
			set a = a + 1
		endloop
		set b = b + 1
	endloop
	return result
endfunction

function X5X takes string s returns integer
	if s == "a"then
		return  10
	elseif s == "b"then
		return  11
	elseif s == "c"then
		return  12
	elseif s == "d"then
		return  13
	elseif s == "e"then
		return  14
	elseif s == "f"then
		return  15
	else
		return S2I(s)
	endif
endfunction
function X6X takes string s returns integer
	return X5X(SubString(s, 0, 1))* 16 + X5X(SubString(s, 1, 2))
endfunction

function StringReplace takes string str, string old_str, string new_str returns string
	local string  tempS     = ""
	local integer i         = 0
	local string  sub
	local integer strLength = StringLength(str)
	local integer oldStrLen = StringLength(old_str)
	local boolean b 		= false
	loop
	exitwhen i + 1 > strLength
		set sub = SubString(str, i, i + oldStrLen)
		if sub != old_str or b then
			set tempS = tempS + SubString(str, i, i + 1)
			set i = i + 1
		else
			set tempS = tempS + new_str
			set i = i + oldStrLen
			set b = true
		endif
	endloop
	return tempS
endfunction
