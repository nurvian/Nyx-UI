local Env = __require("Core/Env")

local RunService = Env.Services.RunService

local Spring = {
	Presets = {
		Snappy = { Frequency = 28, Damping = 1.0 },
		Smooth = { Frequency = 18, Damping = 1.0 },
		MacOpen = { Frequency = 17, Damping = 0.96 },
		MacClose = { Frequency = 22, Damping = 1.0 },
		FadeIn = { Frequency = 19, Damping = 1.0 },
		FadeOut = { Frequency = 24, Damping = 1.0 },
		DockPop = { Frequency = 20, Damping = 0.86 },
		Drag = { Frequency = 36, Damping = 1.0 },
		Pill = { Frequency = 22, Damping = 0.92 },
	},
}

local tracks = {}
local activeCount = 0
local loopConn = nil

local function resolveProfile(profileOrName)
	if type(profileOrName) == "string" and Spring.Presets[profileOrName] then
		return Spring.Presets[profileOrName]
	end
	if type(profileOrName) == "table" then
		return {
			Frequency = math.max(1, tonumber(profileOrName.Frequency) or 22),
			Damping = math.max(0.2, tonumber(profileOrName.Damping) or 1.0),
		}
	end
	return Spring.Presets.Snappy
end

local function stepChannel(x, v, target, freq, damp, dt)
	local offset = x - target
	local nextX, nextV

	if damp >= 0.999 then
		if damp <= 1.001 then
			local decay = math.exp(-freq * dt)
			local c = v + freq * offset
			nextX = target + (offset + c * dt) * decay
			nextV = (v - c * freq * dt) * decay
		else
			local za = -freq * damp
			local zb = freq * math.sqrt(damp * damp - 1)
			local z1 = za - zb
			local z2 = za + zb
			local e1 = math.exp(z1 * dt)
			local e2 = math.exp(z2 * dt)
			local c1 = (v - offset * z2) / (z1 - z2)
			local c2 = offset - c1
			nextX = target + c1 * e1 + c2 * e2
			nextV = c1 * z1 * e1 + c2 * z2 * e2
		end
	else
		local f = freq * damp
		local alpha = freq * math.sqrt(1 - damp * damp)
		local decay = math.exp(-f * dt)
		local cosA = math.cos(alpha * dt)
		local sinA = math.sin(alpha * dt)
		local c = (v + f * offset) / alpha
		nextX = target + decay * (offset * cosA + c * sinA)
		nextV = decay * ((c * alpha - offset * f) * cosA - (offset * alpha + c * f) * sinA)
	end

	if nextX ~= nextX or nextV ~= nextV then
		return target, 0
	end
	return nextX, nextV
end

local function decomposeValue(val)
	local t = typeof(val)
	if t == "number" then
		return "number", { val }, { 0.002 }, { 0.015 }
	elseif t == "UDim2" then
		return "UDim2", { val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset }, { 0.0004, 0.2, 0.0004, 0.2 }, { 0.004, 1.5, 0.004, 1.5 }
	elseif t == "Color3" then
		return "Color3", { val.R, val.G, val.B }, { 0.002, 0.002, 0.002 }, { 0.02, 0.02, 0.02 }
	elseif t == "Vector2" then
		return "Vector2", { val.X, val.Y }, { 0.15, 0.15 }, { 1.5, 1.5 }
	end
	return nil
end

local function composeValue(kind, c)
	if kind == "number" then
		return c[1]
	elseif kind == "UDim2" then
		return UDim2.new(c[1], c[2], c[3], c[4])
	elseif kind == "Color3" then
		return Color3.new(math.clamp(c[1], 0, 1), math.clamp(c[2], 0, 1), math.clamp(c[3], 0, 1))
	elseif kind == "Vector2" then
		return Vector2.new(c[1], c[2])
	end
	return nil
end

local function disconnectIfIdle()
	if activeCount <= 0 and loopConn then
		loopConn:Disconnect()
		loopConn = nil
		activeCount = 0
	end
end

local function removePropTrack(instMap, prop)
	local tr = instMap[prop]
	if tr then
		if tr.group then
			tr.group.cancelled = true
			tr.group = nil
		end
		instMap[prop] = nil
		activeCount = math.max(0, activeCount - 1)
	end
end

