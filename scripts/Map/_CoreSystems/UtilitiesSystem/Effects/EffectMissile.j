// 暂不考虑抛物线 仅做平面位移
function EffectMissileMoveCallBack takes nothing returns boolean
	local trigger trig = GetTriggeringTrigger()
	local integer h = GetHandleId( trig )
	local unit targetUnit = LoadUnitHandle( HY, h, 1 )
	local effect missileEffect = LoadEffectHandle( HY, h, 10 )
	local real targetX = GetUnitX( targetUnit )
	local real targetY = GetUnitY( targetUnit )
	local real missileX = EXGetEffectX( missileEffect )
	local real missileY = EXGetEffectY( missileEffect )
	local real radian = RadianBetweenXY( missileX, missileY, targetX, targetY )
	local real angle = radian
	local real speed = LoadReal( HY, h , 20 )

	if IsUnitInRangeXY( targetUnit, missileX, missileY, speed ) then
		call MHEffect_ResetMatrix( missileEffect )
		call MHEffect_SetYaw( missileEffect, angle )
		call MHEffect_SetPosition( missileEffect, targetX, targetY, LoadReal( HY, h, 22 ) + MHGame_GetAxisZ(missileX, missileY))
		call DestroyEffect( missileEffect )
		if LoadStr( HY, h, 30 ) != null then
			set Temp__ArrayUnit[0] = LoadUnitHandle( HY, h, 0 )
			set Temp__ArrayUnit[1] = targetUnit
			call ExecuteFunc( LoadStr( HY, h, 30 ) )
		endif
		call FlushChildHashtable( HY, h )
		call DestroyTrigger( trig )
	else
		set missileX = CoordinateX75( missileX + speed * Cos( radian ) )
		set missileY = CoordinateY75( missileY + speed * Sin( radian ) )
		// 移动过远重置特效 特效如果超出镜头中心 则不会渲染  > 1000 (实际不止)
		call MHEffect_ResetMatrix( missileEffect )
		call MHEffect_SetYaw( missileEffect, angle )
		call MHEffect_SetPosition( missileEffect, missileX, missileY, LoadReal( HY, h, 22 ) + MHGame_GetAxisZ(missileX, missileY) ) 

	endif

	set missileEffect = null
	set targetUnit = null
	set trig = null
	return false
endfunction

// 发射一个特效
function UnitLaunchesMissileToTarget takes unit whichUnit, unit targetUnit, string modelName, real speed, real arc, real height, string callback returns nothing
	local integer h = CreateTimerEventTrigger( 0.02, true, function EffectMissileMoveCallBack )
	local real startX = GetUnitX( whichUnit )
	local real startY = GetUnitY( whichUnit )
	local effect missileEffect = AddSpecialEffect( modelName, startX, startY )
	local real angle = AngleBetweenXY( startX, startY, GetUnitX( targetUnit ), GetUnitY( targetUnit ) )
	call SaveUnitHandle( HY, h, 0, whichUnit )
	call SaveUnitHandle( HY, h, 1, targetUnit )
	call SaveEffectHandle( HY, h, 10, missileEffect )

	call SaveReal( HY, h, 20, speed * 0.02 )
	call SaveReal( HY, h, 21, arc )
	call SaveReal( HY, h, 22, height )
	call SaveStr( HY, h, 23, modelName )
	call SaveStr( HY, h, 30, callback )

	call SaveReal( HY, h, 40, startX )
	call SaveReal( HY, h, 41, startY )

	call EXEffectMatRotateZ( missileEffect, angle )
	call EXSetEffectZ( missileEffect, height + EXGetEffectZ( missileEffect ) )
	set missileEffect = null
endfunction
