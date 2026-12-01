import QtQuick
Item {
    id: menu
    property var c
    property var items: []
    property bool open: false
    property int menuWidth: 224
    property int origin: Item.TopLeft
    property string fontFamily: ""
    property string iconFamily: ""
    signal activated(int index)
    width: menuWidth
    height: card.height
    visible: opacity > 0.01
    opacity: open ? 1 : 0
    scale: open ? 1 : 0.92
    transformOrigin: origin
    z: 50
    Behavior on opacity { NumberAnimation { duration: 120 } }
    Behavior on scale { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }
    Rectangle {
        id: card
        width: menu.width
        height: column.height + 16
        radius: 12
        color: menu.c.surfaceContainerHigh
        border.width: 1
        border.color: Qt.rgba(menu.c.outlineVariant.r, menu.c.outlineVariant.g, menu.c.outlineVariant.b, 0.45)
        clip: true
        Column {
            id: column
            y: 8
            width: parent.width
            Repeater {
                model: menu.items
                delegate: Rectangle {
                    id: rowItem
                    required property var modelData
                    required property int index
                    width: column.width
                    height: 48
                    color: "transparent"
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: 8
                        color: menu.c.primary
                        opacity: rowMouse.containsMouse ? 0.10 : 0
                        Behavior on opacity { NumberAnimation { duration: 100 } }
                    }
                    Text {
                        id: leadingIcon
                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: rowItem.modelData.icon !== undefined ? rowItem.modelData.icon : ""
                        visible: text !== ""
                        font.family: menu.iconFamily
                        font.pixelSize: 20
                        color: menu.c.on_surface_variant
                    }
                    Text {
                        id: labelItem
                        anchors.left: leadingIcon.visible ? leadingIcon.right : parent.left
                        anchors.leftMargin: leadingIcon.visible ? 12 : 16
                        anchors.right: trailingIcon.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: rowItem.modelData.label !== undefined ? rowItem.modelData.label : ""
                        font.family: menu.fontFamily
                        font.pixelSize: 15
                        color: menu.c.on_surface
                        elide: Text.ElideRight
                    }
                    Text {
                        id: trailingIcon
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: rowItem.modelData.checked === true ? "check" : ""
                        visible: text !== ""
                        font.family: menu.iconFamily
                        font.pixelSize: 20
                        color: menu.c.primary
                    }
                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            menu.open = false
                            menu.activated(rowItem.index)
                        }
                    }
                }
            }
        }
    }
}
