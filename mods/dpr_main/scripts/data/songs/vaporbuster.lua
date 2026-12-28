local function addNote(notetime, notetype, noteend, noteanim, thatmysteriousfuckingarg4thatihate)
    thatmysteriousfuckingarg4thatihate = thatmysteriousfuckingarg4thatihate or false
    return {
        notetime = notetime;
        notetype = notetype;
        noteend = noteend or 0;
        noteanim = noteanim or 0;
        notealive = 1;
        notescore = 0;
    }
end

local function addNoteRange(arg0, arg1, arg2, arg3, arg4)
    return addNote(arg0, arg1, arg2, arg3, arg4)
end

local function roundToBeat(arg0, arg1, arg2, arg3)
	local arg2 = arg2 or 4
	local arg3 = arg3 or 0
    if (arg2 <= 0) then
        arg2 = 1
	end
    
    local __mps = 60 / arg1 / arg2
    return (MathUtils.round((arg0 - arg3) / __mps) * __mps) + arg3
end

local function floorToBeat(arg0, arg1, arg2, arg3)
	local arg2 = arg2 or 4
	local arg3 = arg3 or 0
    if (arg2 <= 0) then
        arg2 = 1
	end
    
    local __mps = 60 / arg1 / arg2
    return (math.floor((arg0 - arg3) / __mps) * __mps) + arg3
end

local function ceilToBeat(arg0, arg1, arg2, arg3)
	local arg2 = arg2 or 4
	local arg3 = arg3 or 0
    if (arg2 <= 0) then
        arg2 = 1
	end
    
    local __mps = 60 / arg1 / arg2
    return (math.ceil((arg0 - arg3) / __mps) * __mps) + arg3
end

local function roundToOffbeat(arg0, arg1, arg3, arg3, arg4)
	local arg2 = arg2 or 1
	local arg3 = arg3 or 0.5
	local arg4 = arg4 or 0
    return self:roundToBeat(arg0, arg1, arg2, arg4 + (arg3 * (60 / arg1)))
end

local function floorToOffbeat(arg0, arg1, arg2, arg3, arg4)
	local arg2 = arg2 or 1
	local arg3 = arg3 or 0.5
	local arg4 = arg4 or 0
    return self:ceilToBeat(arg0, arg1, arg2, arg4 + (arg3 * (60 / arg1)))
end

local function ceilToOffbeat(arg0, arg1, arg2, arg3, arg4)
	local arg2 = arg2 or 1
	local arg3 = arg3 or 0.5
	local arg4 = arg4 or 0
    return self:floorToBeat(arg0, arg1, arg2, arg4 + (arg3 * (60 / arg1)))
end

local function addLyric(time, lyrics, censoredlyrics)
    return {
        time = time;
        lyrics = lyrics;
        censored_lyrics = censoredlyrics or lyrics;
    }
end

local function clearLyric(time)
    return {
        time = time;
        lyrics = "";
        censored_lyrics = "";
    }
end

return {
	title = "Rude Buster (Vapor)";
	score_flag_name = "VaporBuster";
    bpm = 200;
	track_length = 115.25;
    scores = {15500, 18500, 21000, 22500, 24000};
    tracks = {
        BASE_TRACK = { music = "deltarune/battle_vapor" };
        lead = { music = "none" };
    };
    notes = {
        lead = {
            addNote(9.6, 0, 10.12);
            addNote(10.2, 1, 10.72);
            addNote(10.8, 1, 11.32);
            addNote(11.4, 0, 11.92);
            addNote(12, 1, 12.53);
            addNote(12.6, 0, 13.12);
            addNote(13.2, 1, 13.72);
            addNote(13.8, 0, 14.32);
            addNote(14.4, 0, 14.92);
            addNote(15, 1, 15.52);
            addNote(15.6, 1, 16.12);
            addNote(16.2, 1, 16.72, 1);
            addNote(16.8, 0, 17.32, 1);
            addNote(17.4, 0, 17.93);
            addNote(18, 1, 18.52);
            addNote(18.6, 0, 19.12);
            addNote(19.2, 0, 19.72);
            addNote(19.8, 1, 20.32);
            addNote(20.4, 1, 20.93);
            addNote(21, 0, 21.52);
            addNote(21.6, 1, 22.12);
            addNote(22.2, 0, 22.72);
            addNote(22.8, 1, 23.32);
            addNote(23.4, 0, 23.93);
            addNote(29.25, 0, 0);
            addNote(29.4, 0, 0);
            addNote(29.55, 0, 0);
            addNote(29.7, 0, 0);
            addNote(29.85, 0, 0);
            addNote(30.15, 0, 0);
            addNote(30.45, 0, 0);
            addNote(30.75, 1, 31.12);
            addNote(31.2, 0, 31.5);
            addNote(31.65, 0, 0);
            addNote(31.95, 0, 0);
            addNote(32.25, 1, 0);
            addNote(32.4, 0, 0);
            addNote(32.7, 1, 0);
            addNote(32.85, 0, 33.3);
            addNote(34.12, 0, 0);
            addNote(34.27, 0, 0);
            addNote(34.42, 0, 0);
            addNote(34.57, 0, 0);
            addNote(34.73, 0, 0);
            addNote(35.02, 0, 0);
            addNote(35.32, 0, 0);
            addNote(35.62, 0, 0);
            addNote(36, 0, 36.3);
            addNote(36.45, 1, 0);
            addNote(36.75, 0, 0);
            addNote(37.05, 1, 38.32);
        };
        drums = {
        };
        vocals = {
        };
    };
}