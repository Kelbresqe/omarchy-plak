import QtQuick
import qs.Ui
import qs.Commons
import qs.Commons as Commons

// Footer: seek bar, transport, like/radio, volume. Bound to the MPRIS player
// via the service; account actions go to the bridge.
Column {
  id: root
  property var svc: null
  property var bar: null
  property var panel: null
  property string family: Style.font.family
  spacing: Style.space(6)

  readonly property var player: svc ? svc.player : null
  readonly property bool canSeek: player && player.canSeek && player.lengthSupported && player.length > 0
  property bool seeking: false

  function fmt(sec) {
    sec = Math.max(0, Math.floor(sec || 0))
    var m = Math.floor(sec / 60), s = sec % 60
    return m + ":" + (s < 10 ? "0" : "") + s
  }
  function tr(key, fallback) { return root.svc ? root.svc.tr(key, fallback) : fallback }

  Row {
    width: parent.width
    spacing: Style.space(8)
    Text {
      id: posText
      anchors.verticalCenter: parent.verticalCenter
      textFormat: Text.PlainText
      text: root.fmt(seek.dragging ? seek.liveValue : (root.player ? root.player.position : 0))
      color: Commons.Color.foreground; opacity: 0.6
      font.family: root.family; font.pixelSize: Style.font.caption
      width: Style.space(34)
    }
    PanelSlider {
      id: seek
      width: parent.width - posText.width - lenText.width - Style.space(16)
      anchors.verticalCenter: parent.verticalCenter
      bar: root.bar
      minimum: 0
      maximum: root.player && root.player.lengthSupported ? Math.max(1, root.player.length) : 1
      value: root.player ? root.player.position : 0
      step: 1
      enabled: root.canSeek
      onReleased: function(v) { if (root.svc) root.svc.seekTo(v) }
    }
    Text {
      id: lenText
      anchors.verticalCenter: parent.verticalCenter
      textFormat: Text.PlainText
      text: root.fmt(root.player && root.player.lengthSupported ? root.player.length : 0)
      color: Commons.Color.foreground; opacity: 0.6
      font.family: root.family; font.pixelSize: Style.font.caption
      width: Style.space(34)
      horizontalAlignment: Text.AlignRight
    }
  }

  Item {
    width: parent.width
    height: Style.space(30)

    // Left: like / dislike / radio (account actions).
    Row {
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(2)
      PanelActionButton {
        iconText: root.svc && root.svc.liked === "LIKE" ? "\u{F0513}" : "\u{F0514}"
        foreground: root.svc && root.svc.liked === "LIKE" ? Commons.Color.accent : Commons.Color.foreground
        tooltipText: root.tr("transport.like", "Like (f)")
        fontFamily: root.family
        enabled: root.svc && root.svc.ready && root.svc.video !== ""
        onClicked: root.svc.toggleLike()
      }
      PanelActionButton {
        iconText: root.svc && root.svc.liked === "DISLIKE" ? "\u{F0511}" : "\u{F0512}"
        foreground: root.svc && root.svc.liked === "DISLIKE" ? Commons.Color.urgent : Commons.Color.foreground
        tooltipText: root.tr("transport.dislike", "Dislike (d)")
        fontFamily: root.family
        enabled: root.svc && root.svc.ready && root.svc.video !== ""
        onClicked: root.svc.dislike()
      }
      PanelActionButton {
        iconText: "\u{F043B}"
        tooltipText: root.tr("transport.radio", "Start radio from this song (r)")
        fontFamily: root.family
        enabled: root.svc && root.svc.ready && root.svc.video !== ""
        onClicked: root.svc.radio(root.svc.video)
      }
      PanelActionButton {
        iconText: "\u{F0CB8}"
        tooltipText: root.tr("transport.save", "Save to playlist (b)")
        fontFamily: root.family
        enabled: root.svc && root.svc.ready && root.svc.video !== "" && root.panel !== null
        onClicked: root.panel.openSave({ videoId: root.svc.video, title: root.svc.title, artist: root.svc.artist })
      }
    }

    // Centre: transport.
    Row {
      anchors.centerIn: parent
      spacing: Style.space(6)
      PanelActionButton {
        iconText: "\u{F04AE}"
        tooltipText: root.tr("transport.previous", "Previous (,)")
        fontFamily: root.family
        enabled: root.player && root.player.canGoPrevious
        onClicked: root.svc.previous()
      }
      PanelActionButton {
        iconText: root.player && root.player.isPlaying ? "\u{F03E4}" : "\u{F040A}"
        tooltipText: root.player && root.player.isPlaying ? root.tr("transport.pause", "Pause (Space)") : root.tr("transport.play", "Play (Space)")
        fontFamily: root.family
        fontSize: Style.font.display
        size: Style.space(30)
        enabled: root.player !== null
        onClicked: root.svc.togglePlaying()
      }
      PanelActionButton {
        iconText: "\u{F04AD}"
        tooltipText: root.tr("transport.next", "Next (.)")
        fontFamily: root.family
        enabled: root.player && root.player.canGoNext
        onClicked: root.svc.next()
      }
    }

    // Right: shuffle, repeat, volume, show window.
    Row {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(6)
      PanelActionButton {
        readonly property bool on: root.svc ? root.svc.shuffleOn : false
        iconText: "\u{F049D}"
        foreground: on ? Commons.Color.accent : Commons.Color.foreground
        tooltipText: on ? root.tr("transport.shuffleOn", "Shuffle: on (m)") : root.tr("transport.shuffleOff", "Shuffle: off (m)")
        fontFamily: root.family
        visible: root.svc && root.svc.shuffleKnown
        enabled: root.svc && root.svc.shuffleSupported
        onClicked: root.svc.toggleShuffle()
      }
      PanelActionButton {
        readonly property string mode: root.svc ? root.svc.repeatMode : ""
        iconText: mode === "ONE" ? "\u{F0458}" : mode === "ALL" ? "\u{F0456}" : "\u{F0457}"
        foreground: mode === "ALL" || mode === "ONE" ? Commons.Color.accent : Commons.Color.foreground
        tooltipText: mode === "ONE" ? root.tr("transport.repeatOne", "Repeat: this song (t)")
          : mode === "ALL" ? root.tr("transport.repeatAll", "Repeat: all (t)") : root.tr("transport.repeatOff", "Repeat: off (t)")
        fontFamily: root.family
        visible: root.svc && root.svc.repeatKnown
        enabled: root.svc && root.svc.repeatSupported
        onClicked: root.svc.cycleRepeat()
      }
      Text {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: "\u{F057E}"
        color: Commons.Color.foreground; opacity: 0.6
        font.family: root.family; font.pixelSize: Style.font.icon
        visible: root.svc && root.svc.volumeKnown
      }
      PanelSlider {
        width: Style.space(70)
        anchors.verticalCenter: parent.verticalCenter
        bar: root.bar
        visible: root.svc && root.svc.volumeKnown
        enabled: root.svc && root.svc.volumeSupported
        value: root.svc && root.svc.volume >= 0 ? root.svc.volume : 0
        onMoved: function(v) { if (root.svc) root.svc.setVolume(v) }
      }
      PanelActionButton {
        iconText: root.svc && root.svc.sleepMinutesLeft > 0 ? "\u{F04B2}" : "\u{F04B2}"
        foreground: root.svc && root.svc.sleepArmed ? Commons.Color.accent : Commons.Color.foreground
        tooltipText: root.svc && root.svc.sleepAtEnd ? root.tr("transport.sleepEnd", "Sleeps at the end of this song (click to change)")
          : root.svc && root.svc.sleepMinutesLeft > 0
          ? root.svc.trn("transport.sleepIn", root.svc.sleepMinutesLeft, "Sleep in %1 min (click to change)").arg(I18n.formatNumber(root.svc.sleepMinutesLeft))
          : root.tr("transport.sleepTimer", "Sleep timer: 15 / 30 / 60 min / end of song")
        fontFamily: root.family
        onClicked: if (root.svc) root.svc.cycleSleep()
      }
      PanelActionButton {
        iconText: "\u{F03CC}"
        tooltipText: root.tr("transport.show", "Show the YouTube Music window")
        fontFamily: root.family
        onClicked: if (root.svc) root.svc.revealApp()
      }
      PanelActionButton {
        iconText: "\u{F0425}"
        tooltipText: root.tr("transport.quit", "Close YouTube Music (frees its memory; you stay signed in)")
        fontFamily: root.family
        enabled: root.svc && root.svc.ready
        onClicked: if (root.svc) root.svc.quitApp()
      }
    }
  }
}
