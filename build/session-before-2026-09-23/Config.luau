--!strict
local Config = {}

-- Race Parameters
Config.MAX_PLAYERS = 8
Config.TOTAL_LAPS = 3
Config.COUNTDOWN_SECONDS = 3
Config.INTERMISSION_SECONDS = 10
Config.MAX_RACE_SECONDS = 300
Config.TOTAL_CHECKPOINTS = 5

-- Game States
Config.RACE_STATES = {
    WAITING = "Waiting",
    COUNTDOWN = "Countdown",
    RACING = "Racing",
    FINISHED = "Finished"
}

-- Boost Settings
Config.BOOST_DEFAULTS = {
    DEFAULT_MULTIPLIER = 1.6,
    DEFAULT_DURATION = 1.4,
    COOLDOWN = 2.0
}

-- Power-up / Item Settings
Config.CRATE_RESPAWN_TIME = 4.0
Config.MAX_HELD_POWERUPS = 1

-- Sound Asset IDs
Config.SOUNDS = {
    ENGINE = 112377512028166,
    BOOST = 91059705176373,
    HIT = 17017410020,
    COUNTDOWN_BEEP = 91520671139247,
    COUNTDOWN_GO = 91520671139247,
    PICKUP = 6792280577,
    MUSIC = 124004883855551,
    ROCKET_LAUNCH = 91059705176373,
    CHECKPOINT = 6792280577,
    FINISH = 6792280577,
}

-- Music Settings
Config.MUSIC_VOLUME = 0.3
Config.SFX_VOLUME = 0.6

return table.freeze(Config)

