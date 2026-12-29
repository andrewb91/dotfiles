-- Colorado Avalanche score widget for Noctalia 5.6+
-- Uses Noctalia's native asynchronous HTTP and JSON APIs.

local TEAM = noctalia.getConfig("team") or "COL"
local TEAM_COLOR = noctalia.getConfig("team_color") or "#6F263D"
local TEAM_ICON = noctalia.getConfig("team_icon") or "󰑃"

local game = nil
local detail = nil
local displayText = ""
local scheduleBusy = false
local detailBusy = false
local lastScheduleFetch = 0
local lastDetailFetch = 0
local scheduleRefreshMs = 60000
local liveRefreshMs = 15000
local lastError = nil

local function dateForOffset(days)
    return os.date("%Y-%m-%d", os.time() + (days * 86400))
end

local function fetchScheduleDay(day, callback)
    local url = "https://api-web.nhle.com/v1/schedule/" .. day

    noctalia.http({ url = url, method = "GET" }, function(response)
        if not response.ok then
            callback(nil, "HTTP " .. tostring(response.status))
            return
        end

        local decoded, err = noctalia.json.decode(response.body)

        if decoded == nil then
            callback(nil, err or "Invalid JSON")
            return
        end

        callback(decoded, nil)
    end)
end

local function gameEpoch(iso)
    if type(iso) ~= "string" then return nil end

    local y, mo, d, h, mi, s =
        iso:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)T(%d%d):(%d%d):(%d%d)")

    if not y then return nil end

    -- os.time interprets the fields as local time.
    -- Convert that value back to UTC.
    local localAsUtc = os.time({
        year = tonumber(y),
        month = tonumber(mo),
        day = tonumber(d),
        hour = tonumber(h),
        min = tonumber(mi),
        sec = tonumber(s),
    })

    local now = os.time()
    local utcOffset = os.difftime(
        os.time(os.date("!*t", now)),
        now
    )

    return localAsUtc - utcOffset
end

