// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Fluid as MD
import "../core/UiMetrics.js" as UiMetrics

/*!
    \class FabMenuButton
    \brief The toggle button of a Material Design 3 Expressive FAB menu.

    FabMenuButton renders as a floating action button while it is collapsed and
    morphs into a close button while it is expanded: the container, its corner
    radius and the icon spring to the FAB menu close-button metrics while the
    collapsed and expanded Material Symbols cross-fade.

    The collapsed metrics follow the FAB size tokens, so a collapsed
    FabMenuButton matches a FAB of the same size. Set \c text to a short,
    localized description of the action; it is used as the accessible name while
    the control renders only its icon.

    FabMenu creates a FabMenuButton automatically. Applications normally use
    FabMenu rather than instantiating this control directly.

    For more information see the
    <a href="https://m3.material.io/components/fab-menu/overview">Material Design 3 FAB menu guidelines</a>.
*/
T.ToolButton {
    id: control

    //! The supported Material 3 Expressive FAB sizes.
    enum Size {
        Default,
        Medium,
        Large
    }

    //! The size of the button while it is collapsed.
    property int size: MD.FabMenuButton.Size.Default

    /*!
        Whether the button renders as a close button.

        The specification morphs the toggle button of an expanded FAB menu into
        a close button, so this springs the container, its corner radius and the
        icon between the FAB size metrics and the close-button metrics, and
        cross-fades \c collapsedIconName into \c expandedIconName.
    */
    property bool expanded: false

    //! The background color used in normal interactive states.
    property color containerColor: control.MD.Style.primaryContainerColor

    //! The foreground color used in normal interactive states.
    property color contentColor: control.MD.Style.onPrimaryContainerColor

    //! The Material Symbol shown while the button is collapsed.
    property string collapsedIconName: MD.Symbols.add

    //! The Material Symbol shown while the button is expanded.
    property string expandedIconName: MD.Symbols.close

    //! The resolved background color after interaction states.
    readonly property color effectiveContainerColor: visualState.containerColor

    //! The resolved foreground color after interaction states.
    readonly property color effectiveContentColor: visualState.contentColor

    //! The resolved elevation after interaction states.
    readonly property real effectiveElevation: visualState.elevation

    icon.width: visualState.iconSize
    icon.height: visualState.iconSize

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset, implicitContentHeight + topPadding + bottomPadding)

    leftInset: 0
    rightInset: 0
    topInset: 0
    bottomInset: 0
    padding: 0
    spacing: 0

    hoverEnabled: true
    focusPolicy: Qt.StrongFocus

    Accessible.name: text
    Accessible.role: Accessible.Button
    Accessible.checkable: true
    Accessible.checked: expanded

    QtObject {
        id: visualState

        readonly property real collapsedContainerWidth: {
            switch (control.size) {
            case MD.FabMenuButton.Size.Default:
                return MD.Tokens.fab.containerWidth;
            case MD.FabMenuButton.Size.Medium:
                return MD.Tokens.fab.mediumContainerWidth;
            case MD.FabMenuButton.Size.Large:
                return MD.Tokens.fab.largeContainerWidth;
            }
        }
        readonly property real collapsedContainerHeight: {
            switch (control.size) {
            case MD.FabMenuButton.Size.Default:
                return MD.Tokens.fab.containerHeight;
            case MD.FabMenuButton.Size.Medium:
                return MD.Tokens.fab.mediumContainerHeight;
            case MD.FabMenuButton.Size.Large:
                return MD.Tokens.fab.largeContainerHeight;
            }
        }
        readonly property MD.shapeValue collapsedContainerShape: {
            switch (control.size) {
            case MD.FabMenuButton.Size.Default:
                return MD.Tokens.fab.containerShape;
            case MD.FabMenuButton.Size.Medium:
                return MD.Tokens.fab.mediumContainerShape;
            case MD.FabMenuButton.Size.Large:
                return MD.Tokens.fab.largeContainerShape;
            }
        }
        readonly property real collapsedIconSize: {
            switch (control.size) {
            case MD.FabMenuButton.Size.Default:
                return MD.Tokens.fab.iconSize;
            case MD.FabMenuButton.Size.Medium:
                return MD.Tokens.fab.mediumIconSize;
            case MD.FabMenuButton.Size.Large:
                return MD.Tokens.fab.largeIconSize;
            }
        }

        property real containerWidth: control.expanded ? MD.Tokens.fabMenu.closeButtonContainerWidth : visualState.collapsedContainerWidth
        property real containerHeight: control.expanded ? MD.Tokens.fabMenu.closeButtonContainerHeight : visualState.collapsedContainerHeight
        readonly property MD.shapeValue containerShape: control.expanded
                                                        ? MD.Tokens.fabMenu.closeButtonContainerShape
                                                        : visualState.collapsedContainerShape
        property real topLeftRadius: UiMetrics.resolveShapeRadius(
                                         containerShape.topLeft, containerWidth, containerHeight)
        property real topRightRadius: UiMetrics.resolveShapeRadius(
                                          containerShape.topRight, containerWidth, containerHeight)
        property real bottomLeftRadius: UiMetrics.resolveShapeRadius(
                                            containerShape.bottomLeft, containerWidth,
                                            containerHeight)
        property real bottomRightRadius: UiMetrics.resolveShapeRadius(
                                             containerShape.bottomRight, containerWidth,
                                             containerHeight)
        property real iconSize: control.expanded ? MD.Tokens.fabMenu.closeButtonIconSize : visualState.collapsedIconSize

        property color containerColor: control.containerColor
        property color contentColor: control.contentColor
        property color stateLayerColor: "transparent"

        property real elevation: control.expanded ? MD.Tokens.fabMenu.closeButtonContainerElevation : MD.Tokens.fab.containerElevation
        property real stateLayerOpacity: 0

        Behavior on containerWidth {
            NumberAnimation {
                // qmllint disable unresolved-type
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MD.Tokens.motion.animation.expressiveFastSpatial.bezierCurve
                duration: MD.Tokens.motion.animation.expressiveFastSpatial.duration
                // qmllint enable unresolved-type
            }
        }

        Behavior on containerHeight {
            NumberAnimation {
                // qmllint disable unresolved-type
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MD.Tokens.motion.animation.expressiveFastSpatial.bezierCurve
                duration: MD.Tokens.motion.animation.expressiveFastSpatial.duration
                // qmllint enable unresolved-type
            }
        }

        Behavior on topLeftRadius {
            NumberAnimation {
                // qmllint disable unresolved-type
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MD.Tokens.motion.animation.expressiveFastSpatial.bezierCurve
                duration: MD.Tokens.motion.animation.expressiveFastSpatial.duration
                // qmllint enable unresolved-type
            }
        }

        Behavior on topRightRadius {
            NumberAnimation {
                // qmllint disable unresolved-type
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MD.Tokens.motion.animation.expressiveFastSpatial.bezierCurve
                duration: MD.Tokens.motion.animation.expressiveFastSpatial.duration
                // qmllint enable unresolved-type
            }
        }

        Behavior on bottomLeftRadius {
            NumberAnimation {
                // qmllint disable unresolved-type
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MD.Tokens.motion.animation.expressiveFastSpatial.bezierCurve
                duration: MD.Tokens.motion.animation.expressiveFastSpatial.duration
                // qmllint enable unresolved-type
            }
        }

        Behavior on bottomRightRadius {
            NumberAnimation {
                // qmllint disable unresolved-type
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MD.Tokens.motion.animation.expressiveFastSpatial.bezierCurve
                duration: MD.Tokens.motion.animation.expressiveFastSpatial.duration
                // qmllint enable unresolved-type
            }
        }

        Behavior on iconSize {
            NumberAnimation {
                // qmllint disable unresolved-type
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MD.Tokens.motion.animation.expressiveFastSpatial.bezierCurve
                duration: MD.Tokens.motion.animation.expressiveFastSpatial.duration
                // qmllint enable unresolved-type
            }
        }
    }

    states: [
        State {
            name: "pressed"
            when: control.down && control.enabled

            PropertyChanges {
                visualState.elevation: control.expanded ? MD.Tokens.fabMenu.closeButtonPressedContainerElevation : MD.Tokens.fab.pressedContainerElevation
                visualState.stateLayerColor: control.effectiveContentColor
                visualState.stateLayerOpacity: MD.Tokens.fabMenu.pressedStateLayerOpacity
            }
        },
        State {
            name: "focused"
            when: control.visualFocus && control.enabled

            PropertyChanges {
                visualState.elevation: control.expanded ? MD.Tokens.fabMenu.closeButtonFocusContainerElevation : MD.Tokens.fab.focusContainerElevation
                visualState.stateLayerColor: control.effectiveContentColor
                visualState.stateLayerOpacity: MD.Tokens.fabMenu.focusStateLayerOpacity
            }
        },
        State {
            name: "hovered"
            when: control.hovered && control.enabled

            PropertyChanges {
                visualState.elevation: control.expanded ? MD.Tokens.fabMenu.closeButtonHoverContainerElevation : MD.Tokens.fab.hoverContainerElevation
                visualState.stateLayerColor: control.effectiveContentColor
                visualState.stateLayerOpacity: MD.Tokens.fabMenu.hoverStateLayerOpacity
            }
        }
    ]

    contentItem: Item {
        implicitWidth: visualState.iconSize
        implicitHeight: visualState.iconSize

        MD.Symbol {
            objectName: "fabMenuButtonCollapsedSymbol"

            anchors.centerIn: parent
            name: control.collapsedIconName
            iconWidth: visualState.iconSize
            iconHeight: visualState.iconSize
            color: control.effectiveContentColor
            opacity: control.expanded ? 0 : 1
            visible: opacity > 0

            Behavior on opacity {
                NumberAnimation {
                    duration: MD.Tokens.motion.duration.short4
                }
            }
        }

        MD.Symbol {
            objectName: "fabMenuButtonExpandedSymbol"

            anchors.centerIn: parent
            name: control.expandedIconName
            iconWidth: visualState.iconSize
            iconHeight: visualState.iconSize
            color: control.effectiveContentColor
            opacity: control.expanded ? 1 : 0
            visible: opacity > 0

            Behavior on opacity {
                NumberAnimation {
                    duration: MD.Tokens.motion.duration.short4
                }
            }
        }
    }

    background: MD.ElevationRectangle {
        implicitWidth: visualState.containerWidth
        implicitHeight: visualState.containerHeight
        topLeftRadius: visualState.topLeftRadius
        topRightRadius: visualState.topRightRadius
        bottomLeftRadius: visualState.bottomLeftRadius
        bottomRightRadius: visualState.bottomRightRadius
        color: visualState.containerColor
        elevation: visualState.elevation

        MD.Ripple {
            objectName: "fabMenuButtonRipple"

            anchors.fill: parent
            topLeftRadius: parent.topLeftRadius
            topRightRadius: parent.topRightRadius
            bottomLeftRadius: parent.bottomLeftRadius
            bottomRightRadius: parent.bottomRightRadius
            pressed: control.pressed
            pressX: control.pressX
            pressY: control.pressY
            stateOpacity: visualState.stateLayerOpacity
            color: visualState.stateLayerColor
        }
    }
}
