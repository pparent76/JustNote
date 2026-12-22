import QtQuick.LocalStorage 2.0
import Lomiri.Components 1.3 as UBC
import QtQuick.Window 2.8
import Lomiri.Content 1.3
import QtQuick 2.9
import QtQuick.Controls 2.9

UBC.MainView {
    id: appWindow
    applicationName: "justnote.pparent"
    visible: true
    property bool newNoteOnCommit: true

    // --- PAGE PRINCIPALE ---
    HistoryPage {
        id: historyPage
        
        onEditNoteRequest: {
            historyEdge.contentItem.loadNote(noteID, text) 
            newNoteOnCommit = false
            historyEdge.commit()
        }
        UBC.BottomEdge {
            id: historyEdge
            height: parent.height
            preloadContent: true
            hint {
                action: UBC.Action {
                    text: "History"
                    iconName: "stock_message"
                    onTriggered: historyEdge.commit()
                }
            }
            contentComponent: NewNotePage {
                id: mainPage
                width: historyEdge.width
                height: historyEdge.height
                // Ouvrir NewNotePage au démarrage
                Component.onCompleted: {
                    Qt.callLater(function() {
                        initDb()
                        prepareNewNote()
                        historyEdge.commit()
                    })
                }
            }
            onCollapseStarted: {
                historyPage.loadNotes();
            }
            onCommitStarted: {
                if ( newNoteOnCommit )
                    historyEdge.contentItem.prepareNewNote()
                else
                    newNoteOnCommit = true
            }
            onCommitCompleted: {
                historyEdge.contentItem.focusNote()
            }            
    }
    }

}
