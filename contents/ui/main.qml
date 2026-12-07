pragma ComponentBehavior: Bound

import QtQuick
import QtMultimedia
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.notification as KNotification
import "pomodoro.js" as Pomodoro

PlasmoidItem {
    id: root

    switchWidth: Kirigami.Units.gridUnit * 16
    switchHeight: Kirigami.Units.gridUnit * 18

    Plasmoid.icon: "chronometer"
    Plasmoid.status: root.running ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus

    // Configuration bindings
    readonly property int focusMinutes: Math.max(1, Plasmoid.configuration.focusMinutes || 25)
    readonly property int shortBreakMinutes: Math.max(1, Plasmoid.configuration.shortBreakMinutes || 5)
    readonly property int longBreakMinutes: Math.max(1, Plasmoid.configuration.longBreakMinutes || 15)
    readonly property int longBreakInterval: Math.max(1, Plasmoid.configuration.longBreakInterval || 4)
    readonly property bool autoStartBreaks: Plasmoid.configuration.autoStartBreaks
    readonly property bool autoStartFocus: Plasmoid.configuration.autoStartFocus
    readonly property bool showNotifications: Plasmoid.configuration.showNotifications
    readonly property bool playSound: Plasmoid.configuration.playSound
    readonly property string soundPreset: Plasmoid.configuration.soundPreset || "ocean-bell"
    readonly property string customSoundUrl: Plasmoid.configuration.customSoundUrl || ""
    readonly property int soundVolume: Pomodoro.clamp(Plasmoid.configuration.soundVolume, 0, 100)
    readonly property bool showPanelTimerText: Plasmoid.configuration.showPanelTimerText
    readonly property bool showPanelSeconds: Plasmoid.configuration.showPanelSeconds
    readonly property bool showPanelProgressRing: Plasmoid.configuration.showPanelProgressRing
    readonly property bool useSystemThemeColors: Plasmoid.configuration.useSystemThemeColors

    // Core timer state
    property string phase: Pomodoro.PHASE_FOCUS
    property bool running: false
    property bool hasStarted: false
    property int completedInCycle: 0
    property double phaseEndMs: 0
    property double activePhaseTotalMs: Pomodoro.phaseDurationMs(Pomodoro.PHASE_FOCUS, focusMinutes, shortBreakMinutes, longBreakMinutes)
    property double remainingMs: activePhaseTotalMs
    property bool usingFallbackAudio: false
    property string currentDateStr: Pomodoro.todayIsoDate()

    readonly property int remainingSeconds: Math.max(0, Math.ceil(root.remainingMs / 1000.0))
    readonly property real remainingFraction: root.activePhaseTotalMs > 0
        ? Pomodoro.clamp(root.remainingMs / root.activePhaseTotalMs, 0.0, 1.0)
        : 0.0
    readonly property real elapsedFraction: 1.0 - root.remainingFraction
    readonly property string formattedTime: Pomodoro.formatSecondsMMSS(root.remainingSeconds)
    readonly property string compactTimeText: root.showPanelSeconds
        ? root.formattedTime
        : Pomodoro.formatCompactMinutes(root.remainingSeconds)

    readonly property int completedToday: {
        if (Plasmoid.configuration.completedTodayDate === root.currentDateStr) {
            return Math.max(0, Plasmoid.configuration.completedTodayCount || 0);
        }
        return 0;
    }

    readonly property string phaseLabel: {
        switch (root.phase) {
        case Pomodoro.PHASE_SHORT_BREAK:
            return i18n("Short Break");
        case Pomodoro.PHASE_LONG_BREAK:
            return i18n("Long Break");
        default:
            return i18n("Focus");
        }
    }

    readonly property string statusLabel: {
        if (root.running) {
            return i18n("Running");
        }
        if (root.hasStarted) {
            return i18n("Paused");
        }
        return i18n("Ready");
    }

    readonly property color phaseColor: {
        if (root.useSystemThemeColors) {
            switch (root.phase) {
            case Pomodoro.PHASE_SHORT_BREAK:
                return Kirigami.Theme.positiveTextColor;
            case Pomodoro.PHASE_LONG_BREAK:
                return Kirigami.Theme.highlightColor;
            default:
                return Kirigami.Theme.negativeTextColor;
            }
        }
        switch (root.phase) {
        case Pomodoro.PHASE_SHORT_BREAK:
            return "#2ecc71";
        case Pomodoro.PHASE_LONG_BREAK:
            return "#3daee9";
        default:
            return "#e05246";
        }
    }

    toolTipMainText: i18n("Pomodoro Timer — %1", root.phaseLabel)
    toolTipSubText: {
        const task = (Plasmoid.configuration.currentTaskLabel || "").trim();
        const lines = [
            i18n("%1 (%2) • Cycle %3/%4", root.formattedTime, root.statusLabel, Math.min(root.completedInCycle + (root.phase === Pomodoro.PHASE_FOCUS ? 1 : 0), root.longBreakInterval), root.longBreakInterval),
            i18n("Completed today: %1", root.completedToday)
        ];
        if (task !== "") {
            lines.unshift(task);
        }
        return lines.join("\n");
    }

    function syncDurationIfIdle() {
        if (!root.running && !root.hasStarted) {
            const dur = Pomodoro.phaseDurationMs(root.phase, root.focusMinutes, root.shortBreakMinutes, root.longBreakMinutes);
            root.activePhaseTotalMs = dur;
            root.remainingMs = dur;
        }
    }

    onFocusMinutesChanged: root.syncDurationIfIdle()
    onShortBreakMinutesChanged: root.syncDurationIfIdle()
    onLongBreakMinutesChanged: root.syncDurationIfIdle()
    onLongBreakIntervalChanged: {
        if (root.phase === Pomodoro.PHASE_FOCUS && root.completedInCycle >= root.longBreakInterval) {
            root.completedInCycle = Math.max(0, root.longBreakInterval - 1);
        }
    }
    onExpandedChanged: {
        root.currentDateStr = Pomodoro.todayIsoDate();
        root.ensureTodayDate();
    }

    function ensureTodayDate() {
        const today = Pomodoro.todayIsoDate();
        root.currentDateStr = today;
        if (Plasmoid.configuration.completedTodayDate !== today) {
            Plasmoid.configuration.completedTodayDate = today;
            Plasmoid.configuration.completedTodayCount = 0;
        }
    }

    function recordCompletedFocus() {
        root.ensureTodayDate();
        Plasmoid.configuration.completedTodayCount = (Plasmoid.configuration.completedTodayCount || 0) + 1;
    }

    function startTimer() {
        if (root.running) {
            return;
        }
        phaseNotificationWithAction.close();
        if (root.remainingMs <= 0) {
            const dur = Pomodoro.phaseDurationMs(root.phase, root.focusMinutes, root.shortBreakMinutes, root.longBreakMinutes);
            root.activePhaseTotalMs = dur;
            root.remainingMs = dur;
        }
        root.phaseEndMs = Date.now() + root.remainingMs;
        root.running = true;
        root.hasStarted = true;
    }

    function pauseTimer() {
        if (!root.running) {
            return;
        }
        root.remainingMs = Math.max(0, root.phaseEndMs - Date.now());
        root.running = false;
    }

    function toggleTimer() {
        if (root.running) {
            root.pauseTimer();
        } else {
            root.startTimer();
        }
    }

    function resetTimer() {
        phaseNotificationWithAction.close();
        root.running = false;
        root.hasStarted = false;
        const dur = Pomodoro.phaseDurationMs(root.phase, root.focusMinutes, root.shortBreakMinutes, root.longBreakMinutes);
        root.activePhaseTotalMs = dur;
        root.remainingMs = dur;
    }

    function setPhase(newPhase, autoStart) {
        phaseNotificationWithAction.close();
        root.running = false;
        root.hasStarted = false;
        root.phase = newPhase;
        const dur = Pomodoro.phaseDurationMs(newPhase, root.focusMinutes, root.shortBreakMinutes, root.longBreakMinutes);
        root.activePhaseTotalMs = dur;
        root.remainingMs = dur;
        if (autoStart) {
            root.startTimer();
        }
    }

    function adjustMinutes(deltaMin) {
        const deltaMs = deltaMin * 60 * 1000;
        const maxMs = 180 * 60 * 1000;
        const nextMs = Pomodoro.clamp(root.remainingMs + deltaMs, 1000, maxMs);
        root.remainingMs = nextMs;
        if (nextMs > root.activePhaseTotalMs) {
            root.activePhaseTotalMs = nextMs;
        }
        if (root.running) {
            root.phaseEndMs = Date.now() + nextMs;
        } else {
            root.hasStarted = true;
        }
    }

    function skipPhase() {
        const transition = Pomodoro.nextPhaseAfter(root.phase, root.completedInCycle, root.longBreakInterval);
        root.completedInCycle = transition.completedInCycle;
        root.setPhase(transition.phase, false);
    }

    function resetCycle() {
        root.completedInCycle = 0;
        root.setPhase(Pomodoro.PHASE_FOCUS, false);
    }

    function resetTodayStats() {
        Plasmoid.configuration.completedTodayDate = Pomodoro.todayIsoDate();
        Plasmoid.configuration.completedTodayCount = 0;
    }

    function toggleSoundMuted() {
        Plasmoid.configuration.playSound = !Plasmoid.configuration.playSound;
    }

    function triggerAlertSound() {
        if (!root.playSound) {
            return;
        }
        const url = Pomodoro.resolveSoundUrl(root.soundPreset, root.customSoundUrl);
        if (!url) {
            return;
        }
        root.usingFallbackAudio = false;
        alertAudioOutput.volume = root.soundVolume / 100.0;
        alertPlayer.stop();
        alertPlayer.source = url;
        alertPlayer.play();
    }

    function sendPhaseNotification(finishedPhase, nextPhase, autoStarted) {
        if (!root.showNotifications) {
            return;
        }
        let titleText = "";
        let bodyText = "";
        let icon = "chronometer";
        let actionLabel = "";

        if (finishedPhase === Pomodoro.PHASE_FOCUS) {
            const isLong = nextPhase === Pomodoro.PHASE_LONG_BREAK;
            titleText = i18n("Focus Session Complete");
            bodyText = isLong
                ? i18n("Great work! Time for a %1-minute long break.", root.longBreakMinutes)
                : i18n("Nice focus! Time for a %1-minute short break.", root.shortBreakMinutes);
            icon = "chronometer";
            actionLabel = isLong ? i18n("Start Long Break") : i18n("Start Short Break");
        } else {
            titleText = finishedPhase === Pomodoro.PHASE_LONG_BREAK
                ? i18n("Long Break Finished")
                : i18n("Short Break Finished");
            bodyText = i18n("Ready to start your next %1-minute focus session?", root.focusMinutes);
            icon = "chronometer-start";
            actionLabel = i18n("Start Focus");
        }

        if (autoStarted) {
            phaseNotificationAuto.title = titleText;
            phaseNotificationAuto.text = bodyText;
            phaseNotificationAuto.iconName = icon;
            phaseNotificationAuto.sendEvent();
        } else {
            startNextAction.label = actionLabel;
            phaseNotificationWithAction.title = titleText;
            phaseNotificationWithAction.text = bodyText;
            phaseNotificationWithAction.iconName = icon;
            phaseNotificationWithAction.sendEvent();
        }
    }

    function completeCurrentPhase() {
        const finishedPhase = root.phase;
        const transition = Pomodoro.nextPhaseAfter(finishedPhase, root.completedInCycle, root.longBreakInterval);
        if (transition.incrementToday) {
            root.recordCompletedFocus();
        }
        root.completedInCycle = transition.completedInCycle;

        const shouldAutoStart = (transition.phase === Pomodoro.PHASE_FOCUS)
            ? root.autoStartFocus
            : root.autoStartBreaks;

        root.setPhase(transition.phase, shouldAutoStart);
        root.triggerAlertSound();
        root.sendPhaseNotification(finishedPhase, transition.phase, shouldAutoStart);
    }

    Timer {
        id: tickTimer
        interval: 250
        repeat: true
        running: root.running
        onTriggered: {
            const today = Pomodoro.todayIsoDate();
            if (root.currentDateStr !== today) {
                root.ensureTodayDate();
            }
            const left = root.phaseEndMs - Date.now();
            if (left <= 0) {
                root.remainingMs = 0;
                root.completeCurrentPhase();
            } else {
                root.remainingMs = left;
            }
        }
    }

    AudioOutput {
        id: alertAudioOutput
        volume: root.soundVolume / 100.0
    }

    MediaPlayer {
        id: alertPlayer
        audioOutput: alertAudioOutput
        onErrorOccurred: function(error, errorString) {
            if (!root.usingFallbackAudio && root.soundPreset !== "custom") {
                root.usingFallbackAudio = true;
                alertPlayer.source = Pomodoro.resolveFallbackSoundUrl(root.soundPreset);
                alertPlayer.play();
            } else {
                console.warn("Pomodoro Timer audio playback error:", error, errorString);
            }
        }
    }

    KNotification.NotificationAction {
        id: startNextAction
        label: i18n("Start Next")
        onActivated: {
            if (!root.running) {
                root.startTimer();
            }
        }
    }

    KNotification.Notification {
        id: phaseNotificationWithAction
        componentName: "plasma_workspace"
        eventId: "notification"
        urgency: KNotification.Notification.NormalUrgency
        autoDelete: false
        actions: [startNextAction]
    }

    KNotification.Notification {
        id: phaseNotificationAuto
        componentName: "plasma_workspace"
        eventId: "notification"
        urgency: KNotification.Notification.NormalUrgency
        autoDelete: false
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: root.running ? i18n("Pause Timer") : (root.hasStarted ? i18n("Resume Timer") : i18n("Start Timer"))
            icon.name: root.running ? "media-playback-pause" : "media-playback-start"
            onTriggered: root.toggleTimer()
        },
        PlasmaCore.Action {
            text: i18n("Skip to Next Phase")
            icon.name: "media-skip-forward"
            onTriggered: root.skipPhase()
        },
        PlasmaCore.Action {
            text: i18n("Reset Current Timer")
            icon.name: "edit-reset"
            onTriggered: root.resetTimer()
        },
        PlasmaCore.Action {
            text: i18n("Reset Cycle")
            icon.name: "view-refresh"
            onTriggered: root.resetCycle()
        }
    ]

    compactRepresentation: CompactRepresentation {
        plasmoidItem: root
    }

    fullRepresentation: FullRepresentation {
        plasmoidItem: root
    }

    Component.onCompleted: {
        root.ensureTodayDate();
    }
}
