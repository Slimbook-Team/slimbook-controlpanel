// This file is part of Slimbook ControlPanel - <https://github.com/Slimbook-Team/slimbook-controlpanel>
// SPDX-FileCopyrightText: 2025 Slimbook development team <dev@slimbook.com>
// SPDX-License-Identifier: GPL-3.0-or-later

pragma Singleton
import QtQuick

QtObject {

    readonly property var themes :({
        "default": {
            "background":"#babfd1",
            "base":"#0074a7",
            "warning":"#ffa500",
            "critical":"#d32f2f",
            "maximum":"#8e44ad",
            "saturation":"#b07fcf"
        },
        "e01": {
            "background":"#5549b7",
            "base":"#8edf5f",
            "warning":"#ec7744",
            "critical":"#ec4444",
            "maximum":"#995cd0",
            "saturation":"#b07fcf"
        },
        "nord": {
            "background":"#434c5e",
            "base":"#5e81ac",
            "warning":"#ebcb8b",
            "critical":"#bf616a",
            "maximum":"#b48ead",
            "saturation":"#b07fcf"
        }

    })

    property string theme : "nord"

    readonly property string background: themes[theme].background
    readonly property string base: themes[theme].base
    readonly property string warning: themes[theme].warning
    readonly property string critical: themes[theme].critical
    readonly property string maximum: themes[theme].maximum
    readonly property string saturation: themes[theme].saturation

}
