// This file is part of Slimbook ControlPanel - <https://github.com/Slimbook-Team/slimbook-controlpanel>
// SPDX-FileCopyrightText: 2025 Slimbook development team <dev@slimbook.com>
// SPDX-License-Identifier: GPL-3.0-or-later

pragma Singleton
import QtQuick

QtObject {

    readonly property var themes :({
        "default": {
            "opacity" : false,
            "background":"#babfd1",
            "base":"#0074a7",
            "warning":"#ffa500",
            "critical":"#d32f2f",
            "maximum":"#8e44ad"
        },
        "nord": {
            "opacity" : true,
            "background":"#434c5e",
            "base":"#5e81ac",
            "warning":"#ebcb8b",
            "critical":"#bf616a",
            "maximum":"#b48ead"
        },
        "e01": {
            "opacity" : true,
            "background":"#5549b7",
            "base":"#8edf5f",
            "warning":"#ec7744",
            "critical":"#ec4444",
            "maximum":"#995cd0"
        },
        "cozy": {
            "opacity" : true,
            "background": "#f5efe6",
            "base": "#8ab6c1",
            "warning": "#f4c28c",
            "critical": "#e5989b",
            "maximum": "#b8a1c9"
        },
        "neo": {
            "opacity" : true,
            "background": "#262d1e",
            "base": "#607e37",
            "warning": "#9ca144",
            "critical": "#b56656",
            "maximum": "#564372"
        },
        "86": {
            "opacity" : true,
            "background": "#281b4b",
            "base": "#e056fd",
            "warning": "#ffbe76",
            "critical": "#ff4757",
            "maximum": "#00d2d3"
        }

    })

    property string theme : "default"

    readonly property bool opacity: themes[theme].opacity
    readonly property string background: themes[theme].background
    readonly property string base: themes[theme].base
    readonly property string warning: themes[theme].warning
    readonly property string critical: themes[theme].critical
    readonly property string maximum: themes[theme].maximum

}
