// modules/popup/PopupCard.qml

import QtQuick
import QtQuick.Layouts
import qs.config

Item {
    id: root

    property string title: ""
    property string body: ""
    property string glyph: ""
    property string imageSource: ""
    property color accent: Colors.blue
    property int timeout: 5000      // ms, 0 = stays until clicked
    property bool closing: false    // set by the host to force the exit animation

    // reason: "user" | "timeout" | "closed"
    signal finished(string reason)

    // 1 = off-screen to the right, 0 = in place
    property real slide: 1
    // 0 = slot has no height, 1 = full height (lets neighbours glide up/down)
    property real collapse: 0
    // 1 -> 0 timeout bar
    property real progress: 1

    property bool _leaving: false
    property string _reason: "timeout"

    width: Math.round(360 * Colors.scale)
    height: card.height * collapse
    opacity: 1 - slide

    function close(reason) {
        if (_leaving)
            return;
        _leaving = true;
        _reason = reason;
        enterAnim.stop();
        progressAnim.stop();
        exitAnim.start();
    }

    onClosingChanged: if (closing) close("closed")
    Component.onCompleted: enterAnim.start()

    // Slot opens first, then the card slides in from the screen edge
    SequentialAnimation {
        id: enterAnim
        NumberAnimation {
            target: root
            property: "collapse"
            to: 1
            duration: Motion.collapse
            easing.type: Motion.easeOut
        }
        NumberAnimation {
            target: root
            property: "slide"
            to: 0
            duration: Motion.enter
            easing.type: Motion.easeOut
        }
        ScriptAction {
            script: if (root.timeout > 0) progressAnim.start()
        }
    }

    SequentialAnimation {
        id: exitAnim
        NumberAnimation {
            target: root
            property: "slide"
            to: 1
            duration: Motion.exit
            easing.type: Motion.easeIn
        }
        NumberAnimation {
            target: root
            property: "collapse"
            to: 0
            duration: Motion.collapse
            easing.type: Motion.easeOut
        }
        ScriptAction {
            script: root.finished(root._reason)
        }
    }

    // Drives the timeout; pauses while the mouse is over the card
    NumberAnimation {
        id: progressAnim
        target: root
        property: "progress"
        from: 1
        to: 0
        duration: root.timeout
        paused: hover.hovered
        onFinished: if (!root._leaving) root.close("timeout")
    }

    Rectangle {
        id: card
        x: root.slide * (root.width + Math.round(24 * Colors.scale))
        width: root.width
        implicitHeight: row.implicitHeight + Math.round(28 * Colors.scale)
        height: implicitHeight
        radius: Math.round(16 * Colors.scale)
        color: Colors.barBg
        border.width: 1
        border.color: Qt.alpha(Colors.text, 0.10)

        HoverHandler {
            id: hover
            cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
            onTapped: root.close("user")
        }

        RowLayout {
            id: row
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: Math.round(14 * Colors.scale)
            }
            spacing: Math.round(12 * Colors.scale)

            Item {
                Layout.preferredWidth: Math.round(40 * Colors.scale)
                Layout.preferredHeight: Math.round(40 * Colors.scale)
                Layout.alignment: Qt.AlignTop

                Image {
                    anchors.fill: parent
                    visible: root.imageSource !== ""
                    source: root.imageSource
                    sourceSize: Qt.size(Math.round(80 * Colors.scale), Math.round(80 * Colors.scale))
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                }
                Text {
                    anchors.centerIn: parent
                    visible: root.imageSource === ""
                    text: root.glyph
                    color: root.accent
                    font.family: "Maple Mono NF"
                    font.pixelSize: Math.round(30 * Colors.scale)
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Math.round(2 * Colors.scale)

                Text {
                    Layout.fillWidth: true
                    text: root.title
                    color: Colors.text
                    font.pixelSize: Math.round(14 * Colors.scale)
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
                Text {
                    Layout.fillWidth: true
                    visible: root.body !== ""
                    text: root.body
                    color: Colors.subtext0
                    font.pixelSize: Math.round(12 * Colors.scale)
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                }
            }
        }

        // Timeout bar
        Rectangle {
            visible: root.timeout > 0
            anchors {
                left: parent.left
                bottom: parent.bottom
                leftMargin: Math.round(14 * Colors.scale)
                bottomMargin: Math.round(6 * Colors.scale)
            }
            height: Math.max(2, Math.round(3 * Colors.scale))
            radius: height / 2
            width: (parent.width - Math.round(28 * Colors.scale)) * root.progress
            color: Qt.alpha(root.accent, 0.8)
        }
    }
}
