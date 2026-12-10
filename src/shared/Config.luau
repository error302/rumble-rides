--!strict
local Config = {}

-- Race Parameters
Config.MAX_PLAYERS = 12
Config.TOTAL_LAPS = 3
Config.COUNTDOWN_SECONDS = 3
Config.INTERMISSION_SECONDS = 10
Config.MAX_RACE_SECONDS = 300

-- Game States
Config.RACE_STATES = {
    IDLE = "Idle",
    QUEUING = "Queuing",
    FORMING_GRID = "FormingGrid",
    COUNTDOWN = "Countdown",
    RACING = "Racing",
    FINISHING = "Finishing",
    RESULTS = "Results",
    CLEANUP = "Cleanup"
}

return table.freeze(Config)
