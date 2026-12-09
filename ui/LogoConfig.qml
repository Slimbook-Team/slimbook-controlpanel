// This file is part of Slimbook ControlPanel - <https://github.com/Slimbook-Team/slimbook-controlpanel>
// SPDX-FileCopyrightText: 2026 Slimbook development team <dev@slimbook.com>
// SPDX-License-Identifier: GPL-3.0-or-later

import "." as UI

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

UI.SlotConfig {
    id: config
    anchors.fill: parent

    onSave: {
        config.target.source = image.source;
    }

    ColumnLayout {
        anchors.centerIn: config

        Image {
            id: image
            Layout.fillWidth: true
            fillMode: Image.PreserveAspectFit
            source: config.target.source

            DropArea {
                anchors.fill: parent

                onEntered: function(drag) {
                    drag.accept(Qt.LinkAction)
                }

                onDropped: function(drop) {
                    if (drop.urls.length > 0) {
                        var filename = drop.urls[0].toString();
                        if (filename.endsWith(".png")) {
                            image.source = drop.urls[0];
                            cmbLogo.currentIndex = cmbLogo.find("custom");
                            config.changes();
                        }
                    }

                }
            }
        }

        QQC2.ComboBox {
            id: cmbLogo
            Layout.alignment: Qt.AlignHCenter
            model: ["custom","default","creative","elemental","evo","excalibur","executive","kymera","nas","one","zero"]

            Component.onCompleted: {
                console.log("current source " + config.target.source);
                var regex = "qrc:/images/models/(.+)\.svg";
                var value = config.target.source.toString();
                var match = value.match(regex);

                if (match) {
                    currentIndex = find(match[1]);
                }
                else {
                    currentIndex = find("custom");
                }
            }

            onActivated: {
                image.source = "image://themed/images/models/" + currentValue + ".svg?color=" + UI.Palette.base;
                config.changes();
            }
        }
    }
}
