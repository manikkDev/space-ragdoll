--!strict
-- RigV1 data (docs/contracts/rig.md). Studs. Positions are in the rig frame at rest: ground y = 0,
-- +X is the mech's right, +Y up, -Z forward. All bodies are axis aligned with Core.

local BALL, HINGE = "BallSocket", "Hinge"
local DOWN, RIGHT = { 0, -1, 0 }, { 1, 0, 0 }

export type Body = { size: { number }, position: { number } }
export type Joint = {
	kind: string,
	parent: string,
	child: string,
	pivot: { number },
	axis: { number },
	swing: number?, -- ball sockets only
	lower: number,
	upper: number,
}

local bodies: { [string]: Body } = {
	Core = { size = { 2.4, 2.4, 1.6 }, position = { 0, 4.7, 0 } },
}
local joints: { [string]: Joint } = {}
local mounts: { [string]: { body: string, position: { number } } } = {
	PilotMount = { body = "Core", position = { 0, 6, 0 } },
	CameraTarget = { body = "Core", position = { 0, 6.8, 0 } },
	BalanceRoot = { body = "Core", position = { 0, 4.7, 0 } },
	AimPivot = { body = "Core", position = { 0, 5.5, 0 } },
	UtilityMount = { body = "Core", position = { 0, 5.2, 0.8 } },
	LShoulderFx = { body = "Core", position = { -1.2, 5.9, 0 } },
	RShoulderFx = { body = "Core", position = { 1.2, 5.9, 0 } },
	WeaponPrimary = { body = "RForearm", position = { 1.85, 3.3, -0.45 } },
	WeaponSecondary = { body = "LForearm", position = { -1.85, 3.3, -0.45 } },
	LFootContact = { body = "LFoot", position = { -1, 0, 0 } },
	RFootContact = { body = "RFoot", position = { 1, 0, 0 } },
}

-- Limit angles are degrees about the joint axis, starting values for M02. Positive about +X moves the
-- far end forward, so knees only go negative and elbows only positive.
for side, x in { L = -1, R = 1 } :: { [string]: number } do
	bodies[side .. "UpperArm"] = { size = { 1, 1.25, 0.9 }, position = { 1.85 * x, 4.875, 0 } }
	bodies[side .. "Forearm"] = { size = { 0.9, 1.25, 0.9 }, position = { 1.85 * x, 3.625, 0 } }
	bodies[side .. "Thigh"] = { size = { 0.8, 1.5, 0.8 }, position = { x, 2.75, 0 } }
	bodies[side .. "Shin"] = { size = { 0.7, 1.5, 0.7 }, position = { x, 1.25, 0 } }
	bodies[side .. "Foot"] = { size = { 1.3, 0.5, 1.7 }, position = { x, 0.25, 0 } }

	joints[side .. "Shoulder"] = {
		kind = BALL,
		parent = "Core",
		child = side .. "UpperArm",
		pivot = { 1.45 * x, 5.5, 0 },
		axis = DOWN,
		swing = 90,
		lower = -45,
		upper = 45,
	}
	joints[side .. "Elbow"] = {
		kind = HINGE,
		parent = side .. "UpperArm",
		child = side .. "Forearm",
		pivot = { 1.85 * x, 4.25, 0 },
		axis = RIGHT,
		lower = 0,
		upper = 130,
	}
	joints[side .. "Hip"] = {
		kind = BALL,
		parent = "Core",
		child = side .. "Thigh",
		pivot = { x, 3.5, 0 },
		axis = DOWN,
		swing = 60,
		lower = -20,
		upper = 20,
	}
	joints[side .. "Knee"] = {
		kind = HINGE,
		parent = side .. "Thigh",
		child = side .. "Shin",
		pivot = { x, 2, 0 },
		axis = RIGHT,
		lower = -120,
		upper = 0,
	}
	joints[side .. "Ankle"] = {
		kind = HINGE,
		parent = side .. "Shin",
		child = side .. "Foot",
		pivot = { x, 0.5, 0 },
		axis = RIGHT,
		lower = -30,
		upper = 30,
	}
end

return table.freeze({
	version = 1,
	contract = "RigV1",
	colliderTag = "MechCollider",
	tolerance = 0.05, -- studs
	tiltTolerance = 1, -- degrees
	bodies = bodies,
	joints = joints,
	mounts = mounts,
})
