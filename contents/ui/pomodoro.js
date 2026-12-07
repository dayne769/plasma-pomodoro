.pragma library

var PHASE_FOCUS = "focus";
var PHASE_SHORT_BREAK = "shortBreak";
var PHASE_LONG_BREAK = "longBreak";

var SOUND_PRESETS = [
    {
        id: "ocean-bell",
        label: "Ocean Bell",
        path: "/usr/share/sounds/ocean/stereo/bell.oga",
        fallbackPath: "/usr/share/sounds/freedesktop/stereo/bell.oga"
    },
    {
        id: "ocean-alarm",
        label: "Ocean Alarm",
        path: "/usr/share/sounds/ocean/stereo/alarm-clock-elapsed.oga",
        fallbackPath: "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"
    },
    {
        id: "ocean-complete",
        label: "Completion Chime",
        path: "/usr/share/sounds/ocean/stereo/completion-success.oga",
        fallbackPath: "/usr/share/sounds/freedesktop/stereo/complete.oga"
    },
    {
        id: "ocean-attention",
        label: "Gentle Attention",
        path: "/usr/share/sounds/ocean/stereo/message-attention.oga",
        fallbackPath: "/usr/share/sounds/freedesktop/stereo/message-new-instant.oga"
    },
    {
        id: "custom",
        label: "Custom Audio File",
        path: "",
        fallbackPath: ""
    }
];

function clamp(val, minVal, maxVal) {
    return Math.max(minVal, Math.min(maxVal, val));
}

function pad2(n) {
    return (n < 10 ? "0" : "") + String(n);
}

function formatSecondsMMSS(totalSec) {
    var sec = Math.max(0, Math.floor(totalSec));
    var mins = Math.floor(sec / 60);
    var rem = sec % 60;
    return pad2(mins) + ":" + pad2(rem);
}

function formatCompactMinutes(totalSec) {
    var sec = Math.max(0, Math.ceil(totalSec));
    var mins = Math.ceil(sec / 60);
    if (sec > 0 && sec < 60) {
        return sec + "s";
    }
    return mins + "m";
}

function todayIsoDate() {
    var d = new Date();
    return d.getFullYear() + "-" + pad2(d.getMonth() + 1) + "-" + pad2(d.getDate());
}

function phaseDurationMs(phase, focusMin, shortMin, longMin) {
    var mins = 25;
    if (phase === PHASE_FOCUS) {
        mins = Math.max(1, focusMin || 25);
    } else if (phase === PHASE_SHORT_BREAK) {
        mins = Math.max(1, shortMin || 5);
    } else if (phase === PHASE_LONG_BREAK) {
        mins = Math.max(1, longMin || 15);
    }
    return mins * 60 * 1000;
}

function nextPhaseAfter(currentPhase, completedInCycle, longBreakInterval) {
    var interval = Math.max(1, longBreakInterval || 4);
    if (currentPhase === PHASE_FOCUS) {
        var nextCompleted = completedInCycle + 1;
        if (nextCompleted >= interval) {
            return {
                phase: PHASE_LONG_BREAK,
                completedInCycle: interval,
                incrementToday: true
            };
        }
        return {
            phase: PHASE_SHORT_BREAK,
            completedInCycle: nextCompleted,
            incrementToday: true
        };
    }

    if (currentPhase === PHASE_LONG_BREAK) {
        return {
            phase: PHASE_FOCUS,
            completedInCycle: 0,
            incrementToday: false
        };
    }

    return {
        phase: PHASE_FOCUS,
        completedInCycle: completedInCycle >= interval ? 0 : completedInCycle,
        incrementToday: false
    };
}

function resolveSoundUrl(presetId, customUrl) {
    if (presetId === "custom") {
        if (!customUrl || customUrl.trim() === "") {
            return "";
        }
        var trimmed = customUrl.trim();
        if (trimmed.indexOf("://") !== -1) {
            return trimmed;
        }
        if (trimmed.charAt(0) === "/") {
            return "file://" + trimmed;
        }
        return "";
    }
    for (var i = 0; i < SOUND_PRESETS.length; i++) {
        if (SOUND_PRESETS[i].id === presetId) {
            return "file://" + SOUND_PRESETS[i].path;
        }
    }
    return "file:///usr/share/sounds/ocean/stereo/bell.oga";
}

function resolveFallbackSoundUrl(presetId) {
    for (var i = 0; i < SOUND_PRESETS.length; i++) {
        if (SOUND_PRESETS[i].id === presetId && SOUND_PRESETS[i].fallbackPath) {
            return "file://" + SOUND_PRESETS[i].fallbackPath;
        }
    }
    return "file:///usr/share/sounds/freedesktop/stereo/bell.oga";
}
