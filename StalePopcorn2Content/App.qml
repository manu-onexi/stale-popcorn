import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import StalePopcorn2Content

Window {
    id: mainWindow
    width: 1024
    height: 768
    visible: true
    title: "StalePopcorn2"
    
    property bool isNavigating: false
    
    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: "Screen01.ui.qml"
        
        onDepthChanged: {
            console.log("StackView depth changed to:", depth)
            isNavigating = false
        }
        onCurrentItemChanged: {
            if (currentItem && currentItem.hasOwnProperty("stackView")) {
                currentItem.stackView = stackView
            }
        }

    }
    
    Connections {
        target: py_mainapp
        function onNavigateToDetail(title, overview, posterUrl) {
            console.log("onNavigateToDetail called. Current depth:", stackView.depth)
            
            if (isNavigating) {
                console.log("Already navigating, ignoring")
                return
            }
            
            if (stackView.depth === 1) {
                console.log("Pushing Screen02")
                isNavigating = true
                stackView.push("Screen02.ui.qml", {
                    "movieTitle": title,
                    "movieOverview": overview,
                    "posterUrl": posterUrl
                })
            }
        }
    }
}
