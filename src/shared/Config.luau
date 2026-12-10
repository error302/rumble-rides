--!strict
local Config = {}

-- Race Parameters
Config.MAX_PLAYERS = 8 -- Current vehicle spawner has eight grid slots.
Config.TOTAL_CHECKPOINTS = 5 -- Replaced by the active course at race start.
Config.TOTAL_LAPS = 3
Config.COUNTDOWN_SECONDS = 3
Config.INTERMISSION_SECONDS = 10
Config.MAX_RACE_SECONDS = 300

-- Game States
Config.RACE_STATES = {
    WAITING = "Waiting",
    FINISHED = "Finished",
    IDLE = "Idle",
    QUEUING = "Queuing",
    FORMING_GRID = "FormingGrid",
    COUNTDOWN = "Countdown",
    RACING = "Racing",
    FINISHING = "Finishing",
    RESULTS = "Results",
    CLEANUP = "Cleanup"
}

-- Retain the established sound controller settings from the verified Studio build.
Config.SOUNDS = {
 ENGINE=112377512028166, BOOST=91059705176373, HIT=17017410020,
 COUNTDOWN_BEEP=91520671139247, COUNTDOWN_GO=91520671139247,
 PICKUP=6792280577, MUSIC=124004883855551, ROCKET_LAUNCH=91059705176373,
 CHECKPOINT=6792280577, FINISH=6792280577,
}
Config.MUSIC_VOLUME=.3
Config.SFX_VOLUME=.6
Config.BOOST_DEFAULTS={DEFAULT_MULTIPLIER=1.6,DEFAULT_DURATION=1.4,COOLDOWN=2}
Config.CRATE_RESPAWN_TIME=4
Config.MAX_HELD_POWERUPS=1
return table.freeze(Config)
