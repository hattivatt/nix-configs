import QtQuick
import Quickshell
import Quickshell.Io
import ".."

Item {
  id: root

  readonly property bool active: showingNotification
  property bool showingNotification: false
  property bool dnd: false

  property int maxBodyLength: 160
  property int staticDurationMs: 5000
  property int leadPauseMs: 1200
  property int tailPauseMs: 1200
  property real scrollSpeedPxPerSec: 80
  property int horizontalPadding: 12

  property real scrollDistance: 0
  property int scrollDurationMs: 0
  property int totalDurationMs: 0
  property real progress: 1
  property int presentationToken: 0

  readonly property real pillBaseY: (height - pill.height) / 2

  height: Theme.barHeight
  clip: true
  visible: active

  onDndChanged: {
    if (dnd) {
      clear()
    }
  }

  function normalizeText(value) {
    return (value || "").replace(/\s+/g, " ").trim()
  }

  function truncateText(value, maxLength) {
    if (maxLength <= 0 || value.length <= maxLength) {
      return value
    }
    return value.slice(0, maxLength - 1).trimEnd() + "…"
  }

  function stopAnimations() {
    enterAnimation.stop()
    flashAnimation.stop()
    progressAnimation.stop()
    marqueeAnimation.stop()
    hideTimer.stop()
  }

  function clear() {
    presentationToken += 1
    stopAnimations()
    showingNotification = false
    scrollDistance = 0
    scrollDurationMs = 0
    totalDurationMs = 0
    progress = 1
    summaryText.text = ""
    bodyText.text = ""
    contentRow.x = 0
    pill.opacity = 0
    flashOverlay.opacity = 0
  }

  function showNotification(summary, body) {
    if (dnd) {
      return
    }

    const cleanSummary = normalizeText(summary)
    const cleanBody = truncateText(normalizeText(body), maxBodyLength)

    if (cleanSummary === "" && cleanBody === "") {
      return
    }

    stopAnimations()

    summaryText.text = cleanSummary
    bodyText.text = cleanBody
    showingNotification = true
    contentRow.x = 0
    progress = 1

    const token = ++presentationToken
    Qt.callLater(() => startPresentation(token))
  }

  function startPresentation(token) {
    if (token !== presentationToken || !showingNotification) {
      return
    }

    const availableTextWidth = Math.max(0, width - horizontalPadding * 2)
    const overflow = contentRow.implicitWidth - availableTextWidth

    if (overflow > 0) {
      scrollDistance = overflow
      scrollDurationMs = Math.max(500, Math.round((overflow / scrollSpeedPxPerSec) * 1000))
      totalDurationMs = leadPauseMs + scrollDurationMs + tailPauseMs
      contentRow.x = 0
      marqueeAnimation.restart()
    } else {
      scrollDistance = 0
      scrollDurationMs = 0
      totalDurationMs = staticDurationMs
      contentRow.x = 0
      hideTimer.restart()
    }

    enterAnimation.restart()
    flashAnimation.restart()
    progressAnimation.restart()
  }

  IpcHandler {
    target: "notifications"

    function push(summary: string, body: string): void {
      root.showNotification(summary, body)
    }

    function clear(): void {
      root.clear()
    }
  }

  Process {
    command: ["swaync-client", "-s"]
    running: true

    stdout: SplitParser {
      onRead: data => {
        try {
          const state = JSON.parse(data)
          root.dnd = Boolean(state.dnd)
        } catch (error) {
          console.error("JSON parse error:", error)
        }
      }
    }
  }

  Timer {
    id: hideTimer
    interval: root.staticDurationMs
    onTriggered: root.clear()
  }

  ParallelAnimation {
    id: enterAnimation

    NumberAnimation {
      target: pill
      property: "y"
      from: root.pillBaseY + 14
      to: root.pillBaseY
      duration: 220
      easing.type: Easing.OutCubic
    }

    NumberAnimation {
      target: pill
      property: "opacity"
      from: 0
      to: 1
      duration: 180
      easing.type: Easing.OutCubic
    }
  }

  NumberAnimation {
    id: flashAnimation
    target: flashOverlay
    property: "opacity"
    from: 0.42
    to: 0
    duration: 350
    easing.type: Easing.OutQuad
  }

  NumberAnimation {
    id: progressAnimation
    target: root
    property: "progress"
    from: 1
    to: 0
    duration: root.totalDurationMs
    easing.type: Easing.Linear
  }

  SequentialAnimation {
    id: marqueeAnimation

    PauseAnimation {
      duration: root.leadPauseMs
    }

    NumberAnimation {
      target: contentRow
      property: "x"
      from: 0
      to: -root.scrollDistance
      duration: root.scrollDurationMs
      easing.type: Easing.Linear
    }

    PauseAnimation {
      duration: root.tailPauseMs
    }

    ScriptAction {
      script: root.clear()
    }
  }

  Rectangle {
    id: pill
    anchors.horizontalCenter: parent.horizontalCenter
    y: root.pillBaseY
    height: Theme.barHeight - 4
    width: Math.min(root.width, contentRow.implicitWidth + root.horizontalPadding * 2)
    radius: 6
    clip: true
    color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)
    border.color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.35)
    border.width: 1
    opacity: 0

    Rectangle {
      id: flashOverlay
      anchors.fill: parent
      radius: parent.radius
      color: Theme.accent
      opacity: 0
    }

    Item {
      id: textViewport
      anchors.fill: parent
      anchors.leftMargin: root.horizontalPadding
      anchors.rightMargin: root.horizontalPadding
      clip: true

      Row {
        id: contentRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Text {
          id: summaryText
          font.family: Theme.fontFamily
          font.pixelSize: Theme.fontSize
          font.bold: true
          color: Theme.accent
          visible: text !== ""
          anchors.verticalCenter: parent.verticalCenter
        }

        Text {
          font.family: Theme.fontFamily
          font.pixelSize: Theme.fontSize
          color: Theme.textDim
          text: "—"
          visible: summaryText.visible && bodyText.visible
          anchors.verticalCenter: parent.verticalCenter
        }

        Text {
          id: bodyText
          font.family: Theme.fontFamily
          font.pixelSize: Theme.fontSize
          color: Theme.text
          visible: text !== ""
          anchors.verticalCenter: parent.verticalCenter
        }
      }
    }

    Rectangle {
      id: progressBar
      anchors.left: parent.left
      anchors.bottom: parent.bottom
      height: 2
      width: parent.width * root.progress
      color: Theme.accent
    }
  }
}
