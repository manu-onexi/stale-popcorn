

/*
This is a UI file (.ui.qml) that is intended to be edited in Qt Design Studio only.
It is supposed to be strictly declarative and only uses a subset of QML. If you edit
this file manually, you might introduce QML code that is not supported by Qt Design Studio.
Check out https://doc.qt.io/qtcreator/creator-quick-ui-forms.html for details on .ui.qml files.
*/
import QtQuick 2.15
import QtQuick.Controls 2.15

Rectangle {
    id: movieCard
    width: 150
    height: 280
    color: "#ffffff"
    radius: 8
    border.color: "#cccccc"
    border.width: 1

    property string movieTitle: "Movie Title"
    property string releaseDate: "2024"
    property string posterUrl: ""
    property int movieIndex: 0

    Column {
        anchors.fill: parent
        anchors.margins: 5
        spacing: 5

        AnimatedImage {
            id: poster
            width: parent.width - 10
            height: 200
            source: posterUrl
            fillMode: Image.PreserveAspectFit

            Rectangle {
                anchors.fill: parent
                color: "#cccccc"
                visible: poster.status === Image.Null
                         || poster.status === Image.Error

                Text {
                    anchors.centerIn: parent
                    text: "No Poster"
                    color: "#666666"
                }
            }

            BusyIndicator {
                anchors.centerIn: parent
                running: poster.status === Image.Loading
            }
        }

        Text {
            width: parent.width - 10
            text: movieTitle
            font.pixelSize: 14
            font.bold: true
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }

        Text {
            width: parent.width - 10
            text: releaseDate
            font.pixelSize: 12
            color: "#666666"
        }
    }

    MouseArea {
        id: cardMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
    }

    Connections {
        target: cardMouseArea
        function onClicked() {
            py_mainapp.select_movie(movieIndex)
        }
    }

    // Hover effect
    scale: cardMouseArea.containsMouse ? 1.05 : 1.0
    Behavior on scale {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutQuad
        }
    }
}
