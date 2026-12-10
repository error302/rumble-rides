--!strict
export type VehicleTuning = {
    Name: string,
    TopSpeed: number,            -- Studs per second
    Acceleration: number,        -- Rate of reaching top speed
    ReverseSpeed: number,        -- Max reverse velocity
    BrakeDeceleration: number,   -- Stop power
    SteerSpeed: number,          -- Yaw turn rate in rad/s
    GripLateral: number,         -- Normal lateral friction coefficient
    DriftGripLateral: number,    -- Lateral friction when drifting
    DriftSteerMultiplier: number,-- Increased turn angle while sliding
    Downforce: number,           -- Gravity booster to keep car grounded
    Weight: number               -- Chassis mass reference
}

local VehicleStats: { [string]: VehicleTuning } = {
    KSW_K1 = {
        Name = "Kisiwa K1",
        TopSpeed = 110,
        Acceleration = 45,
        ReverseSpeed = 35,
        BrakeDeceleration = 65,
        SteerSpeed = 2.4,
        GripLateral = 0.92,
        DriftGripLateral = 0.35,
        DriftSteerMultiplier = 1.45,
        Downforce = 1200,
        Weight = 1500
    }
}

return table.freeze(VehicleStats)
