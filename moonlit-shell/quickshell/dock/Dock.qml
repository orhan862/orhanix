import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import "../services"

// Dock de aplicaciones, abajo, con auto-ocultado.
//
// Cómo funciona el auto-ocultado: son DOS ventanas. `trigger` es una tira
// invisible de 2 px pegada al borde inferior que solo detecta el ratón;
// cuando pasas por encima aparece `dock`, que es la ventana real. Así no
// hace falta enmascarar regiones y el dock nunca roba clics cuando está
// oculto. Ninguna de las dos reserva espacio (exclusiveZone: 0), así que
// tus ventanas siguen usando la pantalla entera.
Scope {
    id: root

    required property var screen

    property bool revealed: !Config.dockAutohide
    readonly property int  iconSize: Config.dockIconSize
    readonly property int  padding:  10
    readonly property int  spacing:  8

    // Al salir el ratón no se esconde de golpe: da margen para llegar al dock.
    Timer {
        id: hideTimer
        interval: 400
        onTriggered: if (Config.dockAutohide) root.revealed = false
    }

    function keepOpen() { hideTimer.stop(); root.revealed = true }
    function scheduleHide() { if (Config.dockAutohide) hideTimer.restart() }

    // ── Lista de apps ────────────────────────────────────────────────────
    // Cada entrada del config es el ID de un .desktop (sin la extensión).
    readonly property var apps: Config.dockApps

    // ¿Hay alguna ventana abierta de esta app? Compara el appId del toplevel
    // de Wayland con el ID del .desktop, tolerando mayúsculas y sufijos.
    function toplevelFor(appId) {
        if (!ToplevelManager.toplevels) return null
        var list = ToplevelManager.toplevels.values
        var needle = appId.toLowerCase()
        var shortNeedle = needle.split(".").pop()
        for (var i = 0; i < list.length; i++) {
            var cls = (list[i].appId || "").toLowerCase()
            if (cls === needle || cls === shortNeedle ||
                cls.indexOf(needle) !== -1 || (shortNeedle.length > 3 && cls.indexOf(shortNeedle) !== -1))
                return list[i]
        }
        return null
    }

    function launchOrFocus(appId) {
        var tl = root.toplevelFor(appId)
        if (tl) {
            // Ya está abierta: la activamos por el protocolo de Wayland.
            // Hyprland lo respeta y salta al escritorio donde esté.
            tl.activate()
            return
        }
        var entry = DesktopEntries.byId(appId)
        if (entry) entry.execute()
    }

    // ── Tira invisible que detecta el ratón en el borde inferior ─────────
    PanelWindow {
        id: trigger
        screen:  root.screen
        visible: Config.dockEnabled && Config.dockAutohide && !root.revealed
        anchors { bottom: true; left: true; right: true }
        implicitHeight: 2
        exclusiveZone: 0
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: root.keepOpen()
        }
    }

    // ── El dock ──────────────────────────────────────────────────────────
    PanelWindow {
        id: dock
        screen:  root.screen
        visible: Config.dockEnabled && root.revealed
        anchors { bottom: true; left: true; right: true }
        implicitHeight: root.iconSize + root.padding * 2 + 16
        exclusiveZone: 0
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            onEntered: root.keepOpen()
            onExited:  root.scheduleHide()
        }

        // Fondo: misma estética que la barra (isla flotante translúcida)
        Rectangle {
            id: dockBg
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 8
            width:  appRow.width  + root.padding * 2
            height: appRow.height + root.padding * 2
            radius: Config.barStyle === "classic" ? 8 : height / 2.6

            color: Qt.rgba(Config.mantle.r, Config.mantle.g, Config.mantle.b, Config.barOpacity)
            border.width: 1
            border.color: Qt.rgba(Config.surface0.r, Config.surface0.g, Config.surface0.b, 0.8)

            // Aparece deslizándose desde abajo
            transform: Translate {
                y: root.revealed ? 0 : dockBg.height + 20
                Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            }

            Row {
                id: appRow
                anchors.centerIn: parent
                spacing: root.spacing

                Repeater {
                    model: root.apps

                    delegate: Item {
                        id: appItem
                        required property string modelData

                        readonly property var entry:   DesktopEntries.byId(modelData)
                        readonly property bool running: root.toplevelFor(modelData) !== null
                        readonly property string label: entry ? entry.name : modelData

                        width:  root.iconSize + 8
                        height: root.iconSize + 12

                        // Fondo al pasar por encima
                        Rectangle {
                            anchors.fill: parent
                            radius: 12
                            color: Qt.rgba(Config.surface0.r, Config.surface0.g, Config.surface0.b,
                                           mouse.containsMouse ? 0.9 : 0)
                            Behavior on color { ColorAnimation { duration: 130 } }
                        }

                        Image {
                            id: icon
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: 2
                            width:  root.iconSize
                            height: root.iconSize
                            sourceSize.width:  root.iconSize * 2
                            sourceSize.height: root.iconSize * 2
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            source: Quickshell.iconPath(
                                appItem.entry ? appItem.entry.icon : appItem.modelData,
                                "application-x-executable")

                            // Rebote sutil al pasar el ratón
                            scale: mouse.containsMouse ? 1.14 : 1.0
                            Behavior on scale {
                                NumberAnimation { duration: 180; easing.type: Easing.OutBack }
                            }
                        }

                        // Punto indicador: la app está abierta
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            width:  appItem.running ? 5 : 0
                            height: 5
                            radius: 2.5
                            color:  Config.accent
                            opacity: appItem.running ? 1 : 0
                            Behavior on width   { NumberAnimation { duration: 160 } }
                            Behavior on opacity { NumberAnimation { duration: 160 } }
                        }

                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: {
                                root.keepOpen()
                                tooltip.label   = appItem.label
                                tooltip.anchorX = appItem.mapToItem(null, appItem.width / 2, 0).x
                            }
                            onExited:  tooltip.label = ""
                            onClicked: root.launchOrFocus(appItem.modelData)
                        }
                    }
                }

                // Separador
                Rectangle {
                    width: 1
                    height: root.iconSize * 0.6
                    anchors.verticalCenter: parent.verticalCenter
                    color: Qt.rgba(Config.surface2.r, Config.surface2.g, Config.surface2.b, 0.6)
                }

                // Botón del lanzador (rofi)
                Item {
                    width:  root.iconSize + 8
                    height: root.iconSize + 12

                    Rectangle {
                        anchors.fill: parent
                        radius: 12
                        color: Qt.rgba(Config.surface0.r, Config.surface0.g, Config.surface0.b,
                                       launcherMouse.containsMouse ? 0.9 : 0)
                        Behavior on color { ColorAnimation { duration: 130 } }
                    }

                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -3
                        text: "󰀻"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: root.iconSize * 0.62
                        color: launcherMouse.containsMouse ? Config.accent : Config.subtext1
                        scale: launcherMouse.containsMouse ? 1.14 : 1.0
                        Behavior on color { ColorAnimation { duration: 130 } }
                        Behavior on scale {
                            NumberAnimation { duration: 180; easing.type: Easing.OutBack }
                        }
                    }

                    MouseArea {
                        id: launcherMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.keepOpen()
                        onClicked: Hyprland.dispatch('hl.dsp.exec_cmd("rofi -show combi")')
                    }
                }
            }
        }

        // ── Etiqueta con el nombre de la app ─────────────────────────────
        // Se dibuja fuera del Row para que no altere su tamaño.
        Rectangle {
            id: tooltip
            property string label: ""
            property real   anchorX: 0

            visible: label !== ""
            x: Math.max(6, Math.min(parent.width - width - 6, anchorX - width / 2))
            anchors.bottom: dockBg.top
            anchors.bottomMargin: 6
            width:  tooltipText.implicitWidth + 18
            height: tooltipText.implicitHeight + 10
            radius: 7
            color: Qt.rgba(Config.crust.r, Config.crust.g, Config.crust.b, 0.95)
            border.width: 1
            border.color: Qt.rgba(Config.surface1.r, Config.surface1.g, Config.surface1.b, 0.9)

            Text {
                id: tooltipText
                anchors.centerIn: parent
                text: tooltip.label
                color: Config.text
                font.pixelSize: 12
            }
        }
    }
}
