import QtQuick.LocalStorage 2.0
import Lomiri.Components 1.3 as UBC
import QtQuick.Window 2.8
import Lomiri.Content 1.3
import QtQuick 2.9
import QtQuick.Controls 2.9

Item {
    id: historyPage
    visible: true
    anchors.fill: parent
    
    signal editNoteRequest(int noteID, string text)
    Toast {
    id: toast
    anchors.bottom: undefined
    anchors.top: parent.top 
    anchors.topMargin: units.gu(2) 
    anchors.right: parent.right   
    anchors.rightMargin: units.gu(2) 
    anchors.left: undefined
    }

    Flickable {
        id: flick
        clip: true
        anchors.fill: parent
        contentHeight: notesList.implicitHeight

        Column {
            id:notesList
            width: parent.width
            spacing: units.gu(2)
            padding: units.gu(1) 
        }
    }
    
    function loadNotes() {
        // Empty list
        for (var i = notesList.children.length - 1; i >= 0; i--)
            notesList.children[i].destroy();

        var db = LocalStorage.openDatabaseSync("NotesDB", "1.0", "Notes DB", 10000);

        // Load notes from bdd
        db.readTransaction(function(tx) {
            var res = tx.executeSql("SELECT * FROM notes ORDER BY id DESC");

            var noteComponent = Qt.createComponent("Note.qml");
            if (noteComponent.status === Component.Error) {
                console.log("Erreur lors du chargement de Note.qml:", noteComponent.errorString());
                return;
            }

            for (var i = 0; i < res.rows.length; i++) {
                var row = res.rows.item(i);
                var noteObject = noteComponent.createObject(notesList, {
                    date: row.date,
                    content: row.content,
                    id: "note_" + row.id, // optionnel pour debug
                    rowid:row.id,
                    parentToast:toast
                });

                if (noteObject === null) {
                    console.log("Erreur lors de la création de la note ", row.id);
                    continue;
                }
                
                // Connexion du signal de Note.qml
                noteObject.editRequested.connect(function(noteID, text) {
                    historyPage.editNoteRequest(noteID, text);
                });
            }
        });    
    }

}
