import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons

PanelWindow {
  id: root

  property var sourceWindow: null
  property var minimizeAction: null
  property rect fromRect
  property point destination
  property real progress: 0
  property bool animating: false

  visible: !!sourceWindow
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "estilo-mac-dock-motion"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region {}

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  function play(toplevel, frame, target, action) {
    if (!toplevel || !screen || Style.reduceMotion || frame.width < 1 || frame.height < 1) return false
    if (sourceWindow === toplevel) return true
    if (sourceWindow) return false

    fromRect = frame
    destination = target
    progress = 0
    minimizeAction = action
    sourceWindow = toplevel
    captureTimeout.restart()
    return true
  }

  function finishCapture(animate) {
    const action = minimizeAction
    if (!action) return
    minimizeAction = null
    captureTimeout.stop()

    if (animate) {
      animating = true
      motion.start()
      action()
    } else {
      sourceWindow = null
      action()
    }
  }

  Timer {
    id: captureTimeout
    interval: 130
    onTriggered: root.finishCapture(false)
  }

  ScreencopyView {
    id: snapshot
    captureSource: root.sourceWindow
    live: false
    constraintSize: Qt.size(root.fromRect.width, root.fromRect.height)
    x: root.fromRect.x + (root.destination.x - width / 2 - root.fromRect.x) * root.progress
    y: root.fromRect.y + (root.destination.y - height / 2 - root.fromRect.y) * root.progress
    width: Math.max(1, root.fromRect.width * (1 - 0.86 * root.progress))
    height: Math.max(1, root.fromRect.height * (1 - 0.86 * root.progress))
    opacity: root.animating ? Math.min(1, (1 - root.progress) * 2.1) : 0
    onHasContentChanged: if (hasContent) root.finishCapture(true)
    onStopped: root.finishCapture(false)
  }

  NumberAnimation {
    id: motion
    target: root
    property: "progress"
    from: 0
    to: 1
    duration: Style.duration(300)
    easing.type: Easing.InOutCubic
    onFinished: {
      root.animating = false
      root.sourceWindow = null
    }
  }
}
