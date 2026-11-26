// ClaudeUsageWidget.qml — "󰚩 12·49%" for a bar or notch.
//
//   hover        -> shows when each window resets ("5h 16:10 · 7d Thu 04:00")
//   left click   -> opens claude.ai/settings/usage
//   right click  -> refreshes now
//
// Hidden until the first data arrives. All looks are plain properties so it
// fits any theme.
import QtQuick
import Quickshell

Item {
    id: root

    property color color: "#e6e6e6"
    property color warnColor: "#e5c07b"
    property color critColor: "#e06c75"
    property color staleColor: "#808080"
    property string icon: "󰚩"            // nerd-font robot; set "" to hide
    property string iconFont: "Symbols Nerd Font"
    property string fontFamily: ""
    property int fontSize: 12
    property int iconSize: 14
    property int spacing: 5
    property bool showResetsOnHover: true

    readonly property color currentColor: ClaudeUsage.stale ? staleColor
        : ClaudeUsage.level === "crit" ? critColor
        : ClaudeUsage.level === "warn" ? warnColor
        : color

    visible: ClaudeUsage.available
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.spacing

        Text {
            visible: root.icon.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: root.currentColor
            font.family: root.iconFont
            font.pixelSize: root.iconSize
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: (root.showResetsOnHover && ma.containsMouse)
                ? "5h " + ClaudeUsage.resetLabel(ClaudeUsage.sessionResets)
                  + " · 7d " + ClaudeUsage.resetLabel(ClaudeUsage.weeklyResets)
                : ClaudeUsage.sessionPct + "·" + ClaudeUsage.weeklyPct + "%"
            color: root.currentColor
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.features: ({ "tnum": 1 })
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: function (m) {
            if (m.button === Qt.RightButton) ClaudeUsage.refresh();
            else Quickshell.execDetached(["xdg-open", "https://claude.ai/settings/usage"]);
        }
    }
}