local function chooseGame(games)
    local matching = {}

    for _, candidate in ipairs(games) do
        local away = candidate.awayTeam and candidate.awayTeam.abbrev
        local home = candidate.homeTeam and candidate.homeTeam.abbrev

        if away == TEAM or home == TEAM then
            table.insert(matching, candidate)
        end
    end

    if #matching == 0 then return nil end

    -- Prefer a currently active game.
    for _, candidate in ipairs(matching) do
        if candidate.gameState == "LIVE" then
            return candidate
        end
    end

    for _, candidate in ipairs(matching) do
        if candidate.gameState == "CRIT" then
            return candidate
        end
    end

    -- Otherwise show the most recent completed game.
    local finals = {}

    for _, candidate in ipairs(matching) do
        if candidate.gameState == "FINAL"
            or candidate.gameState == "OFF" then
            table.insert(finals, candidate)
        end
    end

    if #finals > 0 then
        table.sort(finals, function(a, b)
            return (a.gameDate or a.startTimeUTC or "")
                < (b.gameDate or b.startTimeUTC or "")
        end)

        return finals[#finals]
    end

    -- Otherwise show the next scheduled game.
    for _, candidate in ipairs(matching) do
        if candidate.gameState == "PRE"
            or candidate.gameState == "FUT" then
            return candidate
        end
    end

    return matching[1]
end

local function inDisplayWindow(candidate)
    local state = candidate.gameState

    if state == "LIVE" or state == "CRIT" then
        return true
    end

    local startEpoch = gameEpoch(candidate.startTimeUTC)

    if not startEpoch then return true end

    local now = os.time()
    local showBefore = startEpoch - 7200
    local hideAfter = startEpoch + 9000 + 21600

    return now >= showBefore and now <= hideAfter
end

local function applyScheduleResult(games)
    game = chooseGame(games)
    detail = nil
    lastDetailFetch = 0
    lastError = nil

    if game and inDisplayWindow(game) then
        displayText = "loading"
    else
        game = nil
        displayText = ""
    end

    render()
end

function refreshSchedule()
    if scheduleBusy then return end

    scheduleBusy = true

    local offsets = { -1, 0, 1 }
    local pending = 3
    local allGames = {}
    local failed = false

    local function finished(dayData, err)
        if err then
            failed = true
            lastError = err

        elseif dayData and type(dayData.gameWeek) == "table" then
            for _, week in ipairs(dayData.gameWeek) do
                if type(week.games) == "table" then
                    for _, item in ipairs(week.games) do
                        table.insert(allGames, item)
                    end
                end
            end
        end

        pending = pending - 1

        if pending == 0 then
            scheduleBusy = false
            lastScheduleFetch = noctalia.nowMs()

            if #allGames > 0 then
                applyScheduleResult(allGames)

            elseif failed then
                noctalia.log(
                    "Avalanche schedule fetch failed: "
                    .. tostring(lastError)
                )
            else
                applyScheduleResult({})
            end
        end
    end

    for _, offset in ipairs(offsets) do
        fetchScheduleDay(dateForOffset(offset), finished)
    end
end

local function formatPeriod(candidate, extra)
    local source = extra or candidate
    local period = source.periodDescriptor or {}
    local clock = source.clock or {}

    local number = period.number
    local kind = period.periodType
    local remaining = clock.timeRemaining
    local intermission = clock.inIntermission == true

    if intermission then
        return "INT"
    end

    if kind == "SO" then
        return "SO"
    end

    if kind == "OT" or number == 4 then
        return "OT"
            .. (remaining and remaining ~= ""
                and (" " .. remaining) or "")
    end

    if number and remaining and remaining ~= "" then
        return "P" .. tostring(number) .. " " .. remaining
    end

    if number then
        return "P" .. tostring(number)
    end

    return ""
end

local function render()
    if not game then
        barWidget.setText("")
        barWidget.setVisible(false)
        return
    end

    local away = game.awayTeam and game.awayTeam.abbrev or "?"
    local home = game.homeTeam and game.homeTeam.abbrev or "?"

    local awayScore = game.awayTeam and game.awayTeam.score or 0
    local homeScore = game.homeTeam and game.homeTeam.score or 0

    local state = game.gameState or ""

    local teamLabel = TEAM
        .. (away == TEAM and (" @ " .. home) or (" vs " .. away))

    local scoreLabel = away .. " "
        .. tostring(awayScore)
        .. " - "
        .. tostring(homeScore)
        .. " "
        .. home

    local status = ""

    if state == "LIVE" or state == "CRIT" then
        status = formatPeriod(game, detail)

    elseif state == "FINAL" or state == "OFF" then
        local period = (detail and detail.periodDescriptor)
            or game.periodDescriptor
            or {}

        if period.periodType == "SO" then
            status = "SO"

        elseif period.periodType == "OT" or period.number == 4 then
            status = "OT"

        else
            status = "FINAL"
        end

    else
        status = noctalia.formatTime(
            "{:%-I:%M %p}",
            gameEpoch(game.startTimeUTC) or os.time()
        )
    end

    local left = TEAM_ICON .. " "
    local right

    if state == "LIVE"
        or state == "CRIT"
        or state == "FINAL"
        or state == "OFF" then

        right = scoreLabel
            .. (status ~= "" and ("  " .. status) or "")
    else
        right = teamLabel
            .. (status ~= "" and ("  " .. status) or "")
    end

    barWidget.render(ui.row({ gap = 5, align = "center" }, {
        ui.label({ text = left }),
        ui.label({ text = right, color = TEAM_COLOR }),
    }))

    barWidget.setVisible(true)

    barWidget.setTooltip({
        { key = "Team", value = "Colorado Avalanche" },
        { key = "State", value = state },
        { key = "Matchup", value = away .. " @ " .. home },
        {
            key = "Score",
            value = tostring(awayScore) .. " - " .. tostring(homeScore)
        },
        { key = "Status", value = status },
    })
end

local function refreshDetail()
    if not game
        or (game.gameState ~= "LIVE"
        and game.gameState ~= "CRIT") then
        detail = nil
        return
    end

    if detailBusy then return end

    local id = game.id or game.gameId

    if not id then return end

    -- Remember which game this request belongs to.
    local requestedGameId = id

    detailBusy = true

    noctalia.http({
        url = "https://api-web.nhle.com/v1/gamecenter/"
            .. tostring(id)
            .. "/landing",
        method = "GET",
    }, function(response)

        detailBusy = false

        -- Do not apply an old response to a different game.
        if not game
            or tostring(game.id or game.gameId)
                ~= tostring(requestedGameId) then
            return
        end

        if response.ok then
            local decoded, err = noctalia.json.decode(response.body)

            if decoded then
                detail = decoded

                -- Update the primary game state.
                -- This is the important fix for the frozen OT clock.
                if decoded.gameState then
                    game.gameState = decoded.gameState
                end

                -- Update the latest team scores and team information.
                if decoded.awayTeam then
                    game.awayTeam = decoded.awayTeam
                end

                if decoded.homeTeam then
                    game.homeTeam = decoded.homeTeam
                end

                -- Update the period information.
                if decoded.periodDescriptor then
                    game.periodDescriptor = decoded.periodDescriptor
                end

                -- Update the clock information.
                if decoded.clock then
                    game.clock = decoded.clock
                end

                lastDetailFetch = noctalia.nowMs()

                render()

            else
                noctalia.log(
                    "Avalanche game detail JSON error: "
                    .. tostring(err)
                )
            end

        else
            noctalia.log(
                "Avalanche game detail fetch failed: HTTP "
                .. tostring(response.status)
            )
        end
    end)
end

function update()
    local now = noctalia.nowMs()

    if lastScheduleFetch == 0
        or now - lastScheduleFetch >= scheduleRefreshMs then
        refreshSchedule()
    end

    if game
        and (game.gameState == "LIVE"
        or game.gameState == "CRIT") then

        if lastDetailFetch == 0
            or now - lastDetailFetch >= liveRefreshMs then
            refreshDetail()
        end
    end
end

function onClick()
    refreshSchedule()

    if game then
        refreshDetail()
    end
end

noctalia.setUpdateInterval(15000)

barWidget.setVisible(false)
