// modules/frame/ScreenFrame.qml

import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config

Variants {
    model: Quickshell.screens

    Scope {
        id: scope

        required property ShellScreen modelData

        readonly property bool hasFullscreen: Hyprland.focusedWorkspace?.hasFullscreen ?? false
        readonly property int frameThickness: Math.round(8 * Colors.scale)
        readonly property int barHeight: Math.round(32 * Colors.scale)
        readonly property int innerRadius: Math.round(16 * Colors.scale)

        // Reserve space on left, right, and bottom so tiled windows sit inside the frame.
        // Top space is already reserved by Bar.qml.
        PanelWindow {
            screen: scope.modelData
            anchors.left: true
            implicitWidth: scope.frameThickness
            implicitHeight: 1
            color: "transparent"
            exclusionMode: ExclusionMode.Auto
            mask: Region {}
        }

        PanelWindow {
            screen: scope.modelData
            anchors.right: true
            implicitWidth: scope.frameThickness
            implicitHeight: 1
            color: "transparent"
            exclusionMode: ExclusionMode.Auto
            mask: Region {}
        }

        PanelWindow {
            screen: scope.modelData
            anchors.bottom: true
            implicitWidth: 1
            implicitHeight: scope.frameThickness
            color: "transparent"
            exclusionMode: ExclusionMode.Auto
            mask: Region {}
        }

        // Visual screen frame overlay (completely click-through)
        PanelWindow {
            id: frameWin

            screen: scope.modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Top
            mask: Region {}

            property real fsProgress: scope.hasFullscreen ? 1 : 0
            Behavior on fsProgress {
                NumberAnimation {
                    duration: Motion.normal
                    easing.type: Motion.easeOut
                }
            }

            readonly property real t: scope.frameThickness * (1 - fsProgress)
            readonly property real topT: scope.barHeight * (1 - fsProgress)
            readonly property real r: scope.innerRadius * (1 - fsProgress)

            Item {
                id: frameLayer
                anchors.fill: parent
                opacity: 1 - frameWin.fsProgress

                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    blurMax: 16
                    shadowBlur: 0.85
                    shadowColor: Qt.alpha(Colors.crust, 0.78 * (1 - frameWin.fsProgress))
                }

                Shape {
                    id: frameShape
                    anchors.fill: parent
                    layer.enabled: true
                    layer.samples: 4

                    readonly property real ix: frameWin.t
                    readonly property real iy: frameWin.topT
                    readonly property real iw: Math.max(0, width - frameWin.t * 2)
                    readonly property real ih: Math.max(0, height - frameWin.topT - frameWin.t)
                    readonly property real ir: Math.min(frameWin.r, iw / 2, ih / 2)

                    // Filled frame: outer screen rect minus inner rounded cutout
                    ShapePath {
                        fillColor: Colors.barBg
                        strokeColor: "transparent"
                        fillRule: ShapePath.OddEvenFill

                        // Outer rectangle
                        startX: 0; startY: 0
                        PathLine { x: frameShape.width; y: 0 }
                        PathLine { x: frameShape.width; y: frameShape.height }
                        PathLine { x: 0; y: frameShape.height }
                        PathLine { x: 0; y: 0 }

                        // Inner rounded rectangle cutout
                        PathMove { x: frameShape.ix + frameShape.ir; y: frameShape.iy }
                        PathLine { x: frameShape.ix + frameShape.iw - frameShape.ir; y: frameShape.iy }
                        PathArc {
                            x: frameShape.ix + frameShape.iw
                            y: frameShape.iy + frameShape.ir
                            radiusX: frameShape.ir; radiusY: frameShape.ir
                        }
                        PathLine { x: frameShape.ix + frameShape.iw; y: frameShape.iy + frameShape.ih - frameShape.ir }
                        PathArc {
                            x: frameShape.ix + frameShape.iw - frameShape.ir
                            y: frameShape.iy + frameShape.ih
                            radiusX: frameShape.ir; radiusY: frameShape.ir
                        }
                        PathLine { x: frameShape.ix + frameShape.ir; y: frameShape.iy + frameShape.ih }
                        PathArc {
                            x: frameShape.ix
                            y: frameShape.iy + frameShape.ih - frameShape.ir
                            radiusX: frameShape.ir; radiusY: frameShape.ir
                        }
                        PathLine { x: frameShape.ix; y: frameShape.iy + frameShape.ir }
                        PathArc {
                            x: frameShape.ix + frameShape.ir
                            y: frameShape.iy
                            radiusX: frameShape.ir; radiusY: frameShape.ir
                        }
                    }

                    // Crisp inner hairline border
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: Qt.alpha(Colors.overlay, 0.5)
                        strokeWidth: Math.max(1, Math.round(1 * Colors.scale))

                        startX: frameShape.ix + frameShape.ir
                        startY: frameShape.iy
                        PathLine { x: frameShape.ix + frameShape.iw - frameShape.ir; y: frameShape.iy }
                        PathArc {
                            x: frameShape.ix + frameShape.iw
                            y: frameShape.iy + frameShape.ir
                            radiusX: frameShape.ir; radiusY: frameShape.ir
                        }
                        PathLine { x: frameShape.ix + frameShape.iw; y: frameShape.iy + frameShape.ih - frameShape.ir }
                        PathArc {
                            x: frameShape.ix + frameShape.iw - frameShape.ir
                            y: frameShape.iy + frameShape.ih
                            radiusX: frameShape.ir; radiusY: frameShape.ir
                        }
                        PathLine { x: frameShape.ix + frameShape.ir; y: frameShape.iy + frameShape.ih }
                        PathArc {
                            x: frameShape.ix
                            y: frameShape.iy + frameShape.ih - frameShape.ir
                            radiusX: frameShape.ir; radiusY: frameShape.ir
                        }
                        PathLine { x: frameShape.ix; y: frameShape.iy + frameShape.ir }
                        PathArc {
                            x: frameShape.ix + frameShape.ir
                            y: frameShape.iy
                            radiusX: frameShape.ir; radiusY: frameShape.ir
                        }
                    }
                }
            }
        }
    }
}