local function stepAll(rawDt)
	local dt = math.clamp(rawDt, 0.0001, 0.05)
	local completedCallbacks = {}

	for inst, instMap in pairs(tracks) do
		if typeof(inst) ~= "Instance" or inst.Parent == nil then
			for prop in pairs(instMap) do
				removePropTrack(instMap, prop)
			end
			tracks[inst] = nil
			continue
		end

		local anyLeft = false
		for prop, tr in pairs(instMap) do
			local settled = true
			for i = 1, #tr.cur do
				local nx, nv = stepChannel(tr.cur[i], tr.vel[i], tr.tgt[i], tr.freq, tr.damp, dt)
				if math.abs(nx - tr.tgt[i]) > tr.eps[i] or math.abs(nv) > tr.velEps[i] then
					settled = false
				else
					nx = tr.tgt[i]
					nv = 0
				end
				tr.cur[i] = nx
				tr.vel[i] = nv
			end

			local finalVal = composeValue(tr.kind, tr.cur)
			if finalVal ~= nil then
				pcall(function()
					inst[prop] = finalVal
				end)
			end

			if settled then
				local grp = tr.group
				tr.group = nil
				instMap[prop] = nil
				activeCount = math.max(0, activeCount - 1)
				if grp and not grp.cancelled then
					grp.remaining -= 1
					if grp.remaining <= 0 and type(grp.callback) == "function" then
						table.insert(completedCallbacks, grp.callback)
					end
				end
			else
				anyLeft = true
			end
		end

		if not anyLeft then
			tracks[inst] = nil
		end
	end

	disconnectIfIdle()

	for _, cb in ipairs(completedCallbacks) do
		task.spawn(cb)
	end
end

local function ensureLoop()
	if not loopConn and activeCount > 0 then
		loopConn = RunService.RenderStepped:Connect(stepAll)
	end
end

function Spring.Target(inst, profileOrName, goals, onComplete)
	if typeof(inst) ~= "Instance" or type(goals) ~= "table" then
		return
	end
	local prof = resolveProfile(profileOrName)
	local group = type(onComplete) == "function" and { remaining = 0, callback = onComplete, cancelled = false } or nil

	local instMap = tracks[inst]
	if not instMap then
		instMap = {}
	end

	local addedAny = false
	for prop, targetVal in pairs(goals) do
		local tgtKind, tgtChannels, eps, velEps = decomposeValue(targetVal)
		if not tgtKind then
			pcall(function()
				inst[prop] = targetVal
			end)
			continue
		end

		local existing = instMap[prop]
		local curChannels, velChannels
		if existing and existing.kind == tgtKind then
			curChannels = existing.cur
			velChannels = existing.vel
			if existing.group then
				existing.group.cancelled = true
				existing.group = nil
			end
		else
			local ok, rawCur = pcall(function()
				return inst[prop]
			end)
			local curKind, parsedCur = nil, nil
			if ok then
				curKind, parsedCur = decomposeValue(rawCur)
			end
			if curKind == tgtKind and parsedCur then
				curChannels = parsedCur
			else
				curChannels = table.clone(tgtChannels)
			end
			velChannels = table.create(#tgtChannels, 0)
			if not existing then
				activeCount += 1
			end
		end

		local alreadyAtTarget = true
		for i = 1, #tgtChannels do
			if math.abs(curChannels[i] - tgtChannels[i]) > eps[i] or math.abs(velChannels[i]) > velEps[i] then
				alreadyAtTarget = false
				break
			end
		end

		if alreadyAtTarget then
			if existing then
				instMap[prop] = nil
				activeCount = math.max(0, activeCount - 1)
			else
				activeCount = math.max(0, activeCount - 1)
			end
			pcall(function()
				inst[prop] = targetVal
			end)
			continue
		end

		instMap[prop] = {
			kind = tgtKind,
			cur = curChannels,
			vel = velChannels,
			tgt = tgtChannels,
			eps = eps,
			velEps = velEps,
			freq = prof.Frequency,
			damp = prof.Damping,
			group = group,
		}
		if group then
			group.remaining += 1
		end
		addedAny = true
	end

	if next(instMap) ~= nil then
		tracks[inst] = instMap
	else
		tracks[inst] = nil
	end

	if addedAny then
		ensureLoop()
	else
		disconnectIfIdle()
		if group and not group.cancelled and group.remaining == 0 then
			task.defer(group.callback)
		end
	end
end

function Spring.Stop(inst, propName)
	local instMap = tracks[inst]
	if not instMap then
		return
	end
	if propName ~= nil then
		removePropTrack(instMap, propName)
		if next(instMap) == nil then
			tracks[inst] = nil
		end
	else
		for prop in pairs(instMap) do
			removePropTrack(instMap, prop)
		end
		tracks[inst] = nil
	end
	disconnectIfIdle()
end

function Spring.Snap(inst, goals)
	if typeof(inst) ~= "Instance" or type(goals) ~= "table" then
		return
	end
	for prop, val in pairs(goals) do
		Spring.Stop(inst, prop)
		pcall(function()
			inst[prop] = val
		end)
	end
end

function Spring.IsActive()
	return activeCount > 0
end

function Spring.ActiveCount()
	return activeCount
end

function Spring.DestroyAll()
	for inst, instMap in pairs(tracks) do
		for prop in pairs(instMap) do
			removePropTrack(instMap, prop)
		end
		tracks[inst] = nil
	end
	activeCount = 0
	disconnectIfIdle()
end

return Spring
