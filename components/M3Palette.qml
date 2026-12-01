import QtQuick
QtObject {
    id: pal
    property bool dark: true
    property color primary: "#d0bcff"
    property color on_primary: "#381e72"
    property color primaryContainer: "#4f378b"
    property color on_primary_container: "#eaddff"
    property color secondary: "#ccc2dc"
    property color on_secondary: "#332d41"
    property color secondaryContainer: "#4a4458"
    property color on_secondary_container: "#e8def8"
    property color tertiary: "#efb8c8"
    property color on_tertiary: "#492532"
    property color tertiaryContainer: "#633b48"
    property color on_tertiary_container: "#ffd8e4"
    property color error: "#f2b8b5"
    property color on_error: "#601410"
    property color errorContainer: "#8c1d18"
    property color on_error_container: "#f9dedc"
    property color surface: "#141218"
    property color surfaceDim: "#141218"
    property color surfaceBright: "#3b383e"
    property color surfaceContainerLowest: "#0f0d13"
    property color surfaceContainerLow: "#1d1b20"
    property color surfaceContainer: "#211f26"
    property color surfaceContainerHigh: "#2b2930"
    property color surfaceContainerHighest: "#36343b"
    property color on_surface: "#e6e0e9"
    property color on_surface_variant: "#cac4d0"
    property color surfaceVariant: "#49454f"
    property color outline: "#938f99"
    property color outlineVariant: "#49454f"
    property color inverseSurface: "#e6e0e9"
    property color inverseOnSurface: "#313033"
    property color inversePrimary: "#6750a4"
    property color shadow: "#000000"
    property color scrim: "#000000"
    property color surfaceTint: "#d0bcff"
    readonly property color on_background: on_surface
    
    function _srgbToLinear(v) {
        v = v / 255.0
        return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
    }
    function _linearToSrgb(v) {
        if (v <= 0) return 0
        if (v >= 1) return 1
        return v <= 0.0031308 ? v * 12.92 : 1.055 * Math.pow(v, 1 / 2.4) - 0.055
    }
    function hexToRgb(hex) {
        var s = String(hex).trim().replace("#", "")
        if (s.length === 3)
            s = s.charAt(0) + s.charAt(0) + s.charAt(1) + s.charAt(1) + s.charAt(2) + s.charAt(2)
        var n = parseInt(s, 16)
        if (isNaN(n)) return [128, 128, 128]
        return [(n >> 16) & 255, (n >> 8) & 255, n & 255]
    }
    
    function rgbToOklch(r, g, b) {
        var lr = _srgbToLinear(r)
        var lg = _srgbToLinear(g)
        var lb = _srgbToLinear(b)
        var l = 0.4122214708 * lr + 0.5363325363 * lg + 0.0514459929 * lb
        var m = 0.2119034982 * lr + 0.6806995451 * lg + 0.1073969566 * lb
        var s = 0.0883024619 * lr + 0.2817188376 * lg + 0.6299787005 * lb
        var l_ = Math.cbrt(l)
        var m_ = Math.cbrt(m)
        var s_ = Math.cbrt(s)
        var L = 0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_
        var a = 1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_
        var bb = 0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_
        var h = Math.atan2(bb, a) * 180 / Math.PI
        if (h < 0) h += 360
        return { L: L, C: Math.sqrt(a * a + bb * bb), h: h }
    }
    function _oklabToLinear(L, a, b) {
        var l_ = L + 0.3963377774 * a + 0.2158037573 * b
        var m_ = L - 0.1055613458 * a - 0.0638541728 * b
        var s_ = L - 0.0894841775 * a - 1.2914855480 * b
        var l3 = l_ * l_ * l_
        var m3 = m_ * m_ * m_
        var s3 = s_ * s_ * s_
        return [
            +4.0767416621 * l3 - 3.3077115913 * m3 + 0.2309699292 * s3,
            -1.2684380046 * l3 + 2.6097574011 * m3 - 0.3413193965 * s3,
            -0.0041960863 * l3 - 0.7034186147 * m3 + 1.7076147010 * s3
        ]
    }
    function _inGamut(rgb) {
        return rgb[0] >= -0.002 && rgb[0] <= 1.002
            && rgb[1] >= -0.002 && rgb[1] <= 1.002
            && rgb[2] >= -0.002 && rgb[2] <= 1.002
    }
    function _oklch(L, C, hue) {
        var ca = Math.cos(hue * Math.PI / 180)
        var sa = Math.sin(hue * Math.PI / 180)
        var scale = 1.0
        var rgb = _oklabToLinear(L, C * ca, C * sa)
        for (var i = 0; i < 18 && !_inGamut(rgb); i++) {
            scale *= 0.9
            rgb = _oklabToLinear(L, C * scale * ca, C * scale * sa)
        }
        return Qt.rgba(_linearToSrgb(rgb[0]), _linearToSrgb(rgb[1]), _linearToSrgb(rgb[2]), 1.0)
    }
    
    function _toneLightness(t) {
        var y = t > 8 ? Math.pow((t + 16) / 116, 3) : t / 903.2962962
        return Math.cbrt(y)
    }
    function _tone(t, c, hue) {
        return _oklch(_toneLightness(t), Math.max(0, c), hue)
    }
    
    function _build(hue, seedChroma, isDark) {
        dark = isDark === true
        var Cp = Math.max(0.048, Math.min(0.135, seedChroma * 1.05 + 0.022))
        var Cs = Math.max(0.030, Cp * 0.45)
        var Ct = Math.max(0.034, Cp * 0.55)
        var Cn = Math.min(0.012, Cp * 0.10)
        var Cnv = Math.min(0.030, Cp * 0.26)
        var Ce = 0.145
        var hp = hue
        var hs = hue
        var ht = hue + 60
        var he = 25
        if (dark) {
            primary = _tone(80, Cp, hp)
            on_primary = _tone(20, Cp * 0.15, hp)
            primaryContainer = _tone(30, Cp, hp)
            on_primary_container = _tone(90, Cp * 0.28, hp)
            secondary = _tone(80, Cs, hs)
            on_secondary = _tone(20, Cs * 0.2, hs)
            secondaryContainer = _tone(30, Cs, hs)
            on_secondary_container = _tone(90, Cs * 0.45, hs)
            tertiary = _tone(80, Ct, ht)
            on_tertiary = _tone(20, Ct * 0.2, ht)
            tertiaryContainer = _tone(30, Ct, ht)
            on_tertiary_container = _tone(90, Ct * 0.45, ht)
            surface = _tone(6, Cn, hp)
            surfaceDim = _tone(6, Cn, hp)
            surfaceBright = _tone(24, Cn, hp)
            surfaceContainerLowest = _tone(4, Cn, hp)
            surfaceContainerLow = _tone(10, Cn, hp)
            surfaceContainer = _tone(12, Cn, hp)
            surfaceContainerHigh = _tone(17, Cn, hp)
            surfaceContainerHighest = _tone(22, Cn, hp)
            on_surface = _tone(90, Cn * 1.4, hp)
            on_surface_variant = _tone(80, Cnv, hp)
            surfaceVariant = _tone(30, Cnv, hp)
            outline = _tone(60, Cnv, hp)
            outlineVariant = _tone(30, Cnv, hp)
            inverseSurface = _tone(90, Cn * 1.4, hp)
            inverseOnSurface = _tone(20, Cn, hp)
            inversePrimary = _tone(40, Cp, hp)
        } else {
            primary = _tone(40, Cp, hp)
            on_primary = _tone(100, 0, hp)
            primaryContainer = _tone(90, Cp * 0.55, hp)
            on_primary_container = _tone(10, Cp * 0.32, hp)
            secondary = _tone(40, Cs, hs)
            on_secondary = _tone(100, 0, hs)
            secondaryContainer = _tone(90, Cs * 0.5, hs)
            on_secondary_container = _tone(10, Cs * 0.3, hs)
            tertiary = _tone(40, Ct, ht)
            on_tertiary = _tone(100, 0, ht)
            tertiaryContainer = _tone(90, Ct * 0.5, ht)
            on_tertiary_container = _tone(10, Ct * 0.3, ht)
            surface = _tone(98, Cn, hp)
            surfaceDim = _tone(87, Cn, hp)
            surfaceBright = _tone(98, Cn, hp)
            surfaceContainerLowest = _tone(100, 0, hp)
            surfaceContainerLow = _tone(96, Cn, hp)
            surfaceContainer = _tone(94, Cn, hp)
            surfaceContainerHigh = _tone(92, Cn, hp)
            surfaceContainerHighest = _tone(90, Cn, hp)
            on_surface = _tone(10, Cn * 1.4, hp)
            on_surface_variant = _tone(30, Cnv, hp)
            surfaceVariant = _tone(90, Cnv, hp)
            outline = _tone(50, Cnv, hp)
            outlineVariant = _tone(80, Cnv, hp)
            inverseSurface = _tone(20, Cn, hp)
            inverseOnSurface = _tone(95, Cn, hp)
            inversePrimary = _tone(80, Cp, hp)
        }
        error = _tone(dark ? 80 : 40, Ce, he)
        on_error = _tone(dark ? 20 : 100, dark ? Ce * 0.2 : 0, he)
        errorContainer = _tone(dark ? 30 : 90, dark ? Ce : Ce * 0.45, he)
        on_error_container = _tone(dark ? 90 : 10, Ce * 0.32, he)
        surfaceTint = primary
        shadow = "#000000"
        scrim = "#000000"
    }
    function applySeed(hex, isDark) {
        var rgb = hexToRgb(hex)
        var o = rgbToOklch(rgb[0], rgb[1], rgb[2])
        _build(o.h, o.C, isDark)
    }
    function applyHue(hue, chroma) {
        _build(hue, chroma, dark)
    }
    
    function applyJson(text, forceDark) {
        var parsed
        try { parsed = JSON.parse(text) } catch (e) { return false }
        if (!parsed || !parsed.colors) return false
        var mode = forceDark === true ? "dark"
                 : forceDark === false ? "light"
                 : (parsed.mode === "light" ? "light" : "dark")
        var src = parsed.colors[mode]
        if (!src) src = parsed.colors.dark
        if (!src) return false
        dark = (mode === "dark")
        _applyRoles(src)
        return true
    }
    function _applyRoles(s) {
        if (s.primary) primary = s.primary
        if (s.on_primary) on_primary = s.on_primary
        if (s.primary_container) primaryContainer = s.primary_container
        if (s.on_primary_container) on_primary_container = s.on_primary_container
        if (s.secondary) secondary = s.secondary
        if (s.on_secondary) on_secondary = s.on_secondary
        if (s.secondary_container) secondaryContainer = s.secondary_container
        if (s.on_secondary_container) on_secondary_container = s.on_secondary_container
        if (s.tertiary) tertiary = s.tertiary
        if (s.on_tertiary) on_tertiary = s.on_tertiary
        if (s.tertiary_container) tertiaryContainer = s.tertiary_container
        if (s.on_tertiary_container) on_tertiary_container = s.on_tertiary_container
        if (s.surface) surface = s.surface
        else if (s.background) surface = s.background
        if (s.on_surface) on_surface = s.on_surface
        else if (s.on_background) on_surface = s.on_background
        if (s.surface_dim) surfaceDim = s.surface_dim
        if (s.surface_bright) surfaceBright = s.surface_bright
        if (s.surface_container_lowest) surfaceContainerLowest = s.surface_container_lowest
        if (s.surface_container_low) surfaceContainerLow = s.surface_container_low
        if (s.surface_container) surfaceContainer = s.surface_container
        if (s.surface_container_high) surfaceContainerHigh = s.surface_container_high
        if (s.surface_container_highest) surfaceContainerHighest = s.surface_container_highest
        if (s.surface_variant) surfaceVariant = s.surface_variant
        if (s.on_surface_variant) on_surface_variant = s.on_surface_variant
        if (s.outline) outline = s.outline
        if (s.outline_variant) outlineVariant = s.outline_variant
        if (s.error) error = s.error
        if (s.on_error) on_error = s.on_error
        if (s.error_container) errorContainer = s.error_container
        if (s.on_error_container) on_error_container = s.on_error_container
        if (s.inverse_surface) inverseSurface = s.inverse_surface
        if (s.inverse_on_surface) inverseOnSurface = s.inverse_on_surface
        if (s.inverse_primary) inversePrimary = s.inverse_primary
        if (s.surface_tint) surfaceTint = s.surface_tint
        if (s.shadow) shadow = s.shadow
        if (s.scrim) scrim = s.scrim
    }
}
