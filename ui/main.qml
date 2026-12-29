// This file is part of Slimbook ControlPanel - <https://github.com/Slimbook-Team/slimbook-controlpanel>
// SPDX-FileCopyrightText: 2025 Slimbook development team <dev@slimbook.com>
// SPDX-License-Identifier: GPL-3.0-or-later

import "." as UI

import QtQuick
import QtQuick.Layouts
//import QtQuick.Controls.Material
import QtQuick.Controls as QQC2
import Qt.labs.qmlmodels
import Qt.labs.platform as Platform

QQC2.Pane {
    id: main
    width: 640
    height: 700

    property var config: undefined

    signal reloadSettings()
    signal settingsReloaded()

    SystemPalette {
        id: systemPalette
        colorGroup: SystemPalette.Active
    }

    background: Rectangle {
        color: UI.Palette.opacity ? UI.Palette.background : systemPalette.window
    }

    function setCustomTDP(profile) {
        if (main.config["custom-tdp"]["enabled"]) {
            console.log("Setting a custom TDP...");

            bridge.setTDP(main.config["custom-tdp"][profile][0],
                          main.config["custom-tdp"][profile][1],
                          main.config["custom-tdp"][profile][2]);
        }
        else {
            if (bridge.isQC71) {
                //disable custom tdp feature
            }
        }
    }

    function updateLayout() {
        var items = [];

        for (var n=0;n<container.children.length;n++) {
            var item = container.children[n];

            var properties = [];

            if (item.objectName == "Value") {
                properties = ["objectName","row","col","sensor","label","unit","warning","critical","minimum","maximum"];
            }
            else if (item.objectName == "MultiValue") {
                properties = ["objectName","row","col","sensor","label","unit","warning","critical","minimum","maximum"];
            }
            else if (item.objectName == "Badge") {
                properties = ["objectName","row","col","source"];
            }
            else {
                properties = ["objectName","row","col"];
            }

            if (properties.length > 0) {
                var nitem = {};
                console.log("item "+item.objectName);
                for (let prop of properties) {
                    if (item[prop] === undefined || item[prop] == Infinity || item[prop] == -Infinity) {
                        continue;
                    }
                    nitem[prop] = item[prop];
                    //console.log("* " + prop + "=" + item[prop]);
                }

                items.push(nitem);
            }

            properties = [];
        }

        main.config["layout"] = items;
        main.config["logo"] = logo.path;
        bridge.saveConfig(main.config);
    }

    Connections {
        target: bridge

        onUpowerProfileChanged: {
            setCustomTDP(bridge.upowerProfile);
        }
    }

    onReloadSettings: {
        console.log("Reloading settings...");
        sampleTimer.interval = main.config["sample-rate"] * 1000;
        containerArea.showGrid = main.config["showGrid"];
        console.log("grid: "+containerArea.showGrid);
        settingsReloaded();
    }
    
    Component.onDestruction: {
        main.config["window"] = {};
        main.config["window"]["width"] = main.width;
        main.config["window"]["height"] = main.height;
        bridge.saveConfig(main.config);
    }

    /*
    Platform.SystemTrayIcon {
        visible: true
        icon.source: "qrc:/images/tray-base-light.svg"

        menu: Platform.Menu {

            Platform.MenuItem {
                text: qsTr("Open")
                onTriggered: {
                    view.show();
                }
            }

            Platform.MenuItem {
                text: qsTr("Quit")
                onTriggered: Qt.quit()
            }

        }
    }
    */
    
    ListModel {
        id: winlist
        
        ListElement {
            name: qsTr("Dashboard")
            index: 0
            source: "image://themed/images/menu-dashboard.svg"
        }
        
        ListElement {
            name: qsTr("Settings")
            index: 1
            source: "image://themed/images/menu-settings.svg"
        }

        ListElement {
            name: qsTr("TDP Settings")
            index: 2
            source: "image://themed/images/menu-tdp.svg"
        }
        
        ListElement {
            name: qsTr("Data")
            index: 3
            source: "image://themed/images/menu-raw.svg"
        }
        
    }
    
    ListView {
        id: menu
        model: winlist
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: 64
        
        delegate: QQC2.Button {
            required property string name
            required property int index
            required property string source
            
            //text: name
            /*
            icon.source: iconName
            icon.width: 32
            icon.height: 32
            icon.color:"transparent"
            */

            Image {
                width: 32
                height: 32
                source: parent.source + "?color=" + UI.Palette.base
                anchors.centerIn: parent
            }

            flat:true
            width:64
            height: 36
            highlighted: swipe.currentIndex == index
            
            onClicked: {
                //console.log("Move to " + index);
                swipe.setCurrentIndex(index);
            }
        }
    }
    
    QQC2.SwipeView {
        id: swipe
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: menu.right
        anchors.right: parent.right
        
        clip:true
        currentIndex: 0
        orientation: Qt.Vertical
        interactive: false
        
        onCurrentIndexChanged: {
            //console.log(currentIndex);
        }
        
        QQC2.Pane {
            id: dashboard

            background: Rectangle {
                color: UI.Palette.opacity ? UI.Palette.background : systemPalette.window
            }

            Component.onCompleted: {
                console.log("Available sensors:");
                for (var sensor in bridge.sensorList) {
                    console.log("+",bridge.sensorList[sensor]);
                }

                console.log(bridge.vendor);
                console.log(bridge.product);
                console.log(bridge.slimbookModel);
                console.log(bridge.slimbookFamily);

                main.config = bridge.loadConfig();
                var defaultConfig = undefined;

                if (main.config === undefined) {
                    var config = bridge.loadDefaults();

                    for (var n=0;n<config.length;n++) {

                        var match = false;

                        switch (config[n].match.mode) {
                            case "dmi":
                                var dmivendor = config[n].match.vendor;
                                var dmiproduct = config[n].match.product;
                                if (dmivendor.match(bridge.vendor) && dmiproduct.match(bridge.product)) {
                                    match = true;
                                }
                            break;

                            case "family":
                                var family = config[n].match.family;

                                if (family.match(bridge.slimbookFamily)) {
                                    match = true;
                                }
                            break;

                            case "model":
                                var model = config[n].match.model;

                                if (model == bridge.slimbookModel) {
                                    match = true;
                                }
                            break;

                            case "default":
                                defaultConfig = config[n];
                            break;
                        }

                        console.log("* ",config[n].name," match:",match);

                        if (match == false) {
                            continue;
                        }

                        main.config = Object.assign({}, config[n]);

                        console.log("creating default config");
                        console.log(main.config);
                        bridge.saveConfig(config[n]);
                        break;

                    }

                    if (main.config === undefined && defaultConfig !== undefined) {
                        console.log("using default template");
                        main.config = Object.assign({}, defaultConfig);
                        bridge.saveConfig(main.config);
                    }
                }

                if (main.config.theme !== undefined) {
                    UI.Palette.theme = main.config.theme;
                }
                else {
                    main.config["theme"] = "default";
                }

                if (main.config.logo !== undefined) {
                    /* update logo to themed ones */
                    main.config.logo = main.config.logo.replace("qrc:/","image://themed/");
                    logo.path = main.config.logo;
                    console.log("logo ",main.config.logo);
                }
                
                if (main.config.window !== undefined) {
                    main.width = main.config.window.width;
                    main.height = main.config.window.height;
                }
                
                if (main.config.columns !== undefined) {
                    main.config.columns = container.columns;
                }
                
                if (main.config.rows !== undefined) {
                    main.config.rows = container.rows;
                }
                
                if (main.config.showGrid == undefined) {
                    console.log("generating a default value for showgrid");
                    //main.config.showGrid = false;
                    main.config["showGrid"] = false;
                }

                console.log("Layout size "+main.config.columns+"x"+main.config.rows);
                
                for (var i=0;i<main.config.layout.length;i++) {
                    var item = main.config.layout[i];
                    console.log("item " + item.objectName);

                    if (item.objectName == "Value") {
                        var component = Qt.createComponent("Value.qml");

                        //delete item.widget;
                        var o = component.createObject(container,item);

                        o.Layout.row = item.row;
                        o.Layout.column = item.col;
                    }

                    if (item.objectName == "MultiValue") {
                        var component = Qt.createComponent("MultiValue.qml");

                        //delete item.widget;
                        var o = component.createObject(container,item);

                        o.Layout.row = item.row;
                        o.Layout.column = item.col;
                    }

                    if (item.objectName == "SystemProfile") {
                        var component = Qt.createComponent("SystemProfile.qml");
                        var o = component.createObject(container,item);

                        o.Layout.row = item.row;
                        o.Layout.column = item.col;
                    }

                    if (item.objectName == "CpuInfo") {
                        var component = Qt.createComponent("CpuInfo.qml");
                        var o = component.createObject(container,item);

                        o.Layout.row = item.row;
                        o.Layout.column = item.col;
                    }

                    if (item.objectName == "SlimbookProfile") {
                        var component = Qt.createComponent("SlimbookProfile.qml");
                        var o = component.createObject(container,item);

                        o.Layout.row = item.row;
                        o.Layout.column = item.col;
                    }

                    if (item.objectName == "TDP") {
                        var component = Qt.createComponent("TDP.qml");
                        var o = component.createObject(container,item);

                        o.Layout.row = item.row;
                        o.Layout.column = item.col;
                    }

                    if (item.objectName == "Badge") {
                        var component = Qt.createComponent("Badge.qml");
                        var o = component.createObject(container,item);

                        o.Layout.row = item.row;
                        o.Layout.column = item.col;
                    }

                }

                console.log(bridge.getCPUName());
                console.log(bridge.getTDP());

                main.reloadSettings();

            }

            Timer {
                id: sampleTimer
                interval: 1000
                running: true
                repeat: true

                onTriggered:{
                    bridge.updateSensors();
                }
            }

            QQC2.Dialog {
                id: dialogConfig
                property var target: null
                property var config: null
                title: "Configuration"
                standardButtons: QQC2.Dialog.Ok | QQC2.Dialog.Cancel
                modal: true
                width: 500
                height: 400
                anchors.centerIn: parent

                onOpened: {
                    console.log("dialog is ready");
                    console.log("configuring a "+target.objectName);

                    dialogConfig.contentItem.children = [];

                    var component = Qt.createComponent(target.objectName+"Config.qml");
                    var o = component.createObject(dialogConfig.contentItem,{target:target});
                    config = o;
                    o.changes.connect(function () {
                       standardButton(QQC2.Dialog.Ok).enabled = true;
                    });

                    standardButton(QQC2.Dialog.Ok).enabled = false;
                }

                onAccepted:{
                    config.save();
                    main.updateLayout();
                }

                onRejected: {

                }
            }

            QQC2.Menu {
                id: contextSlotMenu
                property var target: null

                QQC2.MenuItem {
                    text: "Delete"

                    onTriggered: {
                        console.log(contextSlotMenu.target.objectName);
                        contextSlotMenu.target.destroy();
                        contextSlotMenu.target = null;
                        
                        main.updateLayout();
                    }
                }

                QQC2.MenuItem {
                    text: "Configure"

                    onTriggered: {
                        if (contextSlotMenu.target.objectName == "Value" || contextSlotMenu.target.objectName == "Badge") {
                            dialogConfig.target = contextSlotMenu.target;
                            dialogConfig.open();
                        }
                    }
                }
            }

            QQC2.Menu {
                id: contextSlotAddMenu
                property int targetColumn:0
                property int targetRow:0
                
                function addSlot(what) {
                    var component = Qt.createComponent(what);
                    var o = component.createObject(container);
                    o.col = contextSlotAddMenu.targetRow;
                    o.row = contextSlotAddMenu.targetColumn;
                    o.Layout.row = contextSlotAddMenu.targetRow;
                    o.Layout.column = contextSlotAddMenu.targetColumn;
                    
                    main.updateLayout();
                }
                

                QQC2.Menu {
                    title: "Add"

                    QQC2.MenuItem {
                        text: "Value"
                        
                        onTriggered: {
                            contextSlotAddMenu.addSlot("Value.qml");
                        }
                    }

                    QQC2.MenuItem {
                        text: "Multi Value"
                        
                        onTriggered: {
                            contextSlotAddMenu.addSlot("MultiValue.qml");
                        }
                    }

                    QQC2.MenuItem {
                        text: "System Profile"
                        
                        onTriggered: {
                            contextSlotAddMenu.addSlot("SystemProfile.qml");
                        }
                    }

                    QQC2.MenuItem {
                        text: "Slimbook Profile"
                        
                        onTriggered: {
                            contextSlotAddMenu.addSlot("SlimbookProfile.qml");
                        }
                    }

                    QQC2.MenuItem {
                        text: "CPU Info"
                        
                        onTriggered: {
                            contextSlotAddMenu.addSlot("CpuInfo.qml");
                        }
                    }

                    QQC2.MenuItem {
                        text: "TDP"
                        
                        onTriggered: {
                            contextSlotAddMenu.addSlot("TDP.qml");
                        }
                    }

                    QQC2.MenuItem {
                        text: "Badge"

                        onTriggered: {
                            contextSlotAddMenu.addSlot("Badge.qml");
                        }
                    }
                }
            }

            ColumnLayout {
                anchors.fill:parent

                Image {
                    id: logo
                    objectName: "Logo"
                    height: 128
                    fillMode: Image.PreserveAspectFit
                    property string path

                    source: {
                        if (path.startsWith("image://themed")) {
                            console.log("logo path:",path);
                            return path + "?color=" + UI.Palette.base;
                        }
                        else {
                            return path;
                        }
                    }


                    Layout.alignment: Qt.AlignHCenter

                    QQC2.Menu {
                        id: menuLogo
                        title: "logo settings"

                        QQC2.MenuItem {
                            text: "Change logo"

                            onTriggered: {
                                dialogConfig.target = logo;
                                dialogConfig.open();
                            }
                        }

                    }

                    MouseArea {
                        anchors.fill:logo
                        acceptedButtons: Qt.RightButton

                        onClicked: (mouse) => {
                            menuLogo.x = mouse.x;
                            menuLogo.y = mouse.y;
                            menuLogo.open();
                        }
                    }
                }

                Item {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Canvas {
                        id: containerCanvas
                        anchors.fill:containerArea
                        
                        Connections {
                            target: containerArea
                            
                            function onShowGridChanged() {
                                containerCanvas.requestPaint();
                            }
                        }

                        onPaint: {
                            var ctx = getContext("2d");

                            ctx.clearRect(0,0,width,height);

                            ctx.strokeStyle = UI.Palette.base

                            if (containerArea.showGrid) {
                                ctx.beginPath();

                                ctx.moveTo(0,0);
                                ctx.lineTo(width,0);
                                ctx.lineTo(width,height);
                                ctx.lineTo(0,height);
                                ctx.lineTo(0,0);

                                ctx.closePath();
                                ctx.stroke();

                                var cw = 128;
                                for (var n = 1;n<container.columns; n++) {
                                    cw = cw + container.columnSpacing/2;

                                    ctx.beginPath();
                                    ctx.moveTo(cw ,0);
                                    ctx.lineTo(cw ,height);
                                    ctx.closePath();
                                    ctx.stroke();
                                    cw = 128 + cw + container.columnSpacing/2;
                                }

                                var rw = 128;
                                for (var n = 0;n<container.rows; n++) {
                                    rw = rw + container.rowSpacing/2;
                                    ctx.beginPath();
                                    ctx.moveTo(0,rw);
                                    ctx.lineTo(width,rw);
                                    ctx.closePath();
                                    ctx.stroke();
                                    rw = 128 + rw + container.rowSpacing/2;
                                }
                            }

                        }
                    }

                    MouseArea {
                        id: containerArea
                        //anchors.fill:container
                        property bool showGrid: main.config["showGrid"]
                        
                        x:container.x
                        y:container.y
                        width: (container.columns * 128) + (container.columnSpacing * (container.columns - 1))
                        height: (container.rows * 128) + (container.rowSpacing * (container.rows - 1))


                        acceptedButtons: Qt.RightButton

                        onClicked: (mouse) => {
                            if (mouse.button == Qt.RightButton) {
                                
                                var point = dashboard.mapFromItem(containerArea ,mouse.x,mouse.y);
                                contextSlotAddMenu.x = point.x;
                                contextSlotAddMenu.y = point.y;

                                var gw = width / container.columns;
                                var gh = height / container.rows;

                                console.log("grid size "+container.columns+"x"+container.rows);

                                gw = Math.floor(gw);
                                gh = Math.floor(gh);

                                var tc = mouse.x / gw;
                                var tr = mouse.y / gh;

                                tc = Math.floor(tc);
                                tr = Math.floor(tr);

                                console.log("target "+tc+","+tr);

                                contextSlotAddMenu.targetColumn = tc;
                                contextSlotAddMenu.targetRow = tr;
                                contextSlotAddMenu.open();
                            }
                        }
                    }

                    /* container */
                    GridLayout {
                        id: container
                        columns: main.config.columns
                        rows: main.config.rows
                        //Layout.alignment: Qt.AlignHCenter
                        anchors.centerIn:parent
                        rowSpacing: 4
                        columnSpacing:4
                        //width: (columns * 128) + (columnSpacing * (columns - 1))
                        //height: (rows * 128) + (rowSpacing * (rows - 1))

                        function menu(target,x,y)
                        {
                            console.log(target.objectName);
                            var point = dashboard.mapFromItem(target,x,y);
                            contextSlotMenu.x = point.x;
                            contextSlotMenu.y = point.y;
                            contextSlotMenu.target = target;
                            contextSlotMenu.open();
                        }

                        function recompute(target)
                        {
                            var source_row = target.Layout.row;
                            var source_column = target.Layout.column;

                            console.log("recomputing...");
                            var gw = containerArea.width / columns;
                            var gh = containerArea.height / rows;
                            
                            console.log("grid size "+columns+"x"+rows);

                            gw = Math.floor(gw);
                            gh = Math.floor(gh);

                            var tc = target.x / gw;
                            var tr = target.y / gh;

                            tc = Math.floor(tc);
                            tr = Math.floor(tr);

                            console.log("target "+tc+","+tr);

                            var available = true;

                            if (tr == -1) {
                                tr = 0;
                            }

                            if (tc == -1) {
                                tc = 0;
                            }

                            if (tr < 0 || tc < 0 || tr >= container.rows || tc >= container.columns) {
                                console.log("Out of bounds");
                                available = false;
                            }
                            else {
                                for (var n=0;n<children.length;n++) {
                                    //console.log(children[n].Layout.column + "/" + children[n].Layout.row);
                                    if (children[n] != target) {
                                        if (children[n].Layout.column == tc && children[n].Layout.row == tr) {
                                            console.log("Place already occupied by "+children[n].objectName);
                                            available = false;
                                        }
                                    }
                                }
                            }

                            if (available) {
                                console.log("moving...");
                                target.Layout.column = tc;
                                target.Layout.row = tr;
                                target.col = target.Layout.column;
                                target.row = target.Layout.row;

                                main.updateLayout();
                            }
                            else {
                                target.Layout.column = 0;
                                target.Layout.column = source_column;
                                target.Layout.row = 0;
                                target.Layout.row = source_row;
                            }
                        }

                    }
                    /* container */
                }

                QQC2.Label {
                    Layout.alignment: Qt.AlignHCenter
                    height: 16
                    color: UI.Palette.base

                    text: bridge.vendor + "/" + bridge.product
                }
                
            }
        }
        
        QQC2.Pane {
            id: settings
            property bool changes: false
            /*
            background: Rectangle {
                color: UI.Palette.background
            }
            */
            ColumnLayout {
                anchors.fill: parent

                RowLayout {
                    Layout.fillWidth: true

                    QQC2.Label {
                        Layout.alignment: Qt.AlignRight
                        text: "Sensor update time (seconds):"
                    }

                    QQC2.TextField {
                        id: cfgSampleRate

                        Layout.alignment: Qt.AlignRight
                        property string last : main.config["sample-rate"]

                        text: main.config["sample-rate"]
                        validator: DoubleValidator {
                            top: 30.000
                            bottom: 0.100
                            decimals: 3
                            notation: DoubleValidator.StandardNotation
                        }

                        horizontalAlignment : TextInput.AlignHCenter

                        Layout.preferredWidth: 64

                        onEditingFinished: {
                            if (acceptableInput) {
                                settings.changes = true;
                                last = text;
                            }

                        }

                        onAcceptableInputChanged: {
                            color = acceptableInput ? "black" : "red";
                        }
                    }
                }
                
                RowLayout {
                    Layout.fillWidth: true
                    
                    QQC2.CheckBox {
                        id: chkGrid
                        checked: main.config["showGrid"] == undefined ? false:main.config["showGrid"]
                        text: "Show grid"
                        
                        onClicked: {
                            settings.changes = true;
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        Layout.alignment: Qt.AlignRight
                        text: "Color theme:"
                    }

                    QQC2.ComboBox {
                        id: cmbTheme
                        Layout.alignment: Qt.AlignHCenter
                        model:["default","nord","e01","cozy","neo","86"]

                        Connections {
                            target: main

                            function onSettingsReloaded() {
                                console.log("current theme:",main.config["theme"]);
                                cmbTheme.currentIndex = cmbTheme.find(main.config["theme"]);
                            }
                        }

                        onActivated: {
                            settings.changes = true;
                        }
                    }

                }

                Item {
                    Layout.fillHeight: true
                }

                RowLayout {
                    Layout.alignment: Qt.AlignBottom

                    Item {
                        Layout.fillWidth: true
                    }

                    QQC2.Button {
                        Layout.alignment: Qt.AlignRight
                        text: "Apply"
                        enabled: settings.changes

                        onClicked: {
                            main.config["sample-rate"] = parseFloat(cfgSampleRate.last.replace(",","."));
                            main.config["showGrid"] = (chkGrid.checkState == Qt.Checked);

                            UI.Palette.theme = cmbTheme.currentValue;
                            main.config["theme"] = UI.Palette.theme;

                            settings.changes = false;
                            console.log("sample rate:",main.config["sample-rate"]);
                            bridge.saveConfig(main.config);
                            main.reloadSettings();
                        }
                    }
                }
            }
        }
        
        QQC2.Pane {
            id: tdpsettings
            property bool changes: false

            function applySettings() {
                main.config["custom-tdp"] = {
                    "enabled":chkTDPEnable.checked,
                    "power-saver" : [
                        parseInt(txtTDP20.text),
                        parseInt(txtTDP21.text),
                        parseInt(txtTDP22.text)
                    ],
                    "balanced" : [
                        parseInt(txtTDP10.text),
                        parseInt(txtTDP11.text),
                        parseInt(txtTDP12.text)
                    ],
                    "performance" : [
                        parseInt(txtTDP00.text),
                        parseInt(txtTDP01.text),
                        parseInt(txtTDP02.text)
                    ]
                };

                bridge.saveConfig(main.config);
            }

            Connections {
                target: main

                function onSettingsReloaded() {
                    console.log("TDP Settings...");

                    if (main.config["custom-tdp"] === undefined) {

                        var pl = bridge.getTDP();

                        if (pl[0] < 1) {
                            pl[0] = 10;
                        }

                        if (pl[1] < 1) {
                            pl[1] = 15;
                        }

                        if (pl[2] < 1) {
                            pl[2] = 20;
                        }

                        txtTDP00.text = pl[0];
                        txtTDP01.text = pl[1];
                        txtTDP02.text = pl[2];

                        txtTDP10.text = pl[0];
                        txtTDP11.text = pl[1];
                        txtTDP12.text = pl[2];

                        txtTDP20.text = pl[0];
                        txtTDP21.text = pl[1];
                        txtTDP22.text = pl[2];

                        tdpsettings.applySettings();
                    }
                    else {

                        txtTDP00.text = main.config["custom-tdp"]["performance"][0];
                        txtTDP01.text = main.config["custom-tdp"]["performance"][1];
                        txtTDP02.text = main.config["custom-tdp"]["performance"][2];

                        txtTDP10.text = main.config["custom-tdp"]["balanced"][0];
                        txtTDP11.text = main.config["custom-tdp"]["balanced"][1];
                        txtTDP12.text = main.config["custom-tdp"]["balanced"][2];

                        txtTDP20.text = main.config["custom-tdp"]["power-saver"][0];
                        txtTDP21.text = main.config["custom-tdp"]["power-saver"][1];
                        txtTDP22.text = main.config["custom-tdp"]["power-saver"][2];

                        chkTDPEnable.checked = main.config["custom-tdp"]["enabled"];
                    }
                }
            }

            ColumnLayout {
                anchors.fill: parent

                RowLayout {
                    Layout.fillWidth: true

                    QQC2.CheckBox {
                        id: chkTDPEnable
                        checked: false
                        text: qsTr("Enable custom TDP profiles")

                        onClicked: {
                            tdpsettings.changes = true;
                        }
                    }
                }

                GridLayout {
                    id: gridTDP
                    enabled: chkTDPEnable.checked

                    Layout.fillWidth: true
                    rows: 4
                    columns: 4

                    QQC2.Label {
                        Layout.row: 1
                        Layout.column: 0

                        text: qsTr("Performance")
                    }

                    QQC2.Label {
                        Layout.row: 2
                        Layout.column: 0

                        text: qsTr("Balanced")
                    }

                    QQC2.Label {
                        Layout.row: 3
                        Layout.column: 0

                        text: qsTr("Energy Saver")
                    }

                    QQC2.Label {
                        Layout.row: 0
                        Layout.column: 1

                        text: qsTr("Sustain")
                    }

                    QQC2.Label {
                        Layout.row: 0
                        Layout.column: 2

                        text: qsTr("Short")
                    }

                    QQC2.Label {
                        Layout.row: 0
                        Layout.column: 3

                        text: qsTr("Peak")
                    }

                    QQC2.TextField {
                        id: txtTDP00

                        Layout.row: 1
                        Layout.column: 1
                        Layout.preferredWidth: 64

                        validator: IntValidator {
                            bottom: 1
                            top: 300
                        }
                    }

                    QQC2.TextField {
                        id: txtTDP01

                        Layout.row: 1
                        Layout.column: 2
                        Layout.preferredWidth: 64

                        validator: IntValidator {
                            bottom: 1
                            top: 300
                        }
                    }

                    QQC2.TextField {
                        id: txtTDP02

                        Layout.row: 1
                        Layout.column: 3
                        Layout.preferredWidth: 64

                        validator: IntValidator {
                            bottom: 1
                            top: 300
                        }
                    }

                    QQC2.TextField {
                        id: txtTDP10

                        Layout.row: 2
                        Layout.column: 1
                        Layout.preferredWidth: 64

                        validator: IntValidator {
                            bottom: 1
                            top: 300
                        }
                    }

                    QQC2.TextField {
                        id: txtTDP11

                        Layout.row: 2
                        Layout.column: 2
                        Layout.preferredWidth: 64

                        validator: IntValidator {
                            bottom: 1
                            top: 300
                        }
                    }

                    QQC2.TextField {
                        id: txtTDP12

                        Layout.row: 2
                        Layout.column: 3
                        Layout.preferredWidth: 64

                        validator: IntValidator {
                            bottom: 1
                            top: 300
                        }
                    }

                    QQC2.TextField {
                        id: txtTDP20

                        Layout.row: 3
                        Layout.column: 1
                        Layout.preferredWidth: 64

                        validator: IntValidator {
                            bottom: 1
                            top: 300
                        }
                    }

                    QQC2.TextField {
                        id: txtTDP21

                        Layout.row: 3
                        Layout.column: 2
                        Layout.preferredWidth: 64

                        validator: IntValidator {
                            bottom: 1
                            top: 300
                        }
                    }

                    QQC2.TextField {
                        id: txtTDP22

                        Layout.row: 3
                        Layout.column: 3
                        Layout.preferredWidth: 64

                        validator: IntValidator {
                            bottom: 1
                            top: 300
                        }
                    }
                }

                Item {
                    Layout.fillHeight: true
                }

                RowLayout {
                    Layout.alignment: Qt.AlignBottom

                    Item {
                        Layout.fillWidth: true
                    }

                    QQC2.Button {
                        Layout.alignment: Qt.AlignRight
                        text: qsTr("Apply")
                        enabled: tdpsettings.changes

                        onClicked: {

                            tdpsettings.applySettings();
                            tdpsettings.changes = false;
                        }
                    }
                }
            }
        }

        QQC2.Pane {
            id: rawdata

            Connections {
                target: bridge

                function onSensorsUpdated()
                {

                    //tableModel.clear();
                    for (var n=0;n<tableModel.count;n++) {
                        var sensor = tableModel.get(n).sensor;
                        tableModel.get(n).value = bridge.readSensor(sensor);
                    }

                }
            }

            Component.onCompleted: {
                for (var item in bridge.sensorList) {
                    var sensorName = bridge.sensorList[item];
                    tableModel.append(
                        {
                            sensor: sensorName,
                            label: bridge.getSensorLabel(sensorName),
                            value: bridge.readSensor(bridge.sensorList[item])

                        });

                }
            }
            
            ListModel {
                id: tableModel

            }

            ListView {
                id: tableView
                anchors.fill: parent
                
                model: tableModel
                interactive: true
                spacing: 2

                delegate: Rectangle {
                    color: "transparent"
                    radius: 4
                    border.width: 1
                    border.color: UI.Palette.base
                    height: 32
                    width: tableView.width

                    RowLayout {
                        anchors.fill: parent


                        QQC2.Label {
                            Layout.alignment: Qt.AlignLeft
                            //Layout.fillWidth: true
                            Layout.leftMargin: 6

                            text: (label.length > 0) ? (sensor + " ["+label+"]") : (sensor)
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        QQC2.Label {
                            Layout.alignment: Qt.AlignRight
                            Layout.rightMargin: 6
                            text: value.toFixed(2)
                        }
                    }

                }

            }
            
        }
    }
}

