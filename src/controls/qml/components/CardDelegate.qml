// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick
import Fluid as MD
import "../internal" as Internal
import "../internal/CardStyle.js" as CardStyle
import Fluid.Private as P

/*! \class CardDelegate
    \brief A directly actionable Material 3 card.

    CardDelegate is based on the Qt Quick ItemDelegate template and makes the entire card one
    action. It retains the template's input and action APIs, is focusable, and responds to pointer,
    touch, Space, and Enter. Its accessibility role is Button. Use the inherited \c text,
    \c action, \c clicked, \c pressed, \c down, and focus properties. The default content uses
    \c text as its visible label and accessible name.

    Applications may replace \c contentItem with a custom composition. Preserve an appropriate
    value in the inherited \c text property: it supplies the card's accessible name even when
    custom visual content is installed. Custom content must explicitly use \c contentColor for
    its text and icons and handle its own disabled appearance. The default color adapts to the
    selected appearance and enabled state; caller overrides of \c containerColor or
    \c contentColor replace the semantic defaults in every state, including disabled.

    The \c type property selects \c Card.Filled (the default), \c Card.Elevated, or
    \c Card.Outlined. The card is content-sized, with 16 logical pixels of horizontal padding
    and zero vertical padding by default. It also preserves the 48 logical pixel minimum
    interactive target. Compose content in a Row or Column; CardDelegate has no orientation,
    size family, or internal scroller. Set \c padding to zero for full-bleed media and pad text
    separately. Use \c horizontalPadding or individual edge padding for custom horizontal spacing.
    Use \c verticalPadding or the top and bottom padding properties to add vertical content space.
    Rounded content is clipped to the background's card shape while its shadow remains outside.
    With \c background set to null, content is rendered without the card mask.

    Never nest a button or link in CardDelegate, because that creates nested actions. Use a
    non-actionable Card for independently actionable children. Drag appearance is application-owned
    and controlled through \c dragged; this property does not implement gestures. Navigation,
    swipe, drag, expansion, sorting, and collection layout also remain application behavior.
    Provide an accessible button or menu action for any drag or swipe operation.

    \par Actionable card with a custom visual layout
    \code
    import QtQuick
    import Fluid as MD

    MD.CardDelegate {
        id: card
        text: qsTr("Open trip details") // also provides the accessible name
        contentItem: MD.Label {
            text: qsTr("Trip details")
            color: card.contentColor
        }
        onClicked: openTrip()
    }
    \endcode

    \sa Card, https://m3.material.io/components/cards/accessibility,
        https://m3.material.io/components/cards/guidelines
*/
P.CardDelegateBase {
    id: control

    //! The surface appearance; Filled is the default.
    property int type: MD.Card.Filled
    //! Application-controlled drag appearance; applications own gestures.
    property bool dragged: false
    //! Effective surface color. An explicit override applies in every state.
    property color containerColor: CardStyle.containerColor(type, MD.Card.Filled,
        MD.Card.Elevated, enabled, control.MD.Style, MD.Tokens.card)
    //! Effective content color, including disabled alpha once. Overrides are final.
    property color contentColor: CardStyle.contentColor(enabled, control.MD.Style, MD.Tokens.card)

    readonly property MD.shapeValue _shape: type === MD.Card.Elevated
        ? MD.Tokens.card.elevatedContainerShape : type === MD.Card.Outlined
        ? MD.Tokens.card.outlinedContainerShape : MD.Tokens.card.filledContainerShape

    readonly property vector4d _clampedShape: CardStyle.clampShape(_shape,
        background ? background.width : 0, background ? background.height : 0)

    padding: MD.Tokens.card.leadingPadding
    verticalPadding: 0

    implicitWidth: Math.max(MD.Tokens.measurement.minimumInteractiveSize,
                           implicitBackgroundWidth + leftInset + rightInset,
                           implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(MD.Tokens.measurement.minimumInteractiveSize,
                            implicitBackgroundHeight + topInset + bottomInset,
                            implicitContentHeight + topPadding + bottomPadding)
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    checkable: false

    P.TabKeyBridge { target: control }
    P.CardPressGuard { target: control; dragged: control.dragged }

    contentItem: MD.Label {
        objectName: "cardLabel"
        text: control.text
        font: control.font
        typescale: MD.Tokens.typescale.bodyLarge
        color: control.contentColor
        horizontalAlignment: control.mirrored ? Text.AlignRight : Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
    }
    font.family: control.MD.Style.plainFontFamily
    font.pixelSize: MD.Tokens.typescale.bodyLarge.fontSize
    font.weight: MD.Tokens.typescale.bodyLarge.fontWeight
    font.letterSpacing: MD.Tokens.typescale.bodyLarge.tracking

    background: Internal.CardBackground {
        id: cardBackground
        x: control.leftInset
        y: control.topInset
        width: control.width - control.leftInset - control.rightInset
        height: control.height - control.topInset - control.bottomInset
        type: control.type
        clampedShape: control._clampedShape
        containerColor: control.containerColor
        stateLayerColor: control.MD.Style.onSurfaceColor
        outlineVariantColor: control.MD.Style.outlineVariantColor
        outlineFocusColor: control.MD.Style.onSurfaceColor
        disabledOutlineColor: control.MD.Style.outlineColor
        disabledOutlineBackgroundColor: control.MD.Style.surfaceContainerLowColor
        shadowColor: control.MD.Style.shadowColor
        focusOuterColor: control.MD.Style.secondaryColor
        focusInnerColor: control.MD.Style.onSecondaryColor
        controlEnabled: control.enabled
        actionable: true
        dragged: control.dragged
        pressed: control.pressed || control.down
        keyboardFocus: control.visualFocus
        hovered: control.hovered
        pressX: control.pressX - cardBackground.x
        pressY: control.pressY - cardBackground.y
        foregroundParent: control
        layoutPosition: Qt.point(control.leftInset, control.topInset)
    }

    Internal.CardContentMask {
        target: control.contentItem
        surface: control.background
        clampedShape: control._clampedShape
        layoutInsets: Qt.point(control.leftInset, control.topInset)
    }
}
