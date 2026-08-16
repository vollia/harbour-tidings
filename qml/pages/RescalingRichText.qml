import QtQuick 2.0
import Sailfish.Silica 1.0

/* Pretty fancy element for displaying rich text fitting the width.
 *
 * Images are scaled down to fit the width, or, technically speaking, the
 * rich text content is actually scaled down so the images fit, while the
 * font size is scaled up to keep the original font size.
 */
Item {
    id: root

    property bool debug: false
    property bool active: true
    property string text
    property color color
    property real fontSize: Theme.fontSizeSmall
    property bool showSource: false

    property real scaling: 1

    property string _style: "<style>" +
                            "a:link { color:" + Theme.highlightColor + "; }" +
                            "</style>"

    signal linkActivated(string link)

    height: contentLabel.height * scaling
    clip: true

    function recalc() {
        if (!active || root.width <= 0)
            return;

        layoutLabel.width = root.width;
        layoutLabel.text = "<style>* { font-size: 1px; }</style>" + root.text;

        var pWidth = layoutLabel.paintedWidth;
        if (pWidth > 0) {
            scaling = Math.min(1, root.width / pWidth);
        } else {
            scaling = 1;
        }

        contentLabel.width = root.width / scaling;
        contentLabel.font.pixelSize = root.fontSize / scaling;
        contentLabel.scale = scaling;
        contentLabel.text = _style + root.text;

        if (debug) {
            console.log("RescalingRichText recalc height: " + root.height + " scaling: " + scaling);
        }
    }

    onWidthChanged: recalc()
    onTextChanged: recalc()
    onActiveChanged: recalc()
    onFontSizeChanged: recalc()
    onShowSourceChanged: recalc()

    Component.onCompleted: recalc()

    Label {
        id: layoutLabel

        visible: false
        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        textFormat: root.showSource ? Text.PlainText : Text.RichText

        onPaintedWidthChanged: {
            if (paintedWidth > 0 && root.active && root.width > 0) {
                var newScaling = Math.min(1, root.width / paintedWidth);
                if (newScaling !== root.scaling) {
                    root.scaling = newScaling;
                    contentLabel.width = root.width / root.scaling;
                    contentLabel.font.pixelSize = root.fontSize / root.scaling;
                    contentLabel.scale = root.scaling;
                }
            }
        }
    }

    Label {
        id: contentLabel

        scale: root.scaling
        transformOrigin: Item.TopLeft
        color: root.color
        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        textFormat: root.showSource ? Text.PlainText : Text.RichText
        smooth: true

        onLinkActivated: {
            root.linkActivated(link);
        }
    }
}
