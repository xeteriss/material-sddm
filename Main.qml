import QtQuick
import QtQuick.Window
import QtQuick.Effects
import "components"
Item {
    id: root
    width: Screen.width > 0 ? Screen.width : 1280
    height: Screen.height > 0 ? Screen.height : 800
    focus: true
    FontLoader { id: bodyFont; source: Qt.resolvedUrl("assets/fonts/Rubik.ttf") }
    FontLoader { id: iconFont; source: Qt.resolvedUrl("assets/fonts/MaterialSymbolsRounded.ttf") }
    M3Palette { id: pal }
    
    property string cfgBackground: "/var/cache/material-sddm/wallpaper"
    property string cfgAvatar: ""
    property bool cfgUseDms: true
    property string cfgColorsFile: "/var/cache/material-sddm/colors.json"
    property string cfgSeed: "#6750A4"
    property string cfgMode: "auto"
    property string cfgHour24: "auto"
    property bool cfgShowClock: true
    property bool cfgWallpaperColors: true
    function applyConfig() {
        if (!config) return
        if (config.background !== undefined && String(config.background) !== "")
            cfgBackground = String(config.background)
        if (config.avatar !== undefined && String(config.avatar) !== "")
            cfgAvatar = String(config.avatar)
        if (config.useDmsColors !== undefined)
            cfgUseDms = String(config.useDmsColors) !== "false"
        if (config.colorsFile !== undefined && String(config.colorsFile) !== "")
            cfgColorsFile = String(config.colorsFile)
        if (config.seedColor !== undefined && String(config.seedColor) !== "")
            cfgSeed = String(config.seedColor)
        if (config.darkMode !== undefined && String(config.darkMode) !== "")
            cfgMode = String(config.darkMode)
        if (config.hour24 !== undefined && String(config.hour24) !== "")
            cfgHour24 = String(config.hour24)
        if (config.showClock !== undefined)
            cfgShowClock = String(config.showClock) !== "false"
        if (config.wallpaperColors !== undefined)
            cfgWallpaperColors = String(config.wallpaperColors) !== "false"
    }
    
    property int authState: 0        
    property string errorText: ""
    property int userIndex: -1
    property string userName: ""
    property int sessionIndex: 0
    property string sessionName: ""
    property int confirmKind: -1     
    property date now: new Date()
    property bool wallReady: false
    property bool palFromWallpaper: true
    property bool menuOpen: sessionMenu.open || powerMenu.open || userMenu.open
    readonly property bool capsOn: typeof keyboard !== "undefined" ? keyboard.capsLock : false
    
    
    
    readonly property int userNameRole: Qt.UserRole + 1
    readonly property int userIconRole: Qt.UserRole + 4
    readonly property int sessionNameRole: Qt.UserRole + 4
    readonly property string wallpaperUrl: {
        var p = cfgBackground
        if (p === "") return ""
        if (/^(https?|file):/i.test(p)) return p
        if (p.charAt(0) === "/") return "file://" + p
        return Qt.resolvedUrl(p)
    }
    
    function readText(path) {
        var xhr = new XMLHttpRequest()
        try {
            xhr.open("GET", path, false)
            xhr.send()
            return (xhr.status === 200 || xhr.status === 0) ? String(xhr.responseText || "") : ""
        } catch (e) {
            return ""
        }
    }
    function isDarkNow() {
        var h = new Date().getHours()
        return h < 7 || h >= 19
    }
    function refreshPalette() {
        var force = cfgMode === "dark" ? true : cfgMode === "light" ? false : undefined
        var baseDark = force === undefined ? isDarkNow() : force
        pal.applySeed(cfgSeed, baseDark)
        var applied = false
        if (cfgUseDms) {
            var txt = readText(cfgColorsFile)
            if (txt.length > 0)
                applied = pal.applyJson(txt, force)
        }
        palFromWallpaper = !applied
        if (wallReady && palFromWallpaper && cfgWallpaperColors)
            extractPalette()
    }
    function extractPalette() {
        if (!palFromWallpaper || !wallReady || wallpaperUrl === "")
            return
        extractor.loadImage(wallpaperUrl)
    }
    function timeString() {
        var d = root.now
        var h = d.getHours()
        var m = d.getMinutes()
        var use24 = cfgHour24 === "true" ? true
                  : cfgHour24 === "false" ? false
                  : Qt.locale().timeFormat(Locale.ShortFormat).indexOf("HH") >= 0
        var mm = m < 10 ? "0" + m : String(m)
        if (use24) {
            var hh = h < 10 ? "0" + h : String(h)
            return hh + ":" + mm
        }
        var h12 = h % 12 === 0 ? 12 : h % 12
        return h12 + ":" + mm + (h < 12 ? " AM" : " PM")
    }
    function dateString() {
        return root.now.toLocaleDateString(Qt.locale(), "dddd, d MMMM")
    }
    function userInitial() {
        return userName !== "" ? userName.charAt(0).toUpperCase() : "?"
    }
    function imageUrl(p) {
        if (p === "") return ""
        if (/^(https?|file):/i.test(p)) return p
        if (p.charAt(0) === "/") return "file://" + p
        return Qt.resolvedUrl(p)
    }
    readonly property string avatarSource: {
        if (cfgAvatar !== "")
            return imageUrl(cfgAvatar)
        if (!userModel || userIndex < 0 || userIndex >= userModel.count)
            return ""
        var p = String(userModel.data(userModel.index(userIndex, 0), userIconRole) || "")
        if (/(^|\/)faces\/\.face\.icon$/.test(p))
            return ""
        return imageUrl(p)
    }
    function subtitleText() {
        if (userModel && userModel.count > 1)
            return "Switch account"
        return (sddm && sddm.hostName !== undefined && sddm.hostName !== "") ? sddm.hostName : ""
    }
    function setUser(i) {
        if (!userModel || i < 0 || i >= userModel.count)
            return
        userIndex = i
        var name = String(userModel.data(userModel.index(i, 0), userNameRole) || "")
        if (name === "" && userModel.lastUser)
            name = String(userModel.lastUser)
        if (name === "" && config && config.user !== undefined)
            name = String(config.user)
        userName = name
        resetAuthState()
        passwordField.clear()
        passwordField.forceFocus()
    }
    function setSession(i) {
        if (!sessionModel || sessionModel.count <= 0) {
            sessionIndex = 0
            sessionName = "Session"
            return
        }
        if (i < 0 || i >= sessionModel.count)
            i = 0
        sessionIndex = i
        sessionName = String(sessionModel.data(sessionModel.index(i, 0), sessionNameRole) || "Session")
    }
    function resetAuthState() {
        if (authState === 2) {
            authState = 0
            errorText = ""
        }
    }
    function doLogin() {
        if (authState === 1 || authState === 3)
            return
        if (userName === "")
            return
        if (passwordField.text.length === 0) {
            errorText = "Enter your password"
            authState = 2
            shakeAnim.restart()
            passwordField.forceFocus()
            return
        }
        errorText = ""
        authState = 1
        sddm.login(userName, passwordField.text, sessionIndex)
    }
    function loginFailed(message) {
        authState = 2
        errorText = (message !== undefined && message !== "") ? message : "Incorrect password"
        passwordField.clear()
        shakeAnim.restart()
        passwordField.forceFocus()
    }
    function closeMenus() {
        sessionMenu.open = false
        powerMenu.open = false
        userMenu.open = false
    }
    function toggleMenu(menu) {
        var wasOpen = menu.open
        closeMenus()
        if (!wasOpen) {
            positionMenus()
            menu.open = true
        }
    }
    function positionMenus() {
        if (!sessionButton || !powerButton || !header)
            return
        var sp = sessionButton.mapToItem(root, 0, 0)
        sessionMenu.x = sp.x
        sessionMenu.y = sp.y + sessionButton.height + 8
        var pp = powerButton.mapToItem(root, 0, 0)
        powerMenu.x = pp.x + powerButton.width - powerMenu.width
        powerMenu.y = pp.y + powerButton.height + 8
        var hp = header.mapToItem(root, 0, 0)
        userMenu.x = hp.x
        userMenu.y = hp.y + header.height + 8
    }
    onWidthChanged: if (menuOpen) positionMenus()
    onHeightChanged: if (menuOpen) positionMenus()
    function powerTitle() {
        return confirmKind === 0 ? "Suspend" : confirmKind === 1 ? "Restart" : "Shut down"
    }
    function powerBody() {
        return confirmKind === 0 ? "Suspend this computer?"
             : confirmKind === 1 ? "Restart this computer?"
             : "Shut down this computer?"
    }
    function powerIcon() {
        return confirmKind === 0 ? "bedtime"
             : confirmKind === 1 ? "restart_alt"
             : "power_settings_new"
    }
    function askPower(kind) {
        closeMenus()
        confirmKind = kind
        confirmDialog.open = true
    }
    function runPower() {
        var kind = confirmKind
        confirmDialog.open = false
        confirmKind = -1
        if (kind === 0) {
            if (typeof sddm.suspend === "function") sddm.suspend()
        } else if (kind === 1) {
            sddm.reboot()
        } else if (kind === 2) {
            sddm.powerOff()
        }
    }
    
    property var sessionItems: {
        var arr = []
        if (sessionModel) {
            for (var i = 0; i < sessionModel.count; i++)
                arr.push({
                    icon: "",
                    label: String(sessionModel.data(sessionModel.index(i, 0), sessionNameRole) || ""),
                    checked: i === sessionIndex
                })
        }
        return arr
    }
    property var userItems: {
        var arr = []
        if (userModel) {
            for (var i = 0; i < userModel.count; i++)
                arr.push({
                    icon: "",
                    label: String(userModel.data(userModel.index(i, 0), userNameRole) || ""),
                    checked: i === userIndex
                })
        }
        return arr
    }
    readonly property var powerItems: [
        { icon: "bedtime", label: "Suspend", checked: false },
        { icon: "restart_alt", label: "Restart", checked: false },
        { icon: "power_settings_new", label: "Shut down", checked: false }
    ]
    
    Item {
        id: bgLayer
        anchors.fill: parent
        Rectangle {
            anchors.fill: parent
            color: pal.surface
        }
        Image {
            id: wallpaper
            anchors.fill: parent
            source: root.wallpaperUrl
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            smooth: true
            visible: status === Image.Ready
            onStatusChanged: {
                if (status !== Image.Ready) return
                root.wallReady = true
                root.extractPalette()
            }
        }
        Rectangle {
            anchors.fill: parent
            visible: wallpaper.visible
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.42) }
                GradientStop { position: 0.35; color: Qt.rgba(0, 0, 0, 0.16) }
                GradientStop { position: 0.70; color: Qt.rgba(0, 0, 0, 0.28) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.55) }
            }
        }
        Rectangle {
            anchors.fill: parent
            visible: !wallpaper.visible
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(pal.primary.r, pal.primary.g, pal.primary.b, 0.20) }
                GradientStop { position: 0.55; color: pal.surface }
                GradientStop { position: 1.0; color: pal.surface }
            }
        }
    }
    
    Canvas {
        id: extractor
        width: 64
        height: 64
        visible: false
        onImageLoaded: requestPaint()
        onPaint: {
            if (!root.palFromWallpaper || !root.wallReady) return
            var ctx = getContext("2d")
            try {
                ctx.clearRect(0, 0, width, height)
                ctx.drawImage(root.wallpaperUrl, 0, 0, width, height)
            } catch (e) {
                return
            }
            var data
            try { data = ctx.getImageData(0, 0, width, height).data } catch (e) { return }
            if (!data || data.length === 0) return
            var sx = 0, sy = 0, wsum = 0, csum = 0
            for (var i = 0; i < data.length; i += 4) {
                if (data[i + 3] < 128) continue
                var o = pal.rgbToOklch(data[i], data[i + 1], data[i + 2])
                var lightnessWeight = Math.max(0, 1 - Math.abs(o.L - 0.62) * 1.6)
                var w = o.C * o.C * lightnessWeight
                if (w <= 0.00001) continue
                var rad = o.h * Math.PI / 180
                sx += Math.cos(rad) * w
                sy += Math.sin(rad) * w
                wsum += w
                csum += o.C * w
            }
            if (wsum < 0.000001) return
            var hue = Math.atan2(sy, sx) * 180 / Math.PI
            if (hue < 0) hue += 360
            pal.applyHue(hue, (csum / wsum) * 1.35)
        }
    }
    
    Column {
        id: mainColumn
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -18
        width: Math.min(420, root.width - 48)
        spacing: 28
        Column {
            id: clockBlock
            width: parent.width
            spacing: 4
            visible: root.cfgShowClock
            height: visible ? implicitHeight : 0
            opacity: 0
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.timeString()
                color: "#ffffff"
                font.family: bodyFont.name
                font.pixelSize: 56
                font.weight: Font.Light
                style: Text.Raised
                styleColor: Qt.rgba(0, 0, 0, 0.35)
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.dateString()
                color: Qt.rgba(1, 1, 1, 0.85)
                font.family: bodyFont.name
                font.pixelSize: 14
                style: Text.Raised
                styleColor: Qt.rgba(0, 0, 0, 0.35)
            }
        }
        Item {
            id: cardWrap
            width: parent.width
            height: loginCard.height
            Rectangle {
                id: loginCard
                width: Math.min(400, root.width - 48)
                height: contentColumn.implicitHeight + 48
                anchors.horizontalCenter: parent.horizontalCenter
                radius: 28
                color: pal.surfaceContainerHigh
                border.width: 1
                border.color: Qt.rgba(pal.outlineVariant.r, pal.outlineVariant.g, pal.outlineVariant.b, 0.35)
                opacity: 0
                scale: 0.96
                property real shakeX: 0
                transform: Translate { x: loginCard.shakeX }
                Column {
                    id: contentColumn
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 24
                    spacing: 0
                    
                    Item {
                        id: header
                        width: contentColumn.width
                        height: 56
                        Rectangle {
                            id: avatar
                            width: 56
                            height: 56
                            radius: 28
                            color: pal.primaryContainer
                            Image {
                                id: avatarImage
                                anchors.fill: parent
                                source: root.avatarSource
                                sourceSize.width: 112
                                sourceSize.height: 112
                                fillMode: Image.PreserveAspectCrop
                                visible: false
                            }
                            MultiEffect {
                                anchors.fill: avatar
                                source: avatarImage
                                maskEnabled: true
                                maskSource: avatarMask
                                visible: avatarImage.status === Image.Ready
                            }
                            Image {
                                id: avatarMask
                                source: Qt.resolvedUrl("assets/avatar-mask.png")
                                visible: false
                                layer.enabled: true
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: avatarImage.status !== Image.Ready
                                text: root.userInitial()
                                color: pal.on_primary_container
                                font.family: bodyFont.name
                                font.pixelSize: 23
                                font.weight: Font.Medium
                            }
                        }
                        Column {
                            anchors.left: avatar.right
                            anchors.leftMargin: 16
                            anchors.right: switchIcon.left
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Text {
                                width: parent.width
                                text: root.userName
                                color: pal.on_surface
                                font.family: bodyFont.name
                                font.pixelSize: 20
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }
                            Text {
                                width: parent.width
                                text: root.subtitleText()
                                color: pal.on_surface_variant
                                font.family: bodyFont.name
                                font.pixelSize: 13
                                elide: Text.ElideRight
                            }
                        }
                        Text {
                            id: switchIcon
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            visible: userModel && userModel.count > 1
                            text: "unfold_more"
                            font.family: iconFont.name
                            font.pixelSize: 20
                            color: pal.on_surface_variant
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: userModel && userModel.count > 1
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.toggleMenu(userMenu)
                        }
                    }
                    Item { width: 1; height: 24 }
                    
                    MdTextField {
                        id: passwordField
                        c: pal
                        label: "Password"
                        password: true
                        showReveal: true
                        error: root.authState === 2
                        fontFamily: bodyFont.name
                        iconFamily: iconFont.name
                        onAccepted: root.doLogin()
                        onTextChanged: root.resetAuthState()
                    }
                    
                    Item {
                        width: parent.width
                        height: 24
                        Text {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 2
                            text: root.errorText !== "" ? root.errorText
                                : (root.capsOn && passwordField.focused ? "Caps Lock is on" : "")
                            color: root.errorText !== "" ? pal.error : pal.on_surface_variant
                            font.family: bodyFont.name
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                    Item { width: 1; height: 8 }
                    
                    MdButton {
                        c: pal
                        variant: 0
                        fullWidth: true
                        text: root.authState === 3 ? "Signed in" : "Sign in"
                        icon: root.authState === 3 ? "check" : "arrow_forward"
                        iconTrailing: true
                        loading: root.authState === 1
                        fontFamily: bodyFont.name
                        iconFamily: iconFont.name
                        onClicked: root.doLogin()
                    }
                    Item { width: 1; height: 12 }
                    
                    Item {
                        width: contentColumn.width
                        height: 40
                        MdButton {
                            id: sessionButton
                            c: pal
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            variant: 2
                            text: root.sessionName
                            icon: sessionMenu.open ? "keyboard_arrow_up" : "keyboard_arrow_down"
                            iconTrailing: true
                            textSize: 13
                            iconSize: 18
                            fontFamily: bodyFont.name
                            iconFamily: iconFont.name
                            onClicked: root.toggleMenu(sessionMenu)
                        }
                        MdButton {
                            id: powerButton
                            c: pal
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            variant: 4
                            icon: "power_settings_new"
                            fontFamily: bodyFont.name
                            iconFamily: iconFont.name
                            onClicked: root.toggleMenu(powerMenu)
                        }
                    }
                }
            }
        }
    }
    
    MdMenu {
        id: userMenu
        c: pal
        fontFamily: bodyFont.name
        iconFamily: iconFont.name
        menuWidth: 240
        origin: Item.TopLeft
        items: root.userItems
        onActivated: function(index) {
            root.setUser(index)
        }
    }
    MdMenu {
        id: sessionMenu
        c: pal
        fontFamily: bodyFont.name
        iconFamily: iconFont.name
        menuWidth: 236
        origin: Item.BottomLeft
        items: root.sessionItems
        onActivated: function(index) {
            root.setSession(index)
        }
    }
    MdMenu {
        id: powerMenu
        c: pal
        fontFamily: bodyFont.name
        iconFamily: iconFont.name
        menuWidth: 224
        origin: Item.BottomRight
        items: root.powerItems
        onActivated: function(index) {
            root.askPower(index)
        }
    }
    MouseArea {
        id: dismissLayer
        anchors.fill: parent
        z: 40
        enabled: root.menuOpen
        onClicked: root.closeMenus()
    }
    
    MdDialog {
        id: confirmDialog
        anchors.fill: parent
        c: pal
        fontFamily: bodyFont.name
        iconFamily: iconFont.name
        open: false
        title: root.powerTitle()
        body: root.powerBody()
        icon: root.powerIcon()
        confirmText: root.powerTitle()
        cancelText: "Cancel"
        destructive: true
        onConfirmed: root.runPower()
        onCancelled: {
            confirmDialog.open = false
            root.confirmKind = -1
        }
    }
    
    ParallelAnimation {
        id: introAnim
        NumberAnimation {
            target: loginCard; property: "opacity"
            from: 0; to: 1; duration: 320; easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: loginCard; property: "scale"
            from: 0.96; to: 1; duration: 380; easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: clockBlock; property: "opacity"
            from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic
        }
    }
    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: loginCard; property: "shakeX"; to: -10; duration: 55 }
        NumberAnimation { target: loginCard; property: "shakeX"; to: 10; duration: 55 }
        NumberAnimation { target: loginCard; property: "shakeX"; to: -7; duration: 55 }
        NumberAnimation { target: loginCard; property: "shakeX"; to: 7; duration: 55 }
        NumberAnimation { target: loginCard; property: "shakeX"; to: 0; duration: 55 }
    }
    
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }
    Connections {
        target: sddm
        function onLoginFailed(message) { root.loginFailed(message) }
        function onLoginSucceeded() { root.authState = 3 }
    }
    Keys.onEscapePressed: function(event) {
        if (confirmDialog.open) {
            confirmDialog.open = false
            root.confirmKind = -1
        } else if (root.menuOpen) {
            root.closeMenus()
        } else {
            passwordField.clear()
        }
        event.accepted = true
    }
    Component.onCompleted: {
        applyConfig()
        if (userModel && userModel.count > 0) {
            var idx = userModel.lastIndex
            if (idx < 0 || idx >= userModel.count) idx = 0
            setUser(idx)
        } else if (config && config.user !== undefined && String(config.user) !== "") {
            userName = String(config.user)
        }
        setSession(sessionModel ? sessionModel.lastIndex : -1)
        refreshPalette()
        introAnim.start()
        root.forceActiveFocus()
        passwordField.forceFocus()
    }
}
