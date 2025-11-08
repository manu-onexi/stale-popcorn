import QtQuick 2.15
import QtQuick.Controls 2.15
import StalePopcorn2Content 1.0

Rectangle {
    id: detailPage
    width: 1024
    height: 768
    color: "#f3f3ee"

    property var stackView: null

    property string movieTitle: "Movie Title"
    property string movieOverview: "Movie Overview"
    property string posterUrl: "Poster Image"
    property bool backPressed: false

    // Back button
    Button {
        id: backButton
        x: 20
        y: 20
        width: 100
        height: 40
        text: "← Back"
    }

    Connections {
        target: backButton
        function onClicked() {
            // Only allow ONE back action per page instance
            if (backPressed) {
                return
            }

            backPressed = true

            if (detailPage.StackView.view) {
                detailPage.StackView.view.pop()
            }
        }
    }

    Text {
        id: titleText
        text: movieTitle
        anchors.top: backButton.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 20
        font.pixelSize: 32
        font.bold: true
        wrapMode: Text.WordWrap
        width: parent.width - 40
        horizontalAlignment: Text.AlignHCenter
    }

    AnimatedImage {
        id: detailPoster
        width: 300
        height: 450
        anchors.top: titleText.bottom
        anchors.left: parent.left
        anchors.topMargin: 20
        anchors.leftMargin: 50
        source: posterUrl
        fillMode: Image.PreserveAspectFit

        BusyIndicator {
            anchors.centerIn: parent
            running: detailPoster.status === Image.Loading
        }
    }

    ScrollView {
        id: overviewScroll
        anchors.top: titleText.bottom
        anchors.left: detailPoster.right
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.topMargin: 20
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        anchors.bottomMargin: 20

        Text {
            id: overviewText
            text: movieOverview
            width: overviewScroll.width - 20
            wrapMode: Text.WordWrap
            font.pixelSize: 16
        }
    }

    RoundButton {
        id: watchlistButton
        x: 50
        y: 615
        width: 163
        height: 49
        text: qsTr("+add to watchlist")
    }
}
