import QtQuick
import Quickshell.Io
import qs.Commons as Commons
import qs.Ui

// The bar form of:
//   while true; do
//     printf "\r%s" "$(sensors macsmc_battery-isa-0000 | grep power1 | awk '{print $2" W"}')"
//     sleep 5
//   done
BarWidget {
  id: root
  moduleName: "AppleSilicon-watts"

  // Last good reading, e.g. "-4.75 W"; empty until the first sample lands.
  property string powerText: ""

  // hwmon chip name as `sensors` prints it in its heading. Restricted to the
  // characters chip names use so it can never be read as an option, and passed
  // as a single argv entry rather than through a shell.
  readonly property string chip: {
    var value = String(setting("chip", "macsmc_battery-isa-0000")).trim()
    return /^[A-Za-z0-9][A-Za-z0-9._:-]*$/.test(value) ? value : "macsmc_battery-isa-0000"
  }

  readonly property int intervalSec: {
    var n = Math.floor(Number(setting("intervalSec", 5)))
    if (!isFinite(n)) return 5
    return Math.max(1, Math.min(300, n))
  }

  // Pulls the value from the first powerN line: "power1:  -4.75 W" -> "-4.75".
  // power1 wins if a chip exposes several rails; otherwise the first one is used.
  function readPower(output) {
    var lines = String(output || "").split("\n")
    var fallback = ""
    for (var i = 0; i < lines.length; i++) {
      var match = /^\s*(power[0-9]+):\s*([+-]?[0-9]+(?:[.,][0-9]+)?)\s*W\b/.exec(lines[i])
      if (!match) continue
      if (match[1] === "power1") return match[2]
      if (fallback === "") fallback = match[2]
    }
    return fallback
  }

  visible: !vertical && powerText !== ""
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  function refresh() {
    if (probe.running) return
    probe.running = true
  }

  Timer {
    interval: root.intervalSec * 1000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  Process {
    id: probe
    command: ["sensors", root.chip]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var value = root.readPower(text)
        // Keep the last good reading through a transient sensors failure.
        if (value !== "") root.powerText = value + " W"
      }
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.powerText
    tooltipText: strings.t("tooltip")
    // Text to read, like the clock: a click refreshes rather than shrinks it.
    pressFeedbackButtons: Qt.NoButton
    onPressed: root.refresh()
  }
}
