

/*
This is a UI file (.ui.qml) that is intended to be edited in Qt Design Studio only.
It is supposed to be strictly declarative and only uses a subset of QML. If you edit
this file manually, you might introduce QML code that is not supported by Qt Design Studio.
Check out https://doc.qt.io/qtcreator/creator-quick-ui-forms.html for details on .ui.qml files.
*/
import QtQuick 2.15
import QtQuick.Controls 2.15
import StalePopcorn2Content 1.0

Rectangle {
    id: rectangle
    width: 1024
    height: 768
    color: "#f3f3ee"

    // property var stackView: null
    RoundButton {
        id: button
        width: 106
        height: 44
        text: qsTr("Search")
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -360
        anchors.horizontalCenterOffset: 199
        antialiasing: true
        checkable: true
        anchors.horizontalCenter: parent.horizontalCenter

        Connections {
            target: button
            onClicked: function () {
                animation.start()
                var resp = py_mainapp.search_movie(textField.text)
            }
        }
    }
    // Scrollable area for movie results
    ScrollView {
        id: scrollView
        anchors.top: button.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.topMargin: 20
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        anchors.bottomMargin: 20

        clip: true

        // Grid layout for movie cards
        Grid {
            id: movieGrid
            columns: 5
            spacing: 15

            Repeater {
                model: py_mainapp.movieList

                Rectangle {
                    id: movieCard
                    width: 150
                    height: 280
                    color: "#ffffff"
                    radius: 8
                    border.color: "#cccccc"
                    border.width: 1

                    property bool isClicked: false // ADD THIS

                    Column {
                        anchors.fill: parent
                        anchors.margins: 5
                        spacing: 5

                        AnimatedImage {
                            width: parent.width - 10
                            height: 200
                            source: modelData.poster_path
                            fillMode: Image.PreserveAspectFit
                        }

                        Text {
                            width: parent.width - 10
                            text: modelData.title
                            font.pixelSize: 14
                            font.bold: true
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                        }

                        Text {
                            width: parent.width - 10
                            text: modelData.release_date
                            font.pixelSize: 12
                            color: "#666666"
                        }
                    }

                    MouseArea {
                        id: cardMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                    }

                    Connections {
                        target: cardMouse
                        function onClicked() {
                            // Prevent double clicks
                            if (movieCard.isClicked) {
                                return
                            }

                            console.log("Movie card clicked, index:", index)
                            movieCard.isClicked = true
                            py_mainapp.select_movie(index)
                        }
                    }
                }
            }
        }
    }

    // Optional: Show message when no results
    Text {
        anchors.centerIn: scrollView
        text: "Search for movies to see results"
        font.pixelSize: 18
        color: "#999999"
        visible: py_mainapp.movieList.length === 0
    }

    TextField {
        id: textField
        x: 371
        y: 8
        width: 281
        height: 33
        color: "#090808"
        placeholderTextColor: "#090808"
        placeholderText: qsTr("Search movies")
    }
    Connections {
        target: textField
        function onAccepted() {
            py_mainapp.search_movie(textField.text)
        }
    }

    Connections {
        target: py_mainapp
        function onNavigateToDetail(title, overview, posterUrl) {
            console.log("Navigating to detail page...")
            if (stackView) {
                stackView.push("Screen02.ui.qml", {
                                   "movieTitle": title,
                                   "movieOverview": overview,
                                   "posterUrl": posterUrl
                               })
            } else {
                console.log("ERROR: stackView is null!")
            }
        }
    }

    states: [
        State {
            name: "clicked"
            when: button.checked
            PropertyChanges {
                target: pyLbl1
                text: qsTr(textField.text)
            }
        }
    ]
}
