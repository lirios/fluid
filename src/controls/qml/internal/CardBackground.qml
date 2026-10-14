// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick
import Fluid as MD
import "CardStyle.js" as CardStyle

Item {
    id: root
    objectName: "cardBackground"

    required property int type
    required property vector4d clampedShape
    required property color containerColor
    required property color stateLayerColor
    required property color outlineVariantColor
    required property color outlineFocusColor
    required property color disabledOutlineColor
    required property color disabledOutlineBackgroundColor
    required property color shadowColor
    required property color focusOuterColor
    required property color focusInnerColor
    required property bool controlEnabled
    required property bool actionable
    required property bool dragged
    required property bool pressed
    required property bool keyboardFocus
    required property bool hovered
    required property real pressX
    required property real pressY
    required property Item foregroundParent
    required property point layoutPosition

    readonly property string stateName: !controlEnabled ? "disabled" : dragged ? "dragged"
        : actionable && pressed ? "pressed" : actionable && keyboardFocus ? "focus"
        : actionable && hovered ? "hover" : "rest"
    function elevationFor(rest, disabled, dragged, pressed, focused, hovered) {
        switch (root.stateName) {
        case "disabled": return disabled;
        case "dragged": return dragged;
        case "pressed": return pressed;
        case "focus": return focused;
        case "hover": return hovered;
        default: return rest;
        }
    }

    readonly property real elevation: type === MD.Card.Elevated
        ? elevationFor(MD.Tokens.card.elevatedContainerElevation,
                       MD.Tokens.card.elevatedDisabledContainerElevation,
                       MD.Tokens.card.elevatedDraggedContainerElevation,
                       MD.Tokens.card.elevatedPressedContainerElevation,
                       MD.Tokens.card.elevatedFocusContainerElevation,
                       MD.Tokens.card.elevatedHoverContainerElevation)
        : type === MD.Card.Outlined
        ? elevationFor(MD.Tokens.card.outlinedContainerElevation,
                       MD.Tokens.card.outlinedDisabledContainerElevation,
                       MD.Tokens.card.outlinedDraggedContainerElevation,
                       MD.Tokens.card.outlinedPressedContainerElevation,
                       MD.Tokens.card.outlinedFocusContainerElevation,
                       MD.Tokens.card.outlinedHoverContainerElevation)
        : elevationFor(MD.Tokens.card.filledContainerElevation,
                       MD.Tokens.card.filledDisabledContainerElevation,
                       MD.Tokens.card.filledDraggedContainerElevation,
                       MD.Tokens.card.filledPressedContainerElevation,
                       MD.Tokens.card.filledFocusContainerElevation,
                       MD.Tokens.card.filledHoverContainerElevation)
    readonly property real _dragOpacity: type === MD.Card.Elevated
        ? MD.Tokens.card.elevatedDraggedStateLayerOpacity : type === MD.Card.Outlined
        ? MD.Tokens.card.outlinedDraggedStateLayerOpacity : MD.Tokens.card.filledDraggedStateLayerOpacity
    readonly property real _pressOpacity: type === MD.Card.Elevated
        ? MD.Tokens.card.elevatedPressedStateLayerOpacity : type === MD.Card.Outlined
        ? MD.Tokens.card.outlinedPressedStateLayerOpacity : MD.Tokens.card.filledPressedStateLayerOpacity
    readonly property real _hoverOpacity: type === MD.Card.Elevated
        ? MD.Tokens.card.elevatedHoverStateLayerOpacity : type === MD.Card.Outlined
        ? MD.Tokens.card.outlinedHoverStateLayerOpacity : MD.Tokens.card.filledHoverStateLayerOpacity
    // Focus uses the inset ring rather than the opacity-only focus layer.
    readonly property real stateOpacity: stateName === "dragged" ? _dragOpacity
        : stateName === "pressed" ? _pressOpacity : stateName === "hover" ? _hoverOpacity : 0
    readonly property real outlineWidth: type === MD.Card.Outlined
        ? MD.Tokens.card.outlinedOutlineWidth : 0
    readonly property color outlineColor: !controlEnabled
        ? CardStyle.composite(disabledOutlineColor, MD.Tokens.card.outlinedDisabledOutlineOpacity,
                              disabledOutlineBackgroundColor)
        : stateName === "focus" ? outlineFocusColor : outlineVariantColor

    MD.ElevationRectangle {
        id: surface
        objectName: "cardSurface"
        anchors.fill: parent
        color: root.containerColor
        border.width: 0
        elevation: root.elevation
        elevationItem.color: root.shadowColor
        topLeftRadius: root.clampedShape.w
        topRightRadius: root.clampedShape.y
        bottomLeftRadius: root.clampedShape.z
        bottomRightRadius: root.clampedShape.x
    }

    // This sibling sits above opaque media; its inputs remain explicit.
    Item {
        id: foreground
        objectName: "cardForeground"
        parent: root.foregroundParent
        x: root.layoutPosition.x
        y: root.layoutPosition.y
        width: root.width
        height: root.height
        visible: root.visible
        z: 1

        MD.Ripple {
            objectName: "cardStateLayer"
            anchors.fill: parent
            color: root.stateLayerColor
            stateOpacity: root.stateOpacity
            pressOpacity: root._pressOpacity
            pressed: root.controlEnabled && root.actionable && !root.dragged && root.pressed
            pressX: root.pressX
            pressY: root.pressY
            topLeftRadius: root.clampedShape.w
            topRightRadius: root.clampedShape.y
            bottomLeftRadius: root.clampedShape.z
            bottomRightRadius: root.clampedShape.x
            // Hide any release tail when action feedback becomes unavailable.
            visible: root.controlEnabled
        }

        Rectangle {
            objectName: "cardOutline"
            anchors.fill: parent
            color: "transparent"
            border.width: root.outlineWidth
            border.color: root.outlineColor
            topLeftRadius: root.clampedShape.w
            topRightRadius: root.clampedShape.y
            bottomLeftRadius: root.clampedShape.z
            bottomRightRadius: root.clampedShape.x
        }

        Item {
            objectName: "cardFocusIndicator"
            anchors.fill: parent
            visible: root.controlEnabled && root.actionable && root.keyboardFocus

            // AndroidX material3-ripple Border.kt centers paths at inset + half
            // stroke. Rectangle borders are inside its bounds: place bounds at
            // inset, retaining radius - inset. Inner is drawn before outer.
            Rectangle {
                objectName: "cardFocusInnerStroke"
                anchors.fill: parent
                anchors.margins: MD.Tokens.state.insetFocusIndicatorInnerStrokeInset
                color: "transparent"
                border.color: root.focusInnerColor
                border.width: MD.Tokens.state.insetFocusIndicatorInnerStrokeWidth
                topLeftRadius: Math.max(0, root.clampedShape.w - anchors.margins)
                topRightRadius: Math.max(0, root.clampedShape.y - anchors.margins)
                bottomLeftRadius: Math.max(0, root.clampedShape.z - anchors.margins)
                bottomRightRadius: Math.max(0, root.clampedShape.x - anchors.margins)
            }
            Rectangle {
                objectName: "cardFocusOuterStroke"
                anchors.fill: parent
                anchors.margins: MD.Tokens.state.insetFocusIndicatorOuterStrokeInset
                color: "transparent"
                border.color: root.focusOuterColor
                border.width: MD.Tokens.state.insetFocusIndicatorOuterStrokeWidth
                topLeftRadius: Math.max(0, root.clampedShape.w - anchors.margins)
                topRightRadius: Math.max(0, root.clampedShape.y - anchors.margins)
                bottomLeftRadius: Math.max(0, root.clampedShape.z - anchors.margins)
                bottomRightRadius: Math.max(0, root.clampedShape.x - anchors.margins)
            }
        }
    }
}
