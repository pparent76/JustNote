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
    
    property int maxNotesPerPage: 50
    property int currentPage: 0
    property int currentNotesNumber: 0    
    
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
    
    Item{
        id: navigationBar
        visible: currentNotesNumber > maxNotesPerPage
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: currentNotesNumber > maxNotesPerPage ? units.gu(5) : 0 
        UBC.Button{
         id: firstButton
         anchors.left: parent.left
         anchors.bottom: parent.bottom
         anchors.leftMargin: units.gu(0.2) 
         color: "#FAFAF9"
         text: "first"  
         onClicked: {
         currentPage = 0;
         loadNotes( currentPage );
         }
        }
        UBC.Button{
         anchors.left: firstButton.right
         anchors.bottom: parent.bottom
         anchors.leftMargin: units.gu(0.2)          
         text: "←"  
         color: "#F5F5F4"
         onClicked: {
         if (currentPage > 0)
            currentPage = currentPage - 1;
         loadNotes( currentPage );
         }
        }
        UBC.Button{
         anchors.bottom: parent.bottom
         anchors.horizontalCenter: parent.horizontalCenter
         text: (historyPage.currentPage + 1) + "/" + Math.ceil(currentNotesNumber/maxNotesPerPage) ;
         color: "#E7E5E4"
        }
        UBC.Button{
         id: rightButton
         anchors.bottom: parent.bottom
         anchors.right: lastButton.left
         anchors.rightMargin: units.gu(0.2)          
         text: "→"  
         color: "#F5F5F4"
         onClicked: {
         if ( currentPage + 1 < Math.ceil(currentNotesNumber/maxNotesPerPage) )
            currentPage = currentPage + 1;
         loadNotes( currentPage );
         }
        }
        UBC.Button{
         id: lastButton
         anchors.bottom: parent.bottom
         anchors.right: parent.right
         anchors.rightMargin: units.gu(0.2)               
         text: "last"  
         color: "#FAFAF9"
         onClicked: {
         currentPage = Math.ceil(currentNotesNumber/maxNotesPerPage) - 1;
         loadNotes( currentPage );
         }
        }        
    }    

    Item{
        anchors.bottom:    parent.bottom
        anchors.top:    navigationBar.bottom
        anchors.left:   parent.left
        anchors.right:  parent.right
        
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
    }
    
    
    function loadNotes(page=0) {
        for (var i = notesList.children.length - 1; i >= 0; i--)
            notesList.children[i].destroy();

        var db = LocalStorage.openDatabaseSync("NotesDB", "1.0", "Notes DB", 10000);

        db.readTransaction(function(tx) {
            var res = tx.executeSql("SELECT COUNT(*) AS total FROM notes;" );
            currentNotesNumber = res.rows.item(0).total;
        });
        
        // Load notes from database
        db.readTransaction(function(tx) {
            var res = tx.executeSql("SELECT * FROM notes ORDER BY id DESC LIMIT " + maxNotesPerPage + " OFFSET " + maxNotesPerPage * page + ";" );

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
                    id: "note_" + row.id, 
                    rowid:row.id,
                    parentToast:toast
                });

                if (noteObject === null) {
                    console.log("Erreur lors de la création de la note ", row.id);
                    continue;
                }
                
                noteObject.editRequested.connect(function(noteID, text) {
                    historyPage.editNoteRequest(noteID, text);
                });
            }
        });    
    }

}
