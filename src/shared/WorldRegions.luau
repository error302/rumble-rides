--!strict

export type RegionDefinition = {
    Id: string,
    Name: string,
    Tagline: string,
    ThemeColor: Color3,
    PrimaryCircuitId: string,
    AmbientLighting: {
        ClockTime: number,
        FogEnd: number,
        Brightness: number,
        OutdoorAmbient: Color3,
    },
    Features: { string },
}

local WorldRegions: { [string]: RegionDefinition } = {
    SolaraCoast = {
        Id = "SolaraCoast",
        Name = "Solara Coast",
        Tagline = "Coastal highways, ocean cliffs & luxury marinas",
        ThemeColor = Color3.fromRGB(0, 180, 220),
        PrimaryCircuitId = "ApexBay",
        AmbientLighting = {
            ClockTime = 17.6, -- Golden hour sunset
            FogEnd = 4000,
            Brightness = 2.2,
            OutdoorAmbient = Color3.fromRGB(140, 120, 100),
        },
        Features = {
            "Coastal Highway scenic drive",
            "Beachfront car meets",
            "Cliffside drift zones",
            "Resort boulevard"
        }
    },
    AlpineRegion = {
        Id = "AlpineRegion",
        Name = "Alpine Region",
        Tagline = "Jagged snowy peaks, switchbacks & misty passes",
        ThemeColor = Color3.fromRGB(180, 215, 255),
        PrimaryCircuitId = "ValorRing",
        AmbientLighting = {
            ClockTime = 10.0,
            FogEnd = 2500,
            Brightness = 2.8,
            OutdoorAmbient = Color3.fromRGB(150, 170, 200),
        },
        Features = {
            "Mountain Pass hill climb",
            "Avalanche safety tunnel",
            "Summit observatory viewpoint",
            "High-altitude hairpins"
        }
    },
    NeonMetropolis = {
        Id = "NeonMetropolis",
        Name = "Neon Metropolis",
        Tagline = "Multi-tier cyber skyscrapers & electric night streets",
        ThemeColor = Color3.fromRGB(255, 45, 120),
        PrimaryCircuitId = "EmberCityGP",
        AmbientLighting = {
            ClockTime = 22.0, -- Night with vivid neon
            FogEnd = 3000,
            Brightness = 1.2,
            OutdoorAmbient = Color3.fromRGB(60, 40, 90),
        },
        Features = {
            "Elevated expressway system",
            "Underground parking garages & meets",
            "Neon grid commercial district",
            "Multi-lane drag strip boulevard"
        }
    },
    JadeForest = {
        Id = "JadeForest",
        Name = "Jade Forest",
        Tagline = "Ancient redwood canopies, river bridges & temples",
        ThemeColor = Color3.fromRGB(60, 200, 100),
        PrimaryCircuitId = "SerpentineValley",
        AmbientLighting = {
            ClockTime = 15.5,
            FogEnd = 2800,
            Brightness = 2.0,
            OutdoorAmbient = Color3.fromRGB(110, 140, 100),
        },
        Features = {
            "Serpentine River road",
            "Ancient stone bridge crossings",
            "Bamboo grove S-curves",
            "Forest canopy filtered light"
        }
    },
    KaruDesert = {
        Id = "KaruDesert",
        Name = "Karu Desert",
        Tagline = "Vast sandstone canyons, sun glare & dust speedways",
        ThemeColor = Color3.fromRGB(240, 150, 40),
        PrimaryCircuitId = "RedSandsCircuit",
        AmbientLighting = {
            ClockTime = 14.0,
            FogEnd = 5000,
            Brightness = 3.2,
            OutdoorAmbient = Color3.fromRGB(200, 160, 120),
        },
        Features = {
            "Salt flats high-speed test corridor",
            "Canyon chasm jumps",
            "Dust storm weather variation",
            "Desert airstrip drag strip"
        }
    },
    GrandPlains = {
        Id = "GrandPlains",
        Name = "Grand Plains",
        Tagline = "Endless golden prairies, wind farms & GP paddock",
        ThemeColor = Color3.fromRGB(220, 200, 80),
        PrimaryCircuitId = "HorizonInternational",
        AmbientLighting = {
            ClockTime = 11.5,
            FogEnd = 6000,
            Brightness = 2.5,
            OutdoorAmbient = Color3.fromRGB(170, 180, 150),
        },
        Features = {
            "Horizon International GP facility",
            "Windmill service roads",
            "High-speed outer loop expressway",
            "Open horizon sunsets"
        }
    },
    VolcanoIsland = {
        Id = "VolcanoIsland",
        Name = "Volcano Island",
        Tagline = "Active caldera, magma bridges & dark basalt roads",
        ThemeColor = Color3.fromRGB(255, 80, 30),
        PrimaryCircuitId = "VolcanoCrest",
        AmbientLighting = {
            ClockTime = 18.5,
            FogEnd = 2200,
            Brightness = 1.6,
            OutdoorAmbient = Color3.fromRGB(120, 60, 40),
        },
        Features = {
            "Caldera rim perimeter road",
            "Magma tunnel shortcuts",
            "Steam vent hazards",
            "Suspension ocean bridges"
        }
    },
    AeriaSkyline = {
        Id = "AeriaSkyline",
        Name = "Aeria",
        Tagline = "Futuristic elevated transit ribbons & glass bridges",
        ThemeColor = Color3.fromRGB(80, 220, 255),
        PrimaryCircuitId = "SkylineHeights",
        AmbientLighting = {
            ClockTime = 7.0, -- Cyber dawn
            FogEnd = 4500,
            Brightness = 2.2,
            OutdoorAmbient = Color3.fromRGB(130, 170, 220),
        },
        Features = {
            "Suspended skyway loops",
            "Anti-gravity styled high-bank flyovers",
            "Skyline observation decks",
            "High-tech architecture"
        }
    },
    TideportHarbor = {
        Id = "TideportHarbor",
        Name = "Tideport",
        Tagline = "Industrial shipyard docks, container cranes & docks",
        ThemeColor = Color3.fromRGB(100, 130, 160),
        PrimaryCircuitId = "HarborRun",
        AmbientLighting = {
            ClockTime = 8.5,
            FogEnd = 3000,
            Brightness = 1.9,
            OutdoorAmbient = Color3.fromRGB(120, 140, 160),
        },
        Features = {
            "Shipping container slalom corridors",
            "Gantry crane straightaways",
            "Dry-dock drift courses",
            "Ferry terminal staging hub"
        }
    },
    SolsticeFestival = {
        Id = "SolsticeFestival",
        Name = "Solstice",
        Tagline = "Permanent illuminated twilight festival & fairground",
        ThemeColor = Color3.fromRGB(190, 70, 255),
        PrimaryCircuitId = "NightfallSpeedway",
        AmbientLighting = {
            ClockTime = 23.5, -- Midnight festival
            FogEnd = 3500,
            Brightness = 1.0,
            OutdoorAmbient = Color3.fromRGB(80, 50, 110),
        },
        Features = {
            "Festival stadium bowl",
            "Ferris wheel & carnival lighting",
            "Music stage amphitheater",
            "Night street exhibition"
        }
    }
}

return {
    Regions = table.freeze(WorldRegions),
    GetRegion = function(id: string): RegionDefinition?
        return WorldRegions[id]
    end,
    GetDefaultRegion = function(): RegionDefinition
        return WorldRegions.SolaraCoast
    end
}
