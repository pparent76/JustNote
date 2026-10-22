// Toast.qml
import QtQuick 2.9
import QtQuick.Controls 2.9
import Ubuntu.Components 1.3 as UBC

Rectangle {
    id: root
    radius: 8
    color: "#d9fdd3"
    z: 100
    opacity: 0
    visible: false

    // Ces anchors dépendront du parent (définis dans le parent si besoin)
    anchors.bottom: parent ? parent.bottom : undefined
    anchors.right:  parent ? parent.right : undefined
    anchors.rightMargin: units.gu(2) 
    anchors.bottomMargin: units.gu(1) 
    anchors.leftMargin: 100

    implicitWidth: toastRow.width + 24
    implicitHeight: toastRow.height + 3

    Row {
        id: toastRow
        anchors.centerIn: parent
        spacing: 7
        padding: 12

        UBC.Icon {
            id: toastIcon
            name : "select"
            width: 20
            height: 20
            color: "white"
            visible: source !== ""
        }

        Text {
            id: toastText
            color: "black"
            font.pixelSize: 14
            font.bold: true
        }
    }

    Behavior on opacity {
        NumberAnimation { duration: 300 }
    }

    Timer {
        id: timer
        repeat: false
        interval: 2000
        onTriggered: {
            root.opacity = 0
            Qt.callLater(() => root.visible = false)
        }
    }

    // === Méthode publique ===
    function show(msg,iconname,color,backgroundcolor) {
        toastText.text = msg
        root.visible = true
        root.opacity = 1
        toastIcon.name=iconname
        toastIcon.color=color
        toastText.color=color
        root.color = backgroundcolor
        timer.restart()
    }
}
