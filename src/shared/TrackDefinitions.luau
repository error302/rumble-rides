--!strict

export type CircuitDefinition = {
    Id: string,
    Name: string,
    Region: string,
    Biome: string,
    DistanceKm: number,
    Turns: number,
    DrsZones: number,
    Description: string,
    LapsDefault: number,
    CheckpointsCount: number,
    ElevationProfile: string,
    LightingPreset: string,
}

local TrackDefinitions: { [string]: CircuitDefinition } = {
    ApexBay = {
        Id = "ApexBay",
        Name = "Apex Bay Circuit",
        Region = "Solara Coast",
        Biome = "Coastal",
        DistanceKm = 5.8,
        Turns = 18,
        DrsZones = 2,
        Description = "A coastal masterpiece with elevation changes, fast sweeps and a dramatic cliffside section.",
        LapsDefault = 3,
        CheckpointsCount = 18,
        ElevationProfile = "High (Cliffside drop to sea-level boulevard)",
        LightingPreset = "Sunset"
    },
    ValorRing = {
        Id = "ValorRing",
        Name = "Valor Ring",
        Region = "Alpine Region",
        Biome = "Mountain",
        DistanceKm = 6.1,
        Turns = 16,
        DrsZones = 2,
        Description = "High-speed flow, technical mid-sector and breathtaking mountain views.",
        LapsDefault = 3,
        CheckpointsCount = 16,
        ElevationProfile = "Extreme (High-altitude pass and avalanche tunnel)",
        LightingPreset = "AlpineMist"
    },
    EmberCityGP = {
        Id = "EmberCityGP",
        Name = "Ember City GP",
        Region = "Neon Metropolis",
        Biome = "City",
        DistanceKm = 5.2,
        Turns = 17,
        DrsZones = 3,
        Description = "A high-speed city circuit with tight corners, long straights and an electric atmosphere.",
        LapsDefault = 3,
        CheckpointsCount = 17,
        ElevationProfile = "Flat / Multi-tier (Elevated skyway ramps)",
        LightingPreset = "NeonNight"
    },
    SerpentineValley = {
        Id = "SerpentineValley",
        Name = "Serpentine Valley",
        Region = "Jade Forest",
        Biome = "Forest",
        DistanceKm = 5.6,
        Turns = 15,
        DrsZones = 2,
        Description = "A technical, narrow circuit winding through forests, rivers and ancient landmarks.",
        LapsDefault = 3,
        CheckpointsCount = 15,
        ElevationProfile = "Moderate (Rolling riverbed and stone bridge crests)",
        LightingPreset = "GoldenHour"
    },
    RedSandsCircuit = {
        Id = "RedSandsCircuit",
        Name = "Red Sands Circuit",
        Region = "Karu Desert",
        Biome = "Desert",
        DistanceKm = 6.3,
        Turns = 14,
        DrsZones = 2,
        Description = "Wide open, high-speed racing with challenging heat, dust and long straights.",
        LapsDefault = 3,
        CheckpointsCount = 14,
        ElevationProfile = "Low-to-Medium (Canyon sweeps and salt-flat straights)",
        LightingPreset = "DesertNoon"
    },
    HorizonInternational = {
        Id = "HorizonInternational",
        Name = "Horizon International",
        Region = "Grand Plains",
        Biome = "Plains",
        DistanceKm = 5.4,
        Turns = 16,
        DrsZones = 2,
        Description = "A balanced track with fast corners, technical chicanes and multiple overtaking opportunities.",
        LapsDefault = 3,
        CheckpointsCount = 16,
        ElevationProfile = "Gentle (FIA-grade undulating terrain with stadium banking)",
        LightingPreset = "ClearDay"
    },
    VolcanoCrest = {
        Id = "VolcanoCrest",
        Name = "Volcano Crest",
        Region = "Kairo Island",
        Biome = "Volcanic",
        DistanceKm = 6.0,
        Turns = 17,
        DrsZones = 2,
        Description = "Extreme elevation changes, tight hairpins and a thrilling caldera section.",
        LapsDefault = 3,
        CheckpointsCount = 17,
        ElevationProfile = "Extreme (Steep caldera descent and basalt hairpins)",
        LightingPreset = "VolcanicTwilight"
    },
    SkylineHeights = {
        Id = "SkylineHeights",
        Name = "Skyline Heights",
        Region = "Aeria",
        Biome = "Futuristic",
        DistanceKm = 5.9,
        Turns = 18,
        DrsZones = 3,
        Description = "A futuristic elevated circuit with anti-gravity inspired sections (optional) and stunning skyline views.",
        LapsDefault = 3,
        CheckpointsCount = 18,
        ElevationProfile = "Multi-level (Skyway flyovers and suspended glass ribbons)",
        LightingPreset = "CyberDawn"
    },
    HarborRun = {
        Id = "HarborRun",
        Name = "Harbor Run",
        Region = "Tideport",
        Biome = "Harbor",
        DistanceKm = 5.1,
        Turns = 16,
        DrsZones = 2,
        Description = "A tight and technical port circuit with fast direction changes and heavy braking zones.",
        LapsDefault = 3,
        CheckpointsCount = 16,
        ElevationProfile = "Flat (Industrial wharf, gantry cranes, and container chicanes)",
        LightingPreset = "OvercastIndustrial"
    },
    NightfallSpeedway = {
        Id = "NightfallSpeedway",
        Name = "Nightfall Speedway",
        Region = "Solstice",
        Biome = "Night",
        DistanceKm = 5.7,
        Turns = 15,
        DrsZones = 3,
        Description = "A high-speed night circuit with flowing corners and a legendary final sector.",
        LapsDefault = 3,
        CheckpointsCount = 15,
        ElevationProfile = "Banked (Illuminated stadium festival bowl with ferris wheel)",
        LightingPreset = "FestivalNight"
    }
}

local OrderedCircuitIds: { string } = {
    "ApexBay",
    "ValorRing",
    "EmberCityGP",
    "SerpentineValley",
    "RedSandsCircuit",
    "HorizonInternational",
    "VolcanoCrest",
    "SkylineHeights",
    "HarborRun",
    "NightfallSpeedway"
}

return {
    Circuits = table.freeze(TrackDefinitions),
    OrderedIds = table.freeze(OrderedCircuitIds),
    GetCircuit = function(id: string): CircuitDefinition?
        return TrackDefinitions[id]
    end,
    GetDefaultCircuit = function(): CircuitDefinition
        return TrackDefinitions.ApexBay
    end
}
