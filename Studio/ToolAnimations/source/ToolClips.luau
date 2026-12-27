-- Key poses for every tool animation, baked by ToolAnimBuilder.
-- Positions are studs from the HumanoidRootPart (-Z forward, +X right, ground y = -3).
-- waist / head / hipRot are degrees: X minus = lean forward, Y plus = turn left.
return function(Builder, Config)
	local V = Vector3.new
	local T = Builder.tool
	local Action = Enum.AnimationPriority.Action
	local Action2 = Enum.AnimationPriority.Action2
	local Movement = Enum.AnimationPriority.Movement
	local REST = T(V(1.45, -0.98, -0.05), V(0, 0, -1), V(0, -1, 0))
	local ZERO = V(0, 0, 0)
	local RELAXED = { V(4, 0, -5), V(14, 0, 0) }
	local cfgOf = {}
	for _, c in Config do cfgOf[c.Model] = c end

	local function torso(waist)
		return CFrame.new(0, -0.5997, 0) * CFrame.fromEulerAnglesYXZ(math.rad(waist.X), math.rad(waist.Y), math.rad(waist.Z)) * CFrame.new(0, 0.849, 0)
	end
	local function holsterAt(cfg, waist)
		if cfg.Slot == "Back" then return torso(waist) * cfg.Holster end
		return CFrame.new(0, -0.8, 0) * cfg.Holster
	end
	local function copy(key, changes)
		local k = table.clone(key)
		for n, v in changes do k[n] = v end
		return k
	end

	local function drawClips(name, cfg, idle, grab, mids)
		-- mids: { fraction of the way from grab to idle, key }
		local total = cfg.GrabTime + cfg.StowTime
		local rest = { t = 0, tool = REST }
		local keys = { rest, copy(grab, { t = cfg.GrabTime, fixed = true }) }
		local back = { copy(rest, { t = total }), copy(grab, { t = cfg.StowTime, ease = "out", fixed = true }) }
		for i, m in mids do
			local at = cfg.GrabTime + cfg.StowTime * m[1]
			table.insert(keys, copy(m[2], { t = at, ease = i == 1 and "in" or "linear" }))
			table.insert(back, copy(m[2], { t = total - at, ease = i == #mids and "in" or "linear" }))
		end
		table.insert(keys, copy(idle, { t = total, ease = "out" }))
		table.insert(back, copy(idle, { t = 0 }))
		table.sort(back, function(a, b) return a.t < b.t end)
		return { name = name .. "_Equip", priority = Action2, smooth = { cfg.GrabTime }, markers = { Grab = cfg.GrabTime }, keys = keys },
			{ name = name .. "_Unequip", priority = Action2, smooth = { cfg.StowTime }, markers = { Stow = cfg.StowTime }, keys = back }
	end

	local function idleClip(name, idle, length, extra)
		local breathe = copy(idle, { t = length / 2,
			tool = CFrame.new(0.02, 0.05, 0.02) * idle.tool * CFrame.Angles(math.rad(2.5), 0, math.rad(1.5)),
			waist = (idle.waist or ZERO) + V(-1.4, 1, 0), head = (idle.head or ZERO) + V(1.2, -1, 0) })
		local clip = { name = name .. "_Idle", loop = true, priority = Movement, keys = { copy(idle, { t = 0 }), breathe, copy(idle, { t = length }) } }
		for k, v in extra or {} do clip[k] = v end
		return clip
	end

	local Clips = {}

	---------------------------------------------------------------- axes

	local STANCE = { V(-0.2, 0, -0.5), V(0.2, 0, 0.35) }
	local WIDE = { V(-0.45, 0, -0.25), V(0.45, 0, 0.1) }
	local function A(t, pos, up, front, more)
		local k = more or {}
		k.t, k.tool = t, T(pos, up, front)
		return k
	end
	local function under(d) return CFrame.new(0, -d, 0) end

	local function axe(name, idle, swing, markers, idleLength)
		local cfg = cfgOf[name]
		local turn = V(4, -14, -4)
		local grab = { tool = holsterAt(cfg, turn), waist = turn, head = V(-4, -14, 0), pole = V(0.7, 1, 0.35), leftFree = { V(-12, 0, -10), V(22, 0, 0) } }
		local pull = { tool = T(V(1.25, 1.95, 0.35), V(-0.1, -0.75, 0.65), V(-0.3, 0.6, 0.7)), waist = V(6, -8, -3), head = V(-3, -8, 0), pole = V(1, 0.5, 0.3) }
		local over = { tool = T(V(1.5, 1.35, -0.75), V(0, 0.8, 0.6), V(0, 0.6, -0.8)), waist = V(-3, 4, 0), pole = V(1, -0.6, 0.3) }
		local equip, unequip = drawClips(name, cfg, idle, grab, { { 0.3, pull }, { 0.6, over } })
		local keys = { copy(idle, { t = 0 }) }
		for _, k in swing do table.insert(keys, k.tool and k or copy(idle, k)) end
		Clips[name] = { idleClip(name, idle, idleLength or 2.8), equip, unequip,
			{ name = name .. "_Swing", priority = Action, stance = true, markers = markers, keys = keys } }
	end

	local SIDE = A(0, V(1.5, -0.72, -0.45), V(-0.12, 0.25, -1), V(0, -1, -0.2), { leftFree = RELAXED })

	-- Twig: light one-handed hatchet chop, quick and a bit scrappy
	axe("TwigAxe", SIDE, {
		A(0.19, V(1.75, 1.3, 0.1), V(0.45, 0.75, 0.55), V(-0.3, 0.6, -0.7), { waist = V(4, -24, 0), head = V(-2, 20, 0), pole = V(1, -0.6, 0.6), leftFree = { V(18, 0, -16), V(35, 0, 0) }, hip = V(0.05, -0.05, 0.05), hipRot = V(0, -8, 0), feet = STANCE, ease = "out" }),
		A(0.3, V(0.55, 0.1, -1.6), V(-0.25, 0.1, -1), V(-0.9, -0.45, 0.2), { waist = V(-10, 24, 0), head = V(4, -18, 0), pole = V(1, -0.8, 0), leftFree = { V(-20, 0, -22), V(30, 0, 0) }, hip = V(-0.05, -0.16, -0.12), hipRot = V(-3, 9, 0), feet = STANCE, ease = "in" }),
		A(0.38, V(0.5, 0.06, -1.58), V(-0.32, 0.07, -1), V(-0.9, -0.45, 0.25), { waist = V(-11, 26, 0), head = V(4, -18, 0), pole = V(1, -0.8, 0), leftFree = { V(-16, 0, -20), V(30, 0, 0) }, hip = V(-0.05, -0.17, -0.12), hipRot = V(-3, 9, 0), feet = STANCE, ease = "out" }),
		{ t = 0.62 },
	}, { Hit = 0.3 }, 2.6)

	-- Ironwood: solid two-handed lumberjack chop from the right shoulder
	axe("IronwoodAxe", A(0, V(0.7, -0.1, -1.05), V(0.5, 0.85, -0.1), V(-0.3, 0.2, -1), { left = under(0.8), waist = V(0, -4, 0) }), {
		A(0.28, V(1.0, 1.2, -0.05), V(0.35, 0.65, 0.65), V(-0.1, 0.7, -0.7), { left = under(0.8), waist = V(5, -34, 0), head = V(-3, 28, 0), pole = V(1, -0.3, 0.5), hip = V(0.12, -0.08, 0.12), hipRot = V(0, -14, 0), feet = STANCE, ease = "out" }),
		A(0.38, V(0.9, 0.9, -1.05), V(0.45, 0.6, -0.65), V(-0.6, -0.1, -0.8), { left = under(0.8), waist = V(-6, 0, 0), head = V(2, 0, 0), pole = V(1, -0.6, 0.2), hip = V(0, -0.15, -0.05), hipRot = V(-2, 0, 0), feet = STANCE, ease = "in" }),
		A(0.45, V(0.35, 0.1, -1.5), V(-0.15, 0.05, -1), V(-0.92, -0.38, 0.12), { left = under(0.8), waist = V(-15, 26, 0), head = V(8, -20, 0), pole = V(1, -0.8, 0), hip = V(-0.08, -0.25, -0.18), hipRot = V(-5, 12, 0), feet = STANCE, ease = "linear" }),
		A(0.56, V(0.32, 0.05, -1.48), V(-0.2, 0.03, -1), V(-0.92, -0.38, 0.15), { left = under(0.8), waist = V(-16, 28, 0), head = V(8, -20, 0), pole = V(1, -0.8, 0), hip = V(-0.08, -0.27, -0.18), hipRot = V(-5, 12, 0), feet = STANCE, ease = "out" }),
		{ t = 0.84 },
	}, { Hit = 0.45 })

	-- Heavy: slow overhead lift, then a full-body slam that takes effort to pull out
	axe("HeavyAxe", A(0, V(0.72, 0.02, -0.88), V(0.12, 0.87, 0.5), V(0, 0.5, -0.87), { left = under(0.85), waist = V(3, -4, 0) }), {
		A(0.26, V(0.6, -0.35, -1.15), V(0.15, 0.85, -0.5), V(0, -0.5, -0.87), { left = under(0.85), waist = V(-8, -6, 0), head = V(4, 6, 0), hip = V(0, -0.22, 0), feet = WIDE, ease = "inout" }),
		A(0.62, V(0.35, 1.85, 0.0), V(0, 0.25, 0.97), V(0, 0.97, -0.25), { left = under(0.85), waist = V(14, 0, 0), head = V(-6, 0, 0), pole = V(1, 0.3, -0.7), leftPole = V(-1, 0.3, -0.7), hip = V(0, 0, 0.12), hipRot = V(4, 0, 0), feet = WIDE, ease = "inout" }),
		A(0.71, V(0.3, 1.45, -1.05), V(0, 0.9, -0.4), V(0, -0.4, -0.9), { left = under(0.85), waist = V(-6, 0, 0), head = V(2, 0, 0), pole = V(1, -0.2, -0.3), leftPole = V(-1, -0.2, -0.3), hip = V(0, -0.2, 0), hipRot = V(-4, 0, 0), feet = WIDE, ease = "in" }),
		A(0.79, V(0.2, -0.12, -1.5), V(0, -0.04, -1), V(0, -1, 0.04), { left = under(0.85), waist = V(-30, 0, 0), head = V(16, 0, 0), hip = V(0, -0.55, 0.05), hipRot = V(-14, 0, 0), feet = WIDE, ease = "linear" }),
		A(0.95, V(0.2, -0.17, -1.48), V(0, -0.07, -1), V(0, -1, 0.07), { left = under(0.85), waist = V(-32, 0, 0), head = V(16, 0, 0), hip = V(0, -0.6, 0.05), hipRot = V(-14, 0, 0), feet = WIDE, ease = "out" }),
		A(1.12, V(0.45, -0.3, -1.2), V(0.1, 0.5, -0.85), V(0, -0.85, -0.5), { left = under(0.85), waist = V(-10, -4, 0), head = V(5, 2, 0), hip = V(0, -0.25, 0.05), hipRot = V(-4, 0, 0), feet = WIDE, ease = "inout" }),
		{ t = 1.42 },
	}, { Hit = 0.79 }, 3.4)

	-- Frostbite: fast level power swing with a long follow-through
	axe("FrostbiteAxe", A(0, V(1.48, -0.7, -0.45), V(-0.15, -0.3, -1), V(0, -1, 0.3), { leftFree = RELAXED }), {
		A(0.2, V(1.05, 0.7, 0.0), V(0.75, 0.35, 0.6), V(0.6, 0, -0.8), { left = under(0.85), waist = V(0, -42, 0), head = V(0, 36, 0), pole = V(1, -0.4, 0.6), hip = V(0.15, -0.2, 0.1), hipRot = V(0, -18, 0), feet = WIDE, ease = "out" }),
		A(0.28, V(0.95, 0.45, -1.1), V(0.75, 0.15, -0.65), V(-0.65, -0.1, -0.75), { left = under(0.85), waist = V(-6, -6, 0), head = V(2, 4, 0), pole = V(1, -0.6, 0.2), hip = V(0.05, -0.28, 0), hipRot = V(-3, 0, 0), feet = WIDE, ease = "in" }),
		A(0.33, V(0.3, 0.3, -1.5), V(-0.1, 0.04, -1), V(-1, -0.05, 0.1), { left = under(0.85), waist = V(-9, 26, 0), head = V(4, -22, 0), hip = V(-0.08, -0.3, -0.1), hipRot = V(-3, 14, 0), feet = WIDE, ease = "linear" }),
		A(0.43, V(-0.2, 0.42, -1.35), V(-0.7, 0.18, -0.7), V(-0.7, 0, 0.7), { left = under(0.85), waist = V(-8, 40, 0), head = V(3, -34, 0), hip = V(-0.15, -0.25, -0.12), hipRot = V(-2, 20, 0), feet = WIDE, ease = "out" }),
		{ t = 0.74, lw = 0 },
	}, { Hit = 0.33 })

	-- Arctic: double-bladed, so it chops forward and then back again
	axe("ArcticAxe", A(0, V(0.45, -0.4, -1.1), V(0.85, 0.5, -0.2), V(-0.2, 0, -1), { left = under(0.72), waist = V(0, -5, 0) }), {
		A(0.2, V(1.0, 1.05, -0.1), V(0.5, 0.6, 0.6), V(0.2, 0.6, -0.75), { left = under(0.72), waist = V(3, -36, 0), head = V(-2, 30, 0), pole = V(1, -0.3, 0.5), hip = V(0.12, -0.12, 0.08), hipRot = V(0, -14, 0), feet = WIDE, ease = "out" }),
		A(0.28, V(0.95, 0.75, -1.1), V(0.6, 0.4, -0.7), V(-0.65, -0.15, -0.75), { left = under(0.72), waist = V(-6, -4, 0), head = V(2, 2, 0), hip = V(0, -0.22, 0), feet = WIDE, ease = "in" }),
		A(0.34, V(0.35, 0.2, -1.5), V(-0.1, 0.05, -1), V(-0.95, -0.25, 0.1), { left = under(0.72), waist = V(-12, 24, 0), head = V(5, -20, 0), hip = V(-0.08, -0.28, -0.12), hipRot = V(-4, 12, 0), feet = WIDE, ease = "linear" }),
		A(0.5, V(-0.35, 0.6, -1.15), V(-0.85, 0.45, -0.25), V(-0.35, -0.2, 0.9), { left = under(0.72), waist = V(-2, 42, 0), head = V(0, -36, 0), pole = V(0.8, 0.1, -0.5), hip = V(-0.15, -0.18, -0.05), hipRot = V(0, 18, 0), feet = WIDE, ease = "out" }),
		A(0.63, V(0.45, 0.2, -1.5), V(0.1, 0.05, -1), V(-0.98, 0.1, -0.1), { left = under(0.72), waist = V(-12, 0, 0), head = V(5, 0, 0), hip = V(0.05, -0.3, -0.12), hipRot = V(-4, -4, 0), feet = WIDE, ease = "in3" }),
		A(0.72, V(0.55, 0.18, -1.45), V(0.2, 0.04, -1), V(-0.97, 0.1, -0.2), { left = under(0.72), waist = V(-12, -5, 0), head = V(5, 3, 0), hip = V(0.05, -0.3, -0.12), hipRot = V(-4, -6, 0), feet = WIDE, ease = "out" }),
		{ t = 1.0 },
	}, { Hit = 0.34, Hit2 = 0.63 })

	-- Ridgeline: chop, then hook the head and rip the wood out towards you
	axe("RidgelineAxe", A(0, V(0.85, -0.05, -0.85), V(0.15, 0.85, 0.5), V(0, 0.5, -0.87), { leftFree = RELAXED }), {
		A(0.26, V(0.8, 1.55, 0.0), V(0.2, 0.55, 0.8), V(0, 0.8, -0.55), { left = under(0.75), waist = V(9, -22, 0), head = V(-4, 18, 0), pole = V(1, 0, 0.2), hip = V(0.05, -0.05, 0.1), hipRot = V(2, -8, 0), feet = STANCE, ease = "out" }),
		A(0.35, V(0.75, 1.2, -1.05), V(0.2, 0.8, -0.55), V(-0.2, -0.5, -0.85), { left = under(0.75), waist = V(-6, 0, 0), head = V(2, 0, 0), hip = V(0, -0.15, -0.05), feet = STANCE, ease = "in" }),
		A(0.42, V(0.35, -0.05, -1.5), V(-0.05, 0.0, -1), V(-0.45, -0.9, 0), { left = under(0.75), waist = V(-22, 14, 0), head = V(10, -10, 0), hip = V(0, -0.35, -0.12), hipRot = V(-8, 5, 0), feet = STANCE, ease = "linear" }),
		A(0.54, V(0.4, -0.02, -1.45), V(-0.05, 0.22, -1), V(-0.45, -0.9, -0.15), { left = under(0.75), waist = V(-20, 12, 0), head = V(10, -10, 0), hip = V(0, -0.38, 0), hipRot = V(-8, 4, 0), feet = STANCE, ease = "inout" }),
		A(0.7, V(0.75, -0.2, -0.8), V(0.0, 0.5, -0.85), V(-0.35, -0.8, -0.5), { left = under(0.75), waist = V(8, -14, 0), head = V(-2, 10, 0), hip = V(0.05, -0.28, 0.3), hipRot = V(6, -6, 0), feet = STANCE, ease = "out" }),
		{ t = 1.04, lw = 0 },
	}, { Hit = 0.42, Rip = 0.6 })

	---------------------------------------------------------------- saws

	local function tilted(name) return CFrame.Angles(math.rad(cfgOf[name].Tilt or 0), 0, 0) end
	-- pos = grip, f = where the blade points, u = the back of the blade
	local function S(name, t, pos, f, u, more)
		local k = more or {}
		k.t, k.tool = t, T(pos, u, f) * tilted(name)
		return k
	end
	local AXIS = {
		up = CFrame.identity,
		fwd = T(ZERO, V(0, 0, -1), V(0, -1, 0)),
		right = T(ZERO, V(1, 0, 0), V(0, -1, 0)),
	}
	-- second handle: studs ahead of / above the grip, and which way its bar runs
	local function second(name, ahead, above, axis)
		return tilted(name):Inverse() * CFrame.new(0, above, -ahead) * AXIS[axis]
	end

	local function sawDraw(name, idle)
		local cfg = cfgOf[name]
		local turn = V(0, -16, 0)
		local grab = { tool = holsterAt(cfg, turn), waist = turn, head = V(-4, -12, 0), pole = V(0.5, 0, 1), leftFree = { V(10, 0, -6), V(20, 0, 0) } }
		-- swings round level at the side so the far end stays off the floor
		do
			local lift = S(name, 0, V(1.6, 0.05, 0.25), V(0.55, 0.1, 0.83), V(0.5, -0.75, -0.3), { waist = V(0, -14, 0), head = V(-2, -8, 0), pole = V(0.4, 0, 1) })
			local out = S(name, 0, V(1.75, 0.0, -0.05), V(0.97, 0.12, -0.2), V(0.1, 0.3, -0.95), { waist = V(0, -8, 0), head = V(-2, -4, 0), pole = V(0.4, -0.4, 1) })
			return drawClips(name, cfg, idle, grab, { { 0.28, lift }, { 0.6, out } })
		end
	end

	local HANDSAW_IDLE = function(name) return S(name, 0, V(1.45, -0.72, -0.45), V(-0.08, -0.35, -0.95), V(0, 0.95, -0.35), { leftFree = RELAXED }) end
	local BRACE = { V(48, 0, -8), V(28, 0, 0) } -- left hand steadies the log
	local KNEEL = { V(-0.25, 0, -0.55), V(0.25, 0, 0.55) }

	-- one stroke forward and back; o: time, stroke, aim, centre, left, rock
	local function handSaw(name, o)
		local idle = HANDSAW_IDLE(name)
		if o.idleAim then idle = S(name, 0, V(1.45, -0.6, -0.45), o.idleAim, V(0, 1, 0), { leftFree = RELAXED }) end
		local f, u = o.aim.Unit, V(0, 1, 0)
		local function at(t, d, lean, turn, ease)
			return S(name, t, o.centre + f * d * o.stroke / 2, f, u, {
				left = o.left, leftFree = BRACE, waist = V(-26 - lean, turn - (o.left and 16 or 0), 0), head = V(14 + lean * 0.5, (o.left and 14 or 0) - turn, 0), pole = V(0.5, -0.1, 1), ease = ease,
				hip = V(0, -0.6, 0.15 - 0.1 * d * o.rock), hipRot = V(-10 - 2 * d * o.rock, 0, 0), feet = KNEEL })
		end
		local r = o.rock
		local keys = { at(0, -1, -3 * r, -9 * r), at(o.time * o.push, 1, 5 * r, 9 * r, o.ease), at(o.time, -1, -3 * r, -9 * r) }
		if o.catch then -- the blade snags for a moment
			table.insert(keys, 2, at(o.time * o.push * 0.55, 0.05, 0, 0, "out"))
			table.insert(keys, 3, at(o.time * o.push * 0.72, 0.1, 1, 0, "linear"))
		end
		local equip, unequip = sawDraw(name, idle)
		Clips[name] = { idleClip(name, idle, 2.8), equip, unequip,
			{ name = name .. "_Cut", loop = true, priority = Action, stance = true, keys = keys } }
	end
	local C = V(0.72, -0.38, -1.05)
	handSaw("ScrapSaw", { time = 0.95, push = 0.6, stroke = 0.6, aim = V(-0.12, -0.4, -0.9), centre = C, rock = 0.6, catch = true })
	handSaw("Ripsaw", { time = 0.8, push = 0.45, stroke = 1.1, aim = V(-0.08, -0.45, -0.9), centre = C + V(-0.1, 0, 0.1), rock = 1.1, left = second("Ripsaw", 1.15, 0.38, "fwd") })
	handSaw("EmberjawSaw", { time = 0.56, push = 0.42, stroke = 0.95, aim = V(-0.15, -0.55, -0.85), centre = C + V(0, 0.08, 0), rock = 1.4, ease = "in" })
	handSaw("GrovekeeperSaw", { time = 1.15, push = 0.5, stroke = 1.2, aim = V(-0.05, -0.2, -1), centre = C + V(0, -0.1, 0.05), rock = 0.8 })
	handSaw("StormtoothSaw", { time = 0.36, push = 0.5, stroke = 0.8, aim = V(-0.12, -0.42, -0.9), centre = C, rock = 0.7 })
	handSaw("OldGrowthCrosscut", { time = 1.5, push = 0.5, stroke = 1.25, aim = V(-0.12, -0.03, -1), idleAim = V(-0.1, -0.12, -1), centre = V(0.45, 0.06, -1.05), rock = 1.7, left = CFrame.new(0, -0.78, 0) })

	---------------------------------------------------------------- powered saws

	-- held in both hands and pushed slowly into the log while the tool shakes
	local function powered(name, o)
		local function key(t, pos, f, u, more)
			local k = S(name, t, pos, f, u, more)
			k.left = o.left
			return k
		end
		local idle = key(0, o.idle, o.idleAim or V(-0.35, -0.3, -0.9), V(0, 1, 0), { waist = V(-3, -28, 0), head = V(0, 24, 0) })
		local function cut(t, d)
			return key(t, o.cut + o.travel * d, o.aim + V(0, -0.06 * d, 0), V(o.roll or 0, 1, 0), {
				waist = V(-(o.lean or 20) - 5 * d, -30 + 6 * d, 0), head = V(12, 24, 0), pole = V(0.7, -0.6, 0.6), leftPole = V(-0.8, -0.8, 0.2),
				hip = V(0, -(o.drop or 0.55) - 0.05 * d, 0.1 - 0.12 * d), hipRot = V(-8, 0, 0), feet = KNEEL })
		end
		local list
		if o.back then
			local cfg = cfgOf[name]
			local turn = V(4, -14, -4)
			local grab = { tool = holsterAt(cfg, turn), waist = turn, head = V(-4, -14, 0), pole = V(0.8, 1, 0.3), leftFree = { V(-12, 0, -10), V(22, 0, 0) } }
			local pull = { tool = T(V(1.3, 1.95, 0.45), V(0.75, 0.3, 0.6), V(0.1, -0.75, 0.65)) * tilted(name), waist = V(7, -10, -4), pole = V(1, 0.5, 0.3) }
			local swing = { tool = T(V(1.6, 1.1, -0.35), V(0.3, 0.75, -0.6), V(0.85, -0.45, -0.1)) * tilted(name), waist = V(0, -6, 0), pole = V(1, -0.4, 0.4) }
			list = { drawClips(name, cfg, idle, grab, { { 0.32, pull }, { 0.64, swing } }) }
		else
			list = { sawDraw(name, idle) }
		end
		table.insert(list, 1, idleClip(name, idle, 2.8, o.idleExtra))
		table.insert(list, { name = name .. "_Cut", loop = true, priority = Action, stance = true, jitter = o.jitter, parts = o.parts, keys = { cut(0, 0), cut(o.time * 0.6, 1), cut(o.time, 0) } })
		Clips[name] = list
		return idle, cut
	end
	local function spin(perSecond) return function(t) return CFrame.Angles(-perSecond * math.pi * 2 * t, 0, 0) end end
	local function slide(size, perSecond) return function(t) return CFrame.new(0, 0, size * (math.cos(perSecond * math.pi * 2 * t) - 1) / 2) end end
	local function buzz(size, perSecond) return function(t) return CFrame.new(0, 0, size * math.sin(perSecond * math.pi * 2 * t)) end end

	powered("KerfRunner", { idle = V(0.8, -0.45, -0.75), cut = V(0.6, -0.42, -0.85), travel = V(-0.05, -0.02, -0.4), aim = V(-0.05, 0, -1), time = 1, lean = 24, drop = 0.75,
		left = second("KerfRunner", 1.5, -0.25, "up"), jitter = { 0.015, 13 }, parts = { Blade = spin(7) } })
	powered("RiverbendBandSaw", { idle = V(0.8, -0.45, -0.7), cut = V(0.6, -0.1, -0.8), travel = V(0, -0.32, -0.08), aim = V(-0.1, -0.1, -1), time = 2, lean = 20, drop = 0.6,
		left = second("RiverbendBandSaw", 1.5, -0.08, "fwd"), jitter = { 0.012, 11 }, parts = { WheelRear = spin(5), WheelFront = spin(5), Blade = buzz(0.07, 12) } })
	powered("LimbShuttle", { idle = V(0.85, -0.6, -0.6), cut = V(0.75, -0.35, -0.7), travel = V(0, -0.22, -0.12), aim = V(-0.18, -0.4, -0.9), time = 1.2, lean = 20,
		left = second("LimbShuttle", 1.4, -0.1, "fwd"), jitter = { 0.03, 10 }, parts = { Blade = slide(0.3, 7.5) } })
	-- pole saw: reaches up and out instead of kneeling
	powered("HighReachSaw", { idle = V(0.9, -0.75, -0.25), idleAim = V(-0.35, 0.3, -0.9), cut = V(0.95, -0.35, -0.3), travel = V(0, -0.22, 0.05), aim = V(-0.28, 0.55, -0.85), time = 1.6, lean = -4, drop = 0.12,
		left = second("HighReachSaw", 1.37, 0, "fwd"), jitter = { 0.02, 10 }, parts = { Chain = buzz(0.06, 12) } })

	do -- Timber Chainsaw: rev it up, then lean the bar through the wood
		local name = "TimberChainsaw"
		local left = second(name, 1.14, 0.56, "right")
		local idle, cut = powered(name, { back = true, idle = V(0.85, -0.7, -0.35), cut = V(0.85, -0.45, -0.45), travel = V(-0.05, -0.25, -0.22), aim = V(-0.3, -0.08, -0.95), time = 1.4, lean = 16, drop = 0.4, roll = -0.15,
			left = left, jitter = { 0.03, 10 }, parts = { Chain = buzz(0.08, 12.5) } })
		local function rev(t, pos, f, waist, ease)
			local k = S(name, t, pos, f, V(0, 1, 0), { left = left, waist = waist, head = V(6, 4, 0), hip = V(0, -0.15, 0.05), feet = KNEEL, ease = ease })
			return k
		end
		table.insert(Clips[name], { name = name .. "_Rev", priority = Action, stance = true, jitter = { 0.035, 10 }, parts = { Chain = buzz(0.08, 12.5) }, markers = { Rev = 0.18, Rev2 = 0.46 }, keys = {
			copy(idle, { t = 0 }),
			rev(0.18, V(0.9, -0.3, -0.45), V(-0.3, 0.5, -0.85), V(6, -10, 0), "out"),
			rev(0.34, V(0.9, -0.5, -0.45), V(-0.3, 0.15, -0.95), V(0, -8, 0), "inout"),
			rev(0.48, V(0.9, -0.22, -0.45), V(-0.3, 0.6, -0.8), V(8, -10, 0), "out"),
			copy(cut(0.8, 0), { ease = "inout" }),
		} })
	end

	---------------------------------------------------------------- dynamite
	do
		local name = "Dynamite"
		local cfg = cfgOf[name]
		local idle = A(0, V(1.3, -0.35, -0.8), V(0.05, 1, 0.05), V(-0.25, 0, -1), { leftFree = RELAXED })
		local grab = { tool = holsterAt(cfg, V(-6, 10, 0)), waist = V(-6, 10, 0), head = V(-12, 0, 0), pole = V(1, -0.5, 0.6), leftFree = RELAXED }
		local lift = A(0, V(1.0, -0.2, -1.05), V(0, 1, 0.1), V(-0.6, 0, -0.8), { waist = V(-2, 4, 0), pole = V(1, -0.7, 0.4) })
		local equip, unequip = drawClips(name, cfg, idle, grab, { { 0.45, lift } })
		Clips[name] = { idleClip(name, idle, 2.6), equip, unequip,
			{ name = name .. "_Throw", priority = Action, stance = true, smooth = { 0.44 }, markers = { Release = 0.44 }, keys = {
				copy(idle, { t = 0 }),
				A(0.3, V(1.75, 1.2, 0.75), V(0.1, 0.5, 0.85), V(0.1, 0.85, -0.5), { waist = V(12, -32, 0), head = V(-2, 28, 0), pole = V(1, -0.1, 0.3), leftFree = { V(70, 0, -10), V(12, 0, 0) }, hip = V(0.08, -0.12, 0.25), hipRot = V(4, -14, 0), feet = { V(-0.15, 0, -0.6), V(0.15, 0, 0.45) }, ease = "out" }),
				A(0.37, V(1.65, 1.95, -0.2), V(0, 0.9, 0.3), V(0, 0.3, -0.9), { waist = V(0, -8, 0), head = V(2, 6, 0), pole = V(1, -0.2, 0.1), leftFree = { V(30, 0, -14), V(20, 0, 0) }, hip = V(0.04, -0.16, 0), hipRot = V(0, -3, 0), feet = { V(-0.15, 0, -0.6), V(0.15, 0, 0.45) }, ease = "in" }),
				A(0.44, V(0.95, 1.3, -1.35), V(0, 0.75, -0.65), V(0, -0.65, -0.75), { waist = V(-14, 18, 0), head = V(6, -14, 0), pole = V(1, -0.3, 0), leftFree = { V(-10, 0, -18), V(30, 0, 0) }, hip = V(0, -0.2, -0.22), hipRot = V(-5, 8, 0), feet = { V(-0.15, 0, -0.6), V(0.15, 0, 0.45) }, ease = "linear" }),
				A(0.6, V(0.25, -0.35, -1.2), V(-0.3, 0, -1), V(-0.2, -1, 0), { waist = V(-22, 30, 0), head = V(12, -24, 0), leftFree = { V(-25, 0, -20), V(35, 0, 0) }, hip = V(0, -0.25, -0.25), hipRot = V(-7, 10, 0), feet = { V(-0.15, 0, -0.6), V(0.15, 0, 0.45) }, ease = "out" }),
				copy(idle, { t = 1.0 }),
			} },
			{ name = name .. "_Place", priority = Action, stance = true, markers = { Release = 0.52 }, keys = {
				copy(idle, { t = 0 }),
				A(0.42, V(0.75, -0.95, -1.5), V(0, 1, 0), V(-0.1, 0, -1), { waist = V(-36, 6, 0), head = V(10, 0, 0), leftFree = { V(20, 0, -12), V(40, 0, 0) }, hip = V(0, -0.95, 0.1), hipRot = V(-14, 0, 0), feet = { V(-0.2, 0, -0.5), V(0.2, 0, 0.6) }, ease = "inout" }),
				A(0.52, V(0.75, -0.99, -1.5), V(0, 1, 0), V(-0.1, 0, -1), { waist = V(-37, 6, 0), head = V(10, 0, 0), leftFree = { V(20, 0, -12), V(40, 0, 0) }, hip = V(0, -0.98, 0.1), hipRot = V(-14, 0, 0), feet = { V(-0.2, 0, -0.5), V(0.2, 0, 0.6) } }),
				A(0.68, V(0.95, -0.75, -1.2), V(0, 0.9, -0.4), V(-0.1, -0.4, -0.9), { waist = V(-22, 2, 0), head = V(2, 0, 0), leftFree = { V(16, 0, -10), V(30, 0, 0) }, hip = V(0, -0.6, 0.15), hipRot = V(-8, 0, 0), feet = { V(-0.2, 0, -0.5), V(0.2, 0, 0.6) }, ease = "in" }),
				copy(idle, { t = 1.0, ease = "out" }),
			} } }
	end

	for _, list in Clips do
		for _, clip in list do Builder.fit(clip) end
	end
	return Clips
end
