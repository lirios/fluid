// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Fluid as MD
import "../internal" as Internal
import "../internal/CardStyle.js" as CardStyle

/*! \class Card
    \brief A non-actionable Material 3 card container.

    Use Card for content whose child controls remain independently actionable. The card itself
    does not accept pointer or keyboard activation and has no card-level hover, pressed, focus,
    or ripple feedback. Non-actionable cards may still display an application-controlled dragged
    state through \c dragged.

    The \c type property selects \c Card.Filled (the default), \c Card.Elevated, or
    \c Card.Outlined. Content determines the implicit size. Card has 16 logical pixels of
    horizontal padding and \c verticalPadding set to zero by default; arrange content and vertical
    spacing in the caller. Set \c padding to zero for full-bleed content, and pad adjacent text
    separately. Use \c horizontalPadding or individual edge padding for custom horizontal spacing.
    Set \c verticalPadding or the top and bottom padding properties to add vertical content space.
    Rounded media is clipped to the background's card shape while the surface shadow remains
    outside the clip. With \c background set to null, content is rendered without the card mask.
    There is no orientation, size family, or internal scroller: compose a Row or Column and let
    the surrounding page handle scrolling.

    \c containerColor and \c contentColor default to semantic colors from the active attached
    Style. The defaults adapt to the selected appearance and enabled state. Setting either
    property replaces its default in every state; an explicit contentColor therefore also
    replaces the disabled default. Custom content must bind its own foregrounds to contentColor
    and choose any disabled treatment it needs. The built-in disabled treatment applies to the
    card content color once and does not fade the whole card, its shadow, or independent
    child controls. The semantic color roles and disabled composites are documented with the
    \c MD.Tokens.card metrics.

    Do not put buttons or links inside a CardDelegate; use Card when a card contains independent
    actions. Navigation, swipe or drag gestures, expansion, sorting, and collection layout belong
    to the application. If an interaction depends on drag or swipe, provide an equivalent
    accessible button or menu action.

    \par Non-actionable card with independent actions
    \code
    import QtQuick
    import Fluid as MD

    MD.Card {
        type: MD.Card.Elevated
        Column {
            MD.Label { text: qsTr("Trip details") }
            MD.Button { text: qsTr("Edit"); onClicked: editTrip() }
        }
    }
    \endcode

    \sa CardDelegate, https://m3.material.io/components/cards/accessibility,
        https://m3.material.io/components/cards/guidelines
*/
T.Pane {
    id: control

    enum Type { Filled, Elevated, Outlined }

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

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                           implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                            implicitContentHeight + topPadding + bottomPadding)
    focusPolicy: Qt.NoFocus
    hoverEnabled: false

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
        actionable: false
        dragged: control.dragged
        pressed: false
        keyboardFocus: false
        hovered: false
        pressX: 0
        pressY: 0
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
