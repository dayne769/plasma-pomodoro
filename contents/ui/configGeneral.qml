import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs as Dialogs
import QtMultimedia
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasmoid
import "pomodoro.js" as Pomodoro

KCM.SimpleKCM {
    id: page

    property alias cfg_focusMinutes: focusSpin.value
    property alias cfg_shortBreakMinutes: shortBreakSpin.value
    property alias cfg_longBreakMinutes: longBreakSpin.value
    property alias cfg_longBreakInterval: intervalSpin.value
    property alias cfg_autoStartBreaks: autoBreaksCheck.checked
    property alias cfg_autoStartFocus: autoFocusCheck.checked
    property alias cfg_showNotifications: notificationsCheck.checked
    property alias cfg_playSound: playSoundCheck.checked
    property string cfg_soundPreset: "ocean-bell"
    property alias cfg_customSoundUrl: customSoundField.text
    property int cfg_soundVolume: 80
    property alias cfg_showPanelTimerText: panelTextCheck.checked
    property alias cfg_showPanelSeconds: panelSecondsCheck.checked
    property alias cfg_showPanelProgressRing: panelRingCheck.checked
    property alias cfg_useSystemThemeColors: systemColorsCheck.checked

    // Declared so AppletConfiguration initial-property assignment succeeds; synced in saveConfig()
    property string cfg_currentTaskLabel: ""
    property int cfg_completedTodayCount: 0
    property string cfg_completedTodayDate: ""

    property bool usingFallbackAudio: false
    property string soundErrorText: ""

    function saveConfig() {
        cfg_currentTaskLabel = Plasmoid.configuration.currentTaskLabel;
        cfg_completedTodayCount = Plasmoid.configuration.completedTodayCount;
        cfg_completedTodayDate = Plasmoid.configuration.completedTodayDate;
    }

    function presetIndexForId(id) {
        for (let i = 0; i < Pomodoro.SOUND_PRESETS.length; i++) {
            if (Pomodoro.SOUND_PRESETS[i].id === id) {
                return i;
            }
        }
        return 0;
    }

    function parseSpinValue(text, spinBox) {
        const parsed = parseInt(text, 10);
        if (isNaN(parsed)) {
            return spinBox.value;
        }
        return Math.max(spinBox.from, Math.min(spinBox.to, parsed));
    }

    function testAlertSound() {
        page.soundErrorText = "";
        const url = Pomodoro.resolveSoundUrl(page.cfg_soundPreset, page.cfg_customSoundUrl);
        if (!url) {
            page.soundErrorText = i18n("Enter an absolute audio file path or choose a file first.");
            return;
        }
        page.usingFallbackAudio = false;
        testAudioOutput.volume = page.cfg_soundVolume / 100.0;
        testPlayer.stop();
        testPlayer.source = url;
        testPlayer.play();
    }

    onCfg_soundPresetChanged: {
        page.soundErrorText = "";
        soundPresetCombo.currentIndex = page.presetIndexForId(page.cfg_soundPreset);
    }

    onCfg_soundVolumeChanged: {
        volumeSlider.value = page.cfg_soundVolume;
    }

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Timer Durations")
        }

        QQC2.SpinBox {
            id: focusSpin
            Kirigami.FormData.label: i18n("Focus duration:")
            from: 1
            to: 180
            editable: true
            textFromValue: function(value) { return i18n("%1 min", value); }
            valueFromText: function(text) { return page.parseSpinValue(text, focusSpin); }
        }

        QQC2.SpinBox {
            id: shortBreakSpin
            Kirigami.FormData.label: i18n("Short break duration:")
            from: 1
            to: 60
            editable: true
            textFromValue: function(value) { return i18n("%1 min", value); }
            valueFromText: function(text) { return page.parseSpinValue(text, shortBreakSpin); }
        }

        QQC2.SpinBox {
            id: longBreakSpin
            Kirigami.FormData.label: i18n("Long break duration:")
            from: 1
            to: 90
            editable: true
            textFromValue: function(value) { return i18n("%1 min", value); }
            valueFromText: function(text) { return page.parseSpinValue(text, longBreakSpin); }
        }

        QQC2.SpinBox {
            id: intervalSpin
            Kirigami.FormData.label: i18n("Long break every:")
            from: 1
            to: 12
            editable: true
            textFromValue: function(value) { return i18np("%1 session", "%1 sessions", value); }
            valueFromText: function(text) { return page.parseSpinValue(text, intervalSpin); }
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Automation & Alerts")
        }

        QQC2.CheckBox {
            id: autoBreaksCheck
            Kirigami.FormData.label: i18n("Auto-start:")
            text: i18n("Automatically start breaks after focus")
        }

        QQC2.CheckBox {
            id: autoFocusCheck
            text: i18n("Automatically start focus after breaks")
        }

        QQC2.CheckBox {
            id: notificationsCheck
            Kirigami.FormData.label: i18n("Notifications:")
            text: i18n("Show KDE desktop notification on completion")
        }

        QQC2.CheckBox {
            id: playSoundCheck
            Kirigami.FormData.label: i18n("Sound alert:")
            text: i18n("Play sound when a timer finishes")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Alert sound:")
            enabled: playSoundCheck.checked
            spacing: Kirigami.Units.smallSpacing

            QQC2.ComboBox {
                id: soundPresetCombo
                Layout.minimumWidth: Kirigami.Units.gridUnit * 11
                model: Pomodoro.SOUND_PRESETS
                textRole: "label"
                Component.onCompleted: currentIndex = page.presetIndexForId(page.cfg_soundPreset)
                onActivated: function(index) {
                    page.cfg_soundPreset = Pomodoro.SOUND_PRESETS[index].id;
                }
            }

            QQC2.Button {
                text: i18n("Test")
                icon.name: "media-playback-start"
                enabled: page.cfg_soundPreset !== "custom" || customSoundField.text.trim() !== ""
                onClicked: page.testAlertSound()
            }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Custom file:")
            visible: page.cfg_soundPreset === "custom"
            enabled: playSoundCheck.checked
            spacing: Kirigami.Units.smallSpacing

            QQC2.TextField {
                id: customSoundField
                Layout.minimumWidth: Kirigami.Units.gridUnit * 11
                placeholderText: i18n("/path/to/sound.ogg or Browse…")
                onTextEdited: page.soundErrorText = ""
            }

            QQC2.Button {
                text: i18n("Browse…")
                icon.name: "document-open"
                onClicked: fileDialog.open()
            }
        }

        Kirigami.InlineMessage {
            Layout.fillWidth: true
            type: Kirigami.MessageType.Error
            visible: page.soundErrorText !== ""
            text: page.soundErrorText
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Volume:")
            enabled: playSoundCheck.checked
            spacing: Kirigami.Units.smallSpacing

            QQC2.Slider {
                id: volumeSlider
                Layout.minimumWidth: Kirigami.Units.gridUnit * 10
                from: 0
                to: 100
                stepSize: 5
                Component.onCompleted: value = page.cfg_soundVolume
                onMoved: page.cfg_soundVolume = Math.round(value)
            }

            QQC2.Label {
                Layout.minimumWidth: Kirigami.Units.gridUnit * 2.5
                text: i18n("%1%", page.cfg_soundVolume)
            }
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Panel & Appearance")
        }

        QQC2.CheckBox {
            id: panelTextCheck
            Kirigami.FormData.label: i18n("Panel widget:")
            text: i18n("Show countdown text next to icon")
        }

        QQC2.CheckBox {
            id: panelSecondsCheck
            enabled: panelTextCheck.checked
            text: i18n("Show seconds (MM:SS) in panel")
        }

        QQC2.CheckBox {
            id: panelRingCheck
            text: i18n("Show circular progress ring around panel icon")
        }

        QQC2.CheckBox {
            id: systemColorsCheck
            Kirigami.FormData.label: i18n("Colors:")
            text: i18n("Use Plasma system theme colors instead of Pomodoro accents")
        }
    }

    AudioOutput {
        id: testAudioOutput
        volume: page.cfg_soundVolume / 100.0
    }

    MediaPlayer {
        id: testPlayer
        audioOutput: testAudioOutput
        onErrorOccurred: function(error, errorString) {
            if (!page.usingFallbackAudio && page.cfg_soundPreset !== "custom") {
                page.usingFallbackAudio = true;
                testPlayer.source = Pomodoro.resolveFallbackSoundUrl(page.cfg_soundPreset);
                testPlayer.play();
            } else {
                page.soundErrorText = errorString || i18n("Unable to play the selected audio file.");
            }
        }
    }

    Dialogs.FileDialog {
        id: fileDialog
        title: i18n("Choose Alert Sound")
        nameFilters: [i18n("Audio files (*.oga *.ogg *.wav *.mp3 *.flac *.opus)"), i18n("All files (*)")]
        onAccepted: {
            page.soundErrorText = "";
            customSoundField.text = selectedFile.toString();
        }
    }
}
