import QtQuick
Item {
    id: dlg
    property var c
    property bool open: false
    property string title: ""
    property string body: ""
    property string icon: "power_settings_new"
    property string confirmText: "Confirm"
    property string cancelText: "Cancel"
    property bool destructive: false
    property string fontFamily: ""
    property string iconFamily: ""
    signal confirmed()
    signal cancelled()
    visible: opacity > 0.01
    opacity: open ? 1 : 0
    z: 200
    Behavior on opacity { NumberAnimation { duration: 150 } }
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.55)
        MouseArea {
            anchors.fill: parent
            onClicked: dlg.cancelled()
        }
    }
    Rectangle {
        id: box
        width: Math.min(360, dlg.width - 48)
        height: content.implicitHeight + 48
        anchors.centerIn: parent
        radius: 28
        color: dlg.c.surfaceContainerHigh
        border.width: 1
        border.color: Qt.rgba(dlg.c.outlineVariant.r, dlg.c.outlineVariant.g, dlg.c.outlineVariant.b, 0.45)
        scale: dlg.open ? 1 : 0.9
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Column {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 0
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: dlg.icon
                visible: text !== ""
                font.family: dlg.iconFamily
                font.pixelSize: 28
                color: dlg.destructive ? dlg.c.error : dlg.c.primary
            }
            Item { width: 1; height: 16 }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: dlg.title
                wrapMode: Text.WordWrap
                font.family: dlg.fontFamily
                font.pixelSize: 20
                font.weight: Font.Medium
                color: dlg.c.on_surface
            }
            Item { width: 1; height: 10 }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: dlg.body
                wrapMode: Text.WordWrap
                visible: text !== ""
                font.family: dlg.fontFamily
                font.pixelSize: 14
                lineHeight: 1.35
                color: dlg.c.on_surface_variant
            }
            Item { width: 1; height: 20 }
            Row {
                width: parent.width
                layoutDirection: Qt.RightToLeft
                spacing: 8
                MdButton {
                    c: dlg.c
                    variant: 2
                    text: dlg.confirmText
                    fontFamily: dlg.fontFamily
                    accent: dlg.destructive ? dlg.c.error : dlg.c.primary
                    onClicked: dlg.confirmed()
                }
                MdButton {
                    c: dlg.c
                    variant: 2
                    text: dlg.cancelText
                    fontFamily: dlg.fontFamily
                    accent: dlg.c.on_surface_variant
                    onClicked: dlg.cancelled()
                }
            }
        }
    }
}
