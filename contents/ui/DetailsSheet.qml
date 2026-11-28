import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window
import org.kde.kirigami as Kirigami

// Top-level dialog window with the full wallpaper details (Wallpaper Info action).
// Uses a real Window so it opens above the Plasma desktop containment and receives
// mouse/keyboard input (inline WallpaperItem children sit behind desktop icons).
Window {
    id: sheet

    property bool open: false
    property string detailsText: ""
    signal closeRequested()

    title: i18n("Wallpaper Details")
    visible: false
    flags: Qt.Dialog | Qt.WindowTitleHint | Qt.WindowCloseButtonHint
    modality: Qt.NonModal
    minimumWidth: 360
    minimumHeight: 220
    width: 480
    height: Math.max(240, Math.min(detailsLabel.implicitHeight + 130, 560))
    color: Kirigami.Theme.backgroundColor

    function present() {
        show();
        raise();
        requestActivate();
    }

    onOpenChanged: {
        if (open) {
            present();
        } else {
            hide();
        }
    }

    onClosing: function(close) {
        close.accepted = false;
        sheet.closeRequested();
    }

    Shortcut {
        sequence: StandardKey.Cancel
        enabled: sheet.visible
        onActivated: sheet.closeRequested()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        Kirigami.Heading {
            Layout.fillWidth: true
            level: 3
            text: i18n("Wallpaper Details")
        }

        QQC2.ScrollView {
            id: detailsScroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            QQC2.TextArea {
                id: detailsLabel
                readOnly: true
                selectByMouse: true
                selectByKeyboard: true
                wrapMode: TextEdit.Wrap
                padding: 0
                color: Kirigami.Theme.textColor
                selectionColor: Kirigami.Theme.highlightColor
                selectedTextColor: Kirigami.Theme.highlightedTextColor
                background: null
                text: sheet.detailsText || i18n("No details yet.")
                hoverEnabled: true
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QQC2.ToolTip.text: i18n("Select any text and press Ctrl+C (or right-click) to copy wallpaper details.")
            }
        }

        RowLayout {
            Layout.fillWidth: true

            Item {
                Layout.fillWidth: true
            }

            QQC2.Button {
                icon.name: "dialog-close"
                text: i18n("Close")
                onClicked: sheet.closeRequested()
                hoverEnabled: true
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QQC2.ToolTip.text: i18n("Close the Wallpaper Details window (Esc).")
            }
        }
    }
}
