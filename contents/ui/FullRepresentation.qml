pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import "pomodoro.js" as Pomodoro

PlasmaExtras.Representation {
    id: fullRoot

    required property var plasmoidItem

    Layout.minimumWidth: Kirigami.Units.gridUnit * 19
    Layout.minimumHeight: Kirigami.Units.gridUnit * 23
    Layout.preferredWidth: Kirigami.Units.gridUnit * 21
    Layout.preferredHeight: Kirigami.Units.gridUnit * 25

    collapseMarginsHint: true

    readonly property color phaseColor: fullRoot.plasmoidItem.phaseColor
    readonly property int longBreakInterval: fullRoot.plasmoidItem.longBreakInterval
    readonly property int completedInCycle: fullRoot.plasmoidItem.completedInCycle

    header: PlasmaExtras.PlasmoidHeading {
        contentItem: RowLayout {
            spacing: Kirigami.Units.smallSpacing

            // Segmented Phase Selector
            RowLayout {
                Layout.fillWidth: true
                spacing: 2

                Repeater {
                    model: [
                        { id: Pomodoro.PHASE_FOCUS, label: i18n("Focus") },
                        { id: Pomodoro.PHASE_SHORT_BREAK, label: i18n("Short") },
                        { id: Pomodoro.PHASE_LONG_BREAK, label: i18n("Long") }
                    ]

                    delegate: PlasmaComponents3.ToolButton {
                        id: phaseTab
                        required property var modelData
                        readonly property bool isCurrent: fullRoot.plasmoidItem.phase === modelData.id

                        Layout.fillWidth: true
                        text: modelData.label
                        checkable: true
                        font.bold: isCurrent

                        Binding {
                            target: phaseTab
                            property: "checked"
                            value: phaseTab.isCurrent
                        }

                        onClicked: {
                            if (fullRoot.plasmoidItem.phase !== modelData.id) {
                                fullRoot.plasmoidItem.setPhase(modelData.id, false);
                            }
                        }
                    }
                }
            }

            PlasmaComponents3.ToolButton {
                icon.name: fullRoot.plasmoidItem.playSound ? "audio-volume-high" : "audio-volume-muted"
                onClicked: fullRoot.plasmoidItem.toggleSoundMuted()
                PlasmaComponents3.ToolTip.visible: hovered
                PlasmaComponents3.ToolTip.text: fullRoot.plasmoidItem.playSound
                    ? i18n("Mute completion sound")
                    : i18n("Unmute completion sound")
            }

            PlasmaComponents3.ToolButton {
                icon.name: "configure"
                onClicked: {
                    const cfgAction = Plasmoid.internalAction("configure");
                    if (cfgAction) {
                        cfgAction.trigger();
                    }
                }
                PlasmaComponents3.ToolTip.visible: hovered
                PlasmaComponents3.ToolTip.text: i18n("Configure Pomodoro Timer")
            }
        }
    }

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        // Circular Countdown Hero
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: Kirigami.Units.gridUnit * 12

            readonly property real dialSize: Math.max(140, Math.min(width - Kirigami.Units.largeSpacing * 2, height - Kirigami.Units.smallSpacing))

            Item {
                id: dialContainer
                anchors.centerIn: parent
                width: parent.dialSize
                height: parent.dialSize

                CircularProgressRing {
                    id: mainRing
                    anchors.fill: parent
                    progress: fullRoot.plasmoidItem.remainingFraction
                    accentColor: fullRoot.phaseColor
                    trackColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.14)
                    lineWidth: Math.max(8, Math.round(dialContainer.width * 0.06))
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: dialContainer.width * 0.72
                    spacing: Kirigami.Units.smallSpacing / 2

                    PlasmaComponents3.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: fullRoot.plasmoidItem.phaseLabel.toUpperCase()
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        font.bold: true
                        font.letterSpacing: 1.1
                        color: fullRoot.phaseColor
                    }

                    PlasmaComponents3.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: fullRoot.plasmoidItem.formattedTime
                        font.pixelSize: Math.max(28, Math.round(dialContainer.width * 0.22))
                        font.bold: true
                        font.features: ({ "tnum": 1 })
                    }

                    PlasmaComponents3.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: fullRoot.plasmoidItem.statusLabel
                        font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                        opacity: 0.72
                    }

                    // Cycle progress dots
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: Kirigami.Units.smallSpacing / 2
                        spacing: Kirigami.Units.smallSpacing

                        Repeater {
                            model: fullRoot.longBreakInterval

                            delegate: Rectangle {
                                required property int index
                                readonly property bool done: index < fullRoot.completedInCycle
                                readonly property bool activeNow: fullRoot.plasmoidItem.phase === Pomodoro.PHASE_FOCUS
                                    && index === fullRoot.completedInCycle

                                width: activeNow ? 10 : 8
                                height: activeNow ? 10 : 8
                                radius: width / 2
                                anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                                color: done
                                    ? fullRoot.phaseColor
                                    : (activeNow
                                        ? Qt.rgba(fullRoot.phaseColor.r, fullRoot.phaseColor.g, fullRoot.phaseColor.b, 0.35)
                                        : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.22))
                                border.width: activeNow ? 1.5 : 0
                                border.color: fullRoot.phaseColor
                            }
                        }
                    }
                }
            }
        }

        // Primary Transport Controls
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Kirigami.Units.largeSpacing

            PlasmaComponents3.RoundButton {
                implicitWidth: Kirigami.Units.gridUnit * 2.4
                implicitHeight: Kirigami.Units.gridUnit * 2.4
                icon.name: "edit-reset"
                onClicked: fullRoot.plasmoidItem.resetTimer()
                PlasmaComponents3.ToolTip.visible: hovered
                PlasmaComponents3.ToolTip.text: i18n("Reset current timer")
            }

            PlasmaComponents3.Button {
                id: playPauseBtn
                implicitWidth: Kirigami.Units.gridUnit * 7.5
                implicitHeight: Kirigami.Units.gridUnit * 2.6
                highlighted: true
                icon.name: fullRoot.plasmoidItem.running ? "media-playback-pause" : "media-playback-start"
                text: fullRoot.plasmoidItem.running
                    ? i18n("Pause")
                    : (fullRoot.plasmoidItem.hasStarted ? i18n("Resume") : i18n("Start"))
                onClicked: fullRoot.plasmoidItem.toggleTimer()
            }

            PlasmaComponents3.RoundButton {
                implicitWidth: Kirigami.Units.gridUnit * 2.4
                implicitHeight: Kirigami.Units.gridUnit * 2.4
                icon.name: "media-skip-forward"
                onClicked: fullRoot.plasmoidItem.skipPhase()
                PlasmaComponents3.ToolTip.visible: hovered
                PlasmaComponents3.ToolTip.text: i18n("Skip to next phase")
            }
        }

        // Quick +1m / -1m Time Adjustments
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents3.ToolButton {
                text: i18n("-1 min")
                enabled: fullRoot.plasmoidItem.remainingSeconds > 60
                onClicked: fullRoot.plasmoidItem.adjustMinutes(-1)
            }

            PlasmaComponents3.ToolButton {
                text: i18n("+1 min")
                onClicked: fullRoot.plasmoidItem.adjustMinutes(1)
            }

            PlasmaComponents3.ToolButton {
                text: i18n("+5 min")
                onClicked: fullRoot.plasmoidItem.adjustMinutes(5)
            }
        }

        // Focus Task Input
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.largeSpacing
            Layout.rightMargin: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents3.TextField {
                id: taskField
                Layout.fillWidth: true
                placeholderText: i18n("What are you focusing on?")
                text: Plasmoid.configuration.currentTaskLabel || ""
                onTextEdited: {
                    Plasmoid.configuration.currentTaskLabel = text;
                }

                Connections {
                    target: Plasmoid.configuration
                    function onCurrentTaskLabelChanged() {
                        const nextVal = Plasmoid.configuration.currentTaskLabel || "";
                        if (taskField.text !== nextVal) {
                            taskField.text = nextVal;
                        }
                    }
                }
            }

            PlasmaComponents3.ToolButton {
                visible: taskField.text.length > 0
                icon.name: "edit-clear"
                onClicked: {
                    Plasmoid.configuration.currentTaskLabel = "";
                }
                PlasmaComponents3.ToolTip.visible: hovered
                PlasmaComponents3.ToolTip.text: i18n("Clear task note")
            }
        }
    }

    footer: PlasmaExtras.PlasmoidHeading {
        contentItem: RowLayout {
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
                source: Qt.resolvedUrl("icons/pomodoro.svg")
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: i18n("Completed today: %1", fullRoot.plasmoidItem.completedToday)
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                opacity: 0.85
            }

            PlasmaComponents3.ToolButton {
                text: i18n("Reset Cycle")
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                onClicked: fullRoot.plasmoidItem.resetCycle()
                PlasmaComponents3.ToolTip.visible: hovered
                PlasmaComponents3.ToolTip.text: i18n("Reset cycle progress to Focus 1/%1 (keeps today's count)", fullRoot.longBreakInterval)
            }
        }
    }
}
