--!strict
-- Pure transition policy shared by the server service and deterministic tests.

local Rules = {}

local transitions: { [string]: { [string]: string } } = {
    idle = { warn = "warning", reset = "idle" },
    warning = { activate = "active", reset = "idle" },
    active = { cool = "cooldown", reset = "idle" },
    cooldown = { reset = "idle" },
}

function Rules.next(phase: string, event: string): string?
    local from = transitions[phase]
    return if from then from[event] else nil
end

function Rules.payload(roundId: number, phase: string, endsAt: number)
    assert(roundId >= 0 and roundId == math.floor(roundId), "roundId must be a nonnegative integer")
    assert(transitions[phase] ~= nil, "invalid phase")
    assert(endsAt == endsAt and endsAt ~= math.huge and endsAt ~= -math.huge, "endsAt must be finite")
    return {
        RoundId = roundId,
        Phase = phase,
        EndsAt = endsAt,
    }
end

return table.freeze(Rules)
