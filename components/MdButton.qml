import QtQuick
Item {
    id: b
    property var c
    property string text: ""
    property string icon: ""
    property bool iconTrailing: false
    property int variant: 0          
    property bool fullWidth: false
    property bool loading: false
    property string fontFamily: ""
    property string iconFamily: ""
    property int textSize: 15
    property int iconSize: 20
    property color accent: c ? c.primary : "#d0bcff"
    signal clicked()
    readonly property bool enabledState: enabled
    readonly property bool isIcon: variant === 4
    readonly property color fg: variant === 0 ? c.on_primary
                              : variant === 1 ? c.on_secondary_container
                              : accent
    readonly property color stateColor: variant === 0 ? c.on_primary
                                      : variant === 1 ? c.on_secondary_container
                                      : accent
    implicitHeight: isIcon ? 40 : (variant === 2 ? 40 : 48)
    implicitWidth: isIcon ? 40 : (contentRow.implicitWidth + (variant === 2 ? 24 : 44))
    width: fullWidth ? parent.width : implicitWidth
    height: implicitHeight
    clip: true
    opacity: enabled ? 1.0 : 0.38
    Behavior on opacity { NumberAnimation { duration: 120 } }
    Rectangle {
        id: bg
        anchors.fill: parent
        radius: b.isIcon ? width / 2 : height / 2
        color: b.variant === 0 ? b.c.primary
             : b.variant === 1 ? b.c.secondaryContainer
             : "transparent"
        border.width: b.variant === 3 ? 1 : 0
        border.color: b.c.outline
        clip: true
        Rectangle {
            id: stateLayer
            anchors.fill: parent
            radius: parent.radius
            color: b.stateColor
            opacity: ma.pressed ? 0.12 : (ma.containsMouse && b.enabled ? 0.08 : 0)
            Behavior on opacity { NumberAnimation { duration: 100 } }
        }
        Rectangle {
            id: ripple
            width: 0
            height: 0
            radius: width / 2
            color: b.stateColor
            opacity: 0
            property real cx: bg.width / 2
            property real cy: bg.height / 2
            x: cx - width / 2
            y: cy - height / 2
            ParallelAnimation {
                id: rippleAnim
                NumberAnimation { target: ripple; property: "width"; from: 0; to: b.width * 2.4; duration: 430; easing.type: Easing.OutCubic }
                NumberAnimation { target: ripple; property: "height"; from: 0; to: b.width * 2.4; duration: 430; easing.type: Easing.OutCubic }
                NumberAnimation { target: ripple; property: "opacity"; from: 0.14; to: 0; duration: 430 }
            }
        }
    }
    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 8
        Text {
            visible: b.loading
            text: "progress_activity"
            font.family: b.iconFamily
            font.pixelSize: b.iconSize
            color: b.fg
            anchors.verticalCenter: parent.verticalCenter
            RotationAnimation on rotation {
                running: b.loading
                loops: Animation.Infinite
                from: 0
                to: 360
                duration: 1000
            }
        }
        Text {
            visible: !b.loading && b.icon !== "" && !b.iconTrailing
            text: b.icon
            font.family: b.iconFamily
            font.pixelSize: b.iconSize
            color: b.fg
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            visible: b.text !== ""
            text: b.text
            font.family: b.fontFamily
            font.pixelSize: b.textSize
            font.weight: Font.Medium
            color: b.fg
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            visible: !b.loading && b.icon !== "" && b.iconTrailing
            text: b.icon
            font.family: b.iconFamily
            font.pixelSize: b.iconSize
            color: b.fg
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        enabled: b.enabled && !b.loading
        cursorShape: Qt.PointingHandCursor
        onPressed: function(mouse) {
            ripple.cx = mouse.x
            ripple.cy = mouse.y
            rippleAnim.restart()
        }
        onClicked: b.clicked()
    }
}
