import QtQuick
Item {
    id: tf
    property var c
    property string label: ""
    property bool password: false
    property bool showReveal: false
    property bool reveal: false
    property bool error: false
    property string fontFamily: ""
    property string iconFamily: ""
    property alias text: input.text
    readonly property bool focused: input.activeFocus
    signal accepted()
    implicitHeight: 56
    implicitWidth: 240
    width: parent ? parent.width : implicitWidth
    function forceFocus() { input.forceActiveFocus() }
    function clear() { input.text = "" }
    Rectangle {
        id: box
        anchors.fill: parent
        radius: 8
        color: tf.enabled ? tf.c.surfaceContainerHighest : tf.c.surfaceContainer
    }
    
    Rectangle {
        anchors.left: box.left
        anchors.right: box.right
        anchors.bottom: box.bottom
        height: input.activeFocus ? 2 : 1
        radius: 1
        color: tf.error ? tf.c.error
             : input.activeFocus ? tf.c.primary
             : tf.c.outline
        Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 150 } }
    }
    Text {
        id: labelText
        x: 16
        readonly property bool floating: input.activeFocus || input.text.length > 0
        y: floating ? 9 : (tf.height - implicitHeight) / 2
        text: tf.label
        font.family: tf.fontFamily
        font.pixelSize: floating ? 12 : 16
        color: tf.error ? tf.c.error
             : floating ? (input.activeFocus ? tf.c.primary : tf.c.on_surface_variant)
             : tf.c.on_surface_variant
        Behavior on font.pixelSize { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 150 } }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: input.forceActiveFocus()
    }
    TextInput {
        id: input
        anchors.left: parent.left
        anchors.right: revealButton.visible ? revealButton.left : parent.right
        anchors.leftMargin: 16
        anchors.rightMargin: revealButton.visible ? 4 : 16
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        height: 24
        enabled: tf.enabled
        font.family: tf.fontFamily
        font.pixelSize: 16
        color: tf.c.on_surface
        selectionColor: tf.c.primary
        selectedTextColor: tf.c.on_primary
        passwordCharacter: "\u2022"
        echoMode: (tf.password && !tf.reveal) ? TextInput.Password : TextInput.Normal
        clip: true
        onAccepted: tf.accepted()
    }
    Item {
        id: revealButton
        visible: tf.showReveal && tf.password
        width: 44
        height: 44
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        Text {
            anchors.centerIn: parent
            text: tf.reveal ? "visibility_off" : "visibility"
            font.family: tf.iconFamily
            font.pixelSize: 20
            color: tf.c.on_surface_variant
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                tf.reveal = !tf.reveal
                input.forceActiveFocus()
            }
        }
    }
}
