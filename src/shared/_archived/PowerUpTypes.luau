--!strict
export type PowerUpDef = {
    Id: string,
    DisplayName: string,
    Description: string,
    Duration: number?,
    Speed: number?,
    HitDuration: number,
    Icon: string?
}

local PowerUpTypes: { [string]: PowerUpDef } = {
    RUMBLE_ROCKET = {
        Id = "RUMBLE_ROCKET",
        DisplayName = "Rumble Rocket",
        Description = "Launches a cartoon missile forward that sends the target into a comical 360 spin!",
        Speed = 160,
        HitDuration = 1.8,
        Icon = "rbxassetid://10950346" -- Placeholder cartoon rocket
    }
}

return table.freeze(PowerUpTypes)
