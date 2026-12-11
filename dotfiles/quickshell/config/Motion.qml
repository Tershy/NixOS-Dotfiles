// config/Motion.qml
pragma Singleton
import Quickshell
import QtQuick

Singleton {
    // --- Durations (ms) --------------------------------------------------
    readonly property int fast: 120       // hover / color transitions
    readonly property int collapse: 150   // slot collapse/expand, focus ring
    readonly property int normal: 200     // overlay fade, popup list move
    readonly property int exit: 260       // card slide-out
    readonly property int enter: 380      // card slide-in
    readonly property int slow: 500       // launcher slide / height

    // --- Easing curves ---------------------------------------------------
    readonly property int easeOut: Easing.OutCubic
    readonly property int easeIn: Easing.InCubic
    readonly property int easeInOut: Easing.InOutCubic
}
