import QtQuick
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BorderSurface {
  id: root

  property var windows: []
  property url appIcon
  property string appName: ""
  property real maxWidth: Style.space(550)
  readonly property alias hovering: pointer.hovered
  signal chosen(var window)

  readonly property int tileWidth: Math.min(Style.space(132), Math.max(1, maxWidth - 2 * padding))
  readonly property int tileHeight: Style.space(99)
  padding: Style.space(7)
  width: Math.min(maxWidth, windows.length * tileWidth + Math.max(0, windows.length - 1) * previews.spacing + contentLeftInset + contentRightInset)
  height: tileHeight + contentTopInset + contentBottomInset
  radius: Style.cornerRadius
  color: Commons.Color.popups.background
  borderSpec: Border.surfaceSpec("popups", "border", Commons.Color.popups.border, Style.normalBorderWidth)
  opacity: visible ? 1 : 0

  Behavior on opacity { NumberAnimation { duration: Style.duration(150); easing.type: Easing.OutCubic } }

  HoverHandler { id: pointer }

  ListView {
    id: previews
    x: root.contentLeftInset
    y: root.contentTopInset
    width: Math.max(0, root.width - root.contentLeftInset - root.contentRightInset)
    height: root.tileHeight
    orientation: ListView.Horizontal
    spacing: Style.space(5)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentWidth > width
    model: root.visible ? root.windows : []
    onModelChanged: if (contentX !== 0 && count > 0) positionViewAtBeginning()

    WheelHandler {
      enabled: previews.interactive
      onWheel: function(event) {
        const delta = event.pixelDelta.x || event.pixelDelta.y || (event.angleDelta.x || event.angleDelta.y) / 2
        previews.contentX = Math.max(0, Math.min(previews.contentWidth - previews.width, previews.contentX - delta))
      }
    }

    delegate: Item {
      id: tile
      required property var modelData

      width: root.tileWidth
      height: root.tileHeight

      readonly property string title: tile.modelData.toplevel?.title || root.appName

      Rectangle {
        anchors.fill: parent
        radius: Style.space(7)
        color: button.containsMouse
          ? Style.hoverFillFor(Commons.Color.popups.text, Commons.Color.accent, Commons.Color.urgent)
          : "transparent"
        Behavior on color { ColorAnimation { duration: Style.duration(100) } }
      }

      Rectangle {
        id: thumbnail
        width: parent.width - Style.space(8)
        height: Style.space(72)
        anchors.horizontalCenter: parent.horizontalCenter
        y: Style.space(4)
        clip: true
        radius: Style.space(5)
        color: Qt.rgba(Commons.Color.popups.text.r, Commons.Color.popups.text.g, Commons.Color.popups.text.b, 0.09)

        Image {
          anchors.centerIn: parent
          width: Style.space(30)
          height: width
          source: root.appIcon
          sourceSize: Qt.size(width * 2, height * 2)
          fillMode: Image.PreserveAspectFit
          visible: !capture.hasContent
        }

        ScreencopyView {
          id: capture
          captureSource: tile.modelData.toplevel ?? null
          live: false
          constraintSize: Qt.size(thumbnail.width, thumbnail.height)
          anchors.centerIn: parent
          visible: hasContent
        }
      }

      Text {
        anchors.top: thumbnail.bottom
        anchors.topMargin: Style.space(4)
        anchors.horizontalCenter: parent.horizontalCenter
        width: thumbnail.width
        text: tile.title
        textFormat: Text.PlainText
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }

      MouseArea {
        id: button
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.chosen(tile.modelData)
      }

      Accessible.role: Accessible.Button
      Accessible.name: tile.title
      Accessible.onPressAction: root.chosen(tile.modelData)
    }
  }
}
