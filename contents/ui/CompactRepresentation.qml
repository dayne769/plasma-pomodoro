pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import "pomodoro.js" as Pomodoro

Item {
    id: compactRoot

    required property var plasmoidItem

    readonly property bool isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool isHorizontal: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
    readonly property bool showText: compactRoot.plasmoidItem.showPanelTimerText
    readonly property bool showRing: compactRoot.plasmoidItem.showPanelProgressRing
    readonly property real ringProgress: compactRoot.plasmoidItem.remainingFraction
    readonly property color phaseColor: compactRoot.plasmoidItem.phaseColor
    readonly property bool isRunning: compactRoot.plasmoidItem.running

    readonly property int iconBoxSize: {
        const ref = compactRoot.isVertical ? width : height;
        const base = ref > 0 ? ref : Kirigami.Units.iconSizes.medium;
        return Math.max(18, Math.min(Kirigami.Units.iconSizes.huge, base - 4));
    }

    readonly property string verticalTimeText: (compactRoot.width > 0 && compactRoot.width < Kirigami.Units.gridUnit * 2.6)
        ? Pomodoro.formatCompactMinutes(compactRoot.plasmoidItem.remainingSeconds)
        : compactRoot.plasmoidItem.compactTimeText

    Layout.minimumWidth: {
        if (compactRoot.isVertical) {
            return 0;
        }
        return compactRoot.showText ? contentRow.implicitWidth + Kirigami.Units.smallSpacing * 2 : Math.max(height, compactRoot.iconBoxSize);
    }

    Layout.preferredWidth: {
        if (compactRoot.isVertical) {
            return -1;
        }
        return contentRow.implicitWidth + Kirigami.Units.smallSpacing * 2;
    }

    Layout.minimumHeight: {
        if (compactRoot.isVertical) {
            return compactRoot.showText ? contentCol.implicitHeight + Kirigami.Units.smallSpacing : Math.max(width, compactRoot.iconBoxSize);
        }
        if (compactRoot.isHorizontal) {
            return 0;
        }
        return Math.max(contentRow.implicitHeight + Kirigami.Units.smallSpacing, compactRoot.iconBoxSize);
    }

    Layout.preferredHeight: {
        if (compactRoot.isVertical) {
            return contentCol.implicitHeight + Kirigami.Units.smallSpacing;
        }
        if (compactRoot.isHorizontal) {
            return -1;
        }
        return contentRow.implicitHeight + Kirigami.Units.smallSpacing;
    }

    // Subtle hover/active pill background
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Kirigami.Units.cornerRadius
        color: {
            if (mouseArea.containsMouse) {
                return Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.10);
            }
            if (compactRoot.isRunning) {
                return Qt.rgba(compactRoot.phaseColor.r, compactRoot.phaseColor.g, compactRoot.phaseColor.b, 0.10);
            }
            return "transparent";
        }
    }

    // Horizontal / Desktop compact layout
    RowLayout {
        id: contentRow
        visible: !compactRoot.isVertical
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing

        Item {
            Layout.preferredWidth: compactRoot.iconBoxSize
            Layout.preferredHeight: compactRoot.iconBoxSize
            Layout.alignment: Qt.AlignVCenter

            CircularProgressRing {
                anchors.fill: parent
                visible: compactRoot.showRing
                progress: compactRoot.ringProgress
                accentColor: compactRoot.phaseColor
                trackColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.18)
                lineWidth: Math.max(2.0, compactRoot.iconBoxSize * 0.11)
            }

            Kirigami.Icon {
                anchors.centerIn: parent
                width: compactRoot.showRing ? Math.round(compactRoot.iconBoxSize * 0.62) : Math.round(compactRoot.iconBoxSize * 0.85)
                height: width
                source: Qt.resolvedUrl("icons/pomodoro.svg")
                opacity: compactRoot.isRunning ? 1.0 : 0.88
            }
        }

        PlasmaComponents3.Label {
            id: horizontalTimeLabel
            visible: compactRoot.showText
            Layout.alignment: Qt.AlignVCenter
            text: compactRoot.plasmoidItem.compactTimeText
            font.bold: compactRoot.isRunning
            font.features: ({ "tnum": 1 })
            font.pixelSize: Math.max(10, Math.min(Kirigami.Theme.defaultFont.pixelSize + 1, Math.round(compactRoot.iconBoxSize * 0.56)))
            color: compactRoot.isRunning ? compactRoot.phaseColor : Kirigami.Theme.textColor
        }
    }

    // Vertical panel compact layout
    ColumnLayout {
        id: contentCol
        visible: compactRoot.isVertical
        anchors.centerIn: parent
        spacing: 2

        Item {
            Layout.preferredWidth: compactRoot.iconBoxSize
            Layout.preferredHeight: compactRoot.iconBoxSize
            Layout.alignment: Qt.AlignHCenter

            CircularProgressRing {
                anchors.fill: parent
                visible: compactRoot.showRing
                progress: compactRoot.ringProgress
                accentColor: compactRoot.phaseColor
                trackColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.18)
                lineWidth: Math.max(2.0, compactRoot.iconBoxSize * 0.11)
            }

            Kirigami.Icon {
                anchors.centerIn: parent
                width: compactRoot.showRing ? Math.round(compactRoot.iconBoxSize * 0.62) : Math.round(compactRoot.iconBoxSize * 0.85)
                height: width
                source: Qt.resolvedUrl("icons/pomodoro.svg")
                opacity: compactRoot.isRunning ? 1.0 : 0.88
            }
        }

        PlasmaComponents3.Label {
            visible: compactRoot.showText
            Layout.alignment: Qt.AlignHCenter
            Layout.maximumWidth: compactRoot.width - 2
            text: compactRoot.verticalTimeText
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            font.bold: compactRoot.isRunning
            font.features: ({ "tnum": 1 })
            font.pixelSize: Math.max(9, Math.min(Kirigami.Theme.smallFont.pixelSize, Math.round(compactRoot.iconBoxSize * 0.34)))
            color: compactRoot.isRunning ? compactRoot.phaseColor : Kirigami.Theme.textColor
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor

        onClicked: function(mouse) {
            if (mouse.button === Qt.MiddleButton) {
                compactRoot.plasmoidItem.toggleTimer();
            } else {
                compactRoot.plasmoidItem.expanded = !compactRoot.plasmoidItem.expanded;
            }
        }
    }
}
