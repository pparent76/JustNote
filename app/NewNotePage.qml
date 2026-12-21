import QtQuick.LocalStorage 2.0
import Ubuntu.Components 1.3 as UBC
import QtQuick.Window 2.8
import Ubuntu.Content 1.3
import QtQuick 2.9
import QtQuick.Controls 2.9

// --- PAGE PRINCIPALE ---
UBC.Page {
        id: mainPage
        property int currentNoteId: -1  // -1 = pas de note active
        property bool disableCommit: false
        property int maxNoteSize: 10000
            
        function prepareNewNote() {
        currentNoteId = -1
        noteInput.text = ""
        }
        
        function focusNote() {
        noteInput.forceActiveFocus()  
        }
        
        function initDb() {
            var db = LocalStorage.openDatabaseSync("NotesDB", "1.0", "Notes DB", 10000)
            db.transaction(function(tx) {
                tx.executeSql("CREATE TABLE IF NOT EXISTS notes(id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT, content TEXT)")
            })   
        }
        
        function loadNote(noteID, text) {
           currentNoteId =  noteID
           noteInput.text = text
           noteInput.cursorPosition = noteInput.text.length;
        }
        // --- Base de données ---
        Component.onCompleted: {
            initDb()
            focusNote()
        }

        header: UBC.PageHeader {
            title: "New Note"
            id: buttonHistory
        }

        UBC.TextArea {
            id: noteInput
            focus: true
            property bool changed;
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: buttonHistory.bottom
            anchors.bottom: bottomBar.top
            clip: true
            placeholderText: "Type your note here..."
            wrapMode: Text.Wrap
            font.pixelSize: 18
            inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhNoEditMenu
            
            onTextChanged: {
                changed=true;
                statusIcon.color= "orange"

                //Set a maximum size for note
                if ( text.length > mainPage.maxNoteSize )
                {
                    text=text.substring(0, mainPage.maxNoteSize );
                    cursorPosition = text.length;
                }

                if ( disableCommit != true )
                {
                var db = LocalStorage.openDatabaseSync("NotesDB", "1.0", "Notes DB", 10000)
                if (text.length === 0) {
                    if (currentNoteId > 0) {
                        db.transaction(function(tx) {
                            tx.executeSql("DELETE FROM notes WHERE id = ?", [currentNoteId])
                        })
                        currentNoteId = -1
                    }
                } else {
                    if (currentNoteId < 0) {
                        var now = new Date().toLocaleString()
                        db.transaction(function(tx) {
                            tx.executeSql("INSERT INTO notes(date, content) VALUES (?, ?)", [now, text])
                            var res = tx.executeSql("SELECT last_insert_rowid() AS id")
                            currentNoteId = res.rows.item(0).id
                        })
                    } else {
                        db.transaction(function(tx) {
                            tx.executeSql("UPDATE notes SET content = ? WHERE id = ?", [text, currentNoteId])
                        })
                    }
                }
            }
            }
        }
        // --- BARRE D’ACTIONS EN BAS ---
        Rectangle {
            id: bottomBar
            height: units.gu(4.75)
            width: parent.width
            color: "#333"
            anchors.bottomMargin:  UbuntuApplication.inputMethod.visible ? UbuntuApplication.inputMethod.keyboardRectangle.height/(units.gridUnit / 8) : 0            
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            z: 200

            // --- BOUTON AJOUTER ---
            Button {
                id: addButton
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                
                background: null      // ← enlève tout le fond
                padding: 0            // ← enlève les marges internes

                contentItem: UBC.Icon {
                name: "note-new"
                color: "white"
                width: units.gu(3.5)
                height: units.gu(3.5)
                }

                onClicked: {
                        var oldid=currentNoteId;
                        currentNoteId = -1
                        var db = LocalStorage.openDatabaseSync("NotesDB", "1.0", "Notes DB", 10000)
                                if (oldid < 0) {
                                    var now = new Date().toLocaleString()
                                    db.transaction(function(tx) {
                                        var res=tx.executeSql("INSERT INTO notes(date, content) VALUES (?, ?)", [now, noteInput.text])
                                        noteInput.text = ""
                                        noteInput.focus = true 
                                    })
                                } else {
                                    db.transaction(function(tx) {
                                        tx.executeSql("UPDATE notes SET content = ? WHERE id = ?", [noteInput.text, oldid])
                                        noteInput.text = ""
                                        noteInput.focus = true 
                                    })
                                }

                        
                }
            }

            // --- BOUTON SUPPRIMER ---
            Button {
                id: deleteButton
                anchors.left: addButton.right
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter

                background: null      
                padding: 0

                contentItem: UBC.Icon {
                name: "delete"
                color: "white"
                width: units.gu(3.5)
                height: units.gu(3.5)
                }
                
                onClicked: {
                    if (currentNoteId > 0) {
                        var db = LocalStorage.openDatabaseSync("NotesDB", "1.0", "Notes DB", 10000)
                        db.transaction(function(tx) {
                            tx.executeSql("DELETE FROM notes WHERE id = ?", [currentNoteId])
                        })
                        noteInput.text = ""
                        currentNoteId = -1
                    }
                }
            }

            // --- icone statut sauvegarde ---
                UBC.Icon { 
                id: statusIcon
                name: "drive-harddisk-symbolic" 
                color: "lightgreen" 
                width: units.gu(3.5)
                height: units.gu(3.5)
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                }
        }
                    
        Timer {
        id: myTimer
        interval: 1000        // 1000 ms = 1 seconde
        running: true         // démarre automatiquement
        repeat: true          // boucle indéfiniment

        onTriggered: {
            var db = LocalStorage.openDatabaseSync("NotesDB", "1.0", "Notes DB", 10000);
            db.transaction(function(tx) {
            var res = tx.executeSql("SELECT * FROM notes WHERE id = ?", [currentNoteId]);
            if (res.rows.length >= 1 )
            {
                    var row = res.rows.item(0);
                    if ( row.content == noteInput.text )
                    {
                        statusIcon.color= "lightgreen"
                    }
                    else
                    {
                        statusIcon.color= "lightred"
                    }
            }
            else
            {
                if ( noteInput.text == "" )
                {
                        statusIcon.color= "lightgreen"
                }
                else
                {
                        statusIcon.color= "lightred"
                }
            }
            })

            }
        }
}
