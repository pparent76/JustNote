import QtQuick 2.9
import QtQuick.Controls 2.9
import QtQuick.LocalStorage 2.0
import Lomiri.Components 1.3 as UBC

Rectangle {
    id: mainRect
    width: parent ? parent.width - units.gu(2): 200
    color: "#ffec20"
    radius: 10
    property var date
    property var content
    property var rowid
    property Item parentToast
    property bool expanded: false
    property real maxTextHeight: units.gu(20)

    signal editRequested(int noteID, string text)
    
    Row {
        UBC.Icon {
                id: clock
                name: "clock"
                color: "#6d6d6d"
                width: units.gu(2.5)
                height: units.gu(2.5)
                anchors.left: parent.left
                anchors.top:parent.top                
                anchors.leftMargin:  units.gu(1.5)
                anchors.topMargin:  units.gu(1.5)
        }
        
        Text {
            id: text1
            anchors.left: clock.right
            anchors.right: parent.right
            anchors.top:parent.top
            anchors.leftMargin:  units.gu(0.5)
            anchors.topMargin:  units.gu(1.5)
            text: date
            font.bold: true
            font.pixelSize: 13
            color: "#6d6d6d"
            wrapMode: Text.Wrap
        }
    }

        Item{
            id: text2
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: moreButton.top
            anchors.rightMargin:  units.gu(0.5)
            anchors.leftMargin:  units.gu(0.5)
            anchors.bottomMargin:  units.gu(1)
            height: mainRect.expanded
            ? text2inner.requiredTextHeight
            : Math.min(text2inner.requiredTextHeight,
                       mainRect.maxTextHeight)
            clip: true

            TextArea {
                id: text2inner
                property real requiredTextHeight: contentHeight + topPadding + bottomPadding
                height: requiredTextHeight
                text: content
                anchors.top: parent.top
                font.pixelSize: 15
                font.italic: true
                readOnly: true
                wrapMode: TextEdit.Wrap
                color: "#222222"
                background: Rectangle { color: "transparent" }
                width: parent.width
            }
        }

            Text {
                id: moreButton
                anchors.bottom: lowrect.top
                anchors.horizontalCenter: parent.horizontalCenter

                visible: text2inner.requiredTextHeight > mainRect.maxTextHeight
                height: visible ? units.gu(4) : 0

                text: mainRect.expanded ? "Show less..." : "Show more..."
                font.underline: true
                font.pixelSize: 13
                color: "#6d6d6d"
                verticalAlignment: Text.AlignVCenter

                MouseArea {
                    anchors.fill: parent
                    onClicked: mainRect.expanded = !mainRect.expanded
                }
            }
                Rectangle {
                    color:"#ffdd33"
                    height:units.gu(4.76)
                    width: parent.width
                    id:lowrect
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom:parent.bottom
                
                        
                    
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right 
                        anchors.rightMargin:  units.gu(0.7)
                        id: buttons
                        spacing: units.gu(0.8)

                        ToolButton {
                            id:toolButton1
                           contentItem: UBC.Icon {
                                name: "edit-paste"
                                color: "grey"
                                width: units.gu(2.5)
                                height: units.gu(2.5)
                            }
                            onClicked: {                
                                textEdit.text  = text2inner.text
                                textEdit.selectAll()
                                textEdit.copy()
                                toast.show("Note copied to clipboard!","select","grey","#d9fdd3") 
                                btn.checked = false
                            }
                            background: none;
                        }
                        ToolButton {
                            contentItem: UBC.Icon {
                                name: "delete"
                                color: "grey"
                                width: units.gu(2.5)
                                height: units.gu(2.5)
                            }
                            onClicked: {
                                var db = LocalStorage.openDatabaseSync("NotesDB", "1.0", "Notes DB", 10000)
                                db.transaction(function(tx) { tx.executeSql("DELETE FROM notes WHERE id = ?", [rowid]) })
                                parentToast.show("Note deleted!","delete","white","#d60000") 
                                mainRect.destroy()
                            }
                            background: none;
                        }
                        ToolButton {
                        contentItem: UBC.Icon {
                                name: "compose"
                                color: "grey"
                                width: units.gu(2.5)
                                height: units.gu(2.5)
                            }
                         onClicked: {
                                mainRect.editRequested(rowid,text2inner.text)
                          }
                          background: none;
                        }
                        ToolButton {
                        contentItem: UBC.Icon {
                                name: "note-new"
                                color: "grey"
                                width: units.gu(2.5)
                                height: units.gu(2.5)
                            }
                            onClicked: {
                                var db = LocalStorage.openDatabaseSync("NotesDB", "1.0", "Notes DB", 10000)
                                db.transaction(function(tx) {
                                    var now = new Date().toLocaleString()
                                    tx.executeSql("INSERT INTO notes(date, content) VALUES (?, ?)", [now, text2inner.text])
                                    var res = tx.executeSql("SELECT last_insert_rowid() AS id")
                                    mainRect.editRequested( res.rows.item(0).id , text2inner.text )
                                })
                                loadNotes()
                            }
                           background: none; 
                        }
                    }
                    }
                    
         height: text1.implicitHeight+text2.height+moreButton.height+lowrect.height + units.gu(2.5)
         
         
    //Dummy textedit to me able to copy to ClipBoard
     TextEdit{
        id: textEdit
        visible: false
      }
      
    Toast {
    id: toast
    anchors.rightMargin: units.gu(1) 
    }

}
