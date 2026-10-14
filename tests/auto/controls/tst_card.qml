// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import QtTest
import Fluid as MD

TestCase {
    id: testCase
    name: "CardTests"
    width: 1000
    height: 800
    visible: true
    when: windowShown

    Component { id: passiveComponent; MD.Card { x: 100; y: 100 } }
    Component { id: delegateComponent; MD.CardDelegate { x: 100; y: 100; text: "Open card" } }
    Component { id: spyComponent; SignalSpy {} }
    Component { id: actionComponent; MD.Action { text: "Open document" } }
    Component { id: sizedContent; Item { implicitWidth: 73; implicitHeight: 29 } }
    Component { id: sizedBackground; Item { implicitWidth: 151; implicitHeight: 83 } }
    Component { id: mediaContent; Rectangle { implicitWidth: 180; implicitHeight: 120; color: "red" } }
    Component {
        id: layeredContent
        Rectangle {
            implicitWidth: 180; implicitHeight: 120; color: "red"
            property bool customLayerEnabled: false
            property Component customLayerEffect: Component { ShaderEffect { property var source } }
            layer.enabled: customLayerEnabled
            layer.effect: customLayerEffect
        }
    }
    Component {
        id: passiveActions
        MD.Card {
            property alias first: first
            property alias second: second
            x: 100; y: 100
            Row {
                MD.Button { id: first; text: "Read" }
                MD.Button { id: second; text: "Save" }
            }
        }
    }
    Component {
        id: navigationComponent
        Item {
            width: testCase.width; height: testCase.height
            property alias before: before
            property alias passive: passive
            property alias childAction: childAction
            property alias actionable: actionable
            property alias disabled: disabled
            property alias after: after
            MD.Button { id: before; text: "Before"; x: 20; y: 20 }
            MD.Card {
                id: passive; x: 100; y: 100
                MD.Button { id: childAction; text: "Child action" }
            }
            MD.CardDelegate { id: actionable; text: "Card action"; x: 350; y: 100 }
            MD.CardDelegate { id: disabled; text: "Disabled"; enabled: false; x: 500; y: 100 }
            MD.Button { id: after; text: "After"; x: 700; y: 20 }
        }
    }
    Component {
        id: flickableComponent
        Flickable {
            width: 320; height: 280; x: 100; y: 100
            contentWidth: width; contentHeight: 1200
            property alias card: card
            MD.CardDelegate { id: card; width: 300; height: 200; text: "Open card" }
        }
    }
    Component {
        id: themeComponent
        Item {
            width: testCase.width; height: testCase.height
            property alias card: card
            MD.Style.theme: MD.Style.Dark
            MD.CardDelegate { id: card; x: 100; y: 100; text: "Themed card" }
        }
    }
    Component {
        id: compositionComponent
        MD.Card {
            id: card
            property bool horizontal: false
            property alias label: label
            x: 100; y: 100
            contentItem: GridLayout {
                columns: card.horizontal ? 2 : 1
                Rectangle { implicitWidth: 40; implicitHeight: 40; color: "blue" }
                MD.Label { id: label; text: "Description"; color: card.contentColor }
            }
        }
    }
    Component {
        id: gpuHostComponent
        Rectangle { width: 300; height: 240; color: "white" }
    }
    Component {
        id: gpuComponent
        Rectangle {
            width: 300; height: 240; color: "white"
            property alias card: card
            MD.CardDelegate {
                id: card
                x: 60; y: 60; width: 180; height: 120; padding: 0
                type: MD.Card.Elevated
                containerColor: "white"
                contentItem: Rectangle { color: "red" }
            }
        }
    }

    function init() {
        mouseMove(testCase, 1, 1);
    }
    function makeCard(actionable, properties) {
        const card = createTemporaryObject(actionable ? delegateComponent : passiveComponent,
                                           testCase, properties || {});
        verify(card);
        wait(0);
        return card;
    }
    function spyFor(target, signal) {
        const spy = createTemporaryObject(spyComponent, testCase, {target: target, signalName: signal});
        verify(spy.valid);
        return spy;
    }
    function background(card) {
        const result = findChild(card, "cardBackground");
        verify(result);
        return result;
    }
    function composite(foreground, opacity, backgroundColor) {
        return Qt.rgba(foreground.r * opacity + backgroundColor.r * (1 - opacity),
                       foreground.g * opacity + backgroundColor.g * (1 - opacity),
                       foreground.b * opacity + backgroundColor.b * (1 - opacity), 1);
    }
    function compareColor(actual, expected, message) {
        fuzzyCompare(actual.r, expected.r, 0.005, message + " red");
        fuzzyCompare(actual.g, expected.g, 0.005, message + " green");
        fuzzyCompare(actual.b, expected.b, 0.005, message + " blue");
        fuzzyCompare(actual.a, expected.a, 0.005, message + " alpha");
    }
    function imagePixel(item, x, y) {
        const image = grabImage(item);
        return image.pixel(Math.floor(x * image.width / item.width),
                           Math.floor(y * image.height / item.height));
    }
    function imagePixelMatches(item, x, y, expected) {
        const actual = imagePixel(item, x, y);
        return Math.abs(actual.r - expected.r) < 0.005
            && Math.abs(actual.g - expected.g) < 0.005
            && Math.abs(actual.b - expected.b) < 0.005
            && Math.abs(actual.a - expected.a) < 0.005;
    }
    function makeGpuCard(actionable, host) {
        const card = createTemporaryObject(actionable ? delegateComponent : passiveComponent,
                                           host, {x: 60, y: 60, width: 180, height: 120,
                                                  padding: 0, type: MD.Card.Outlined});
        verify(card);
        card.contentItem = createTemporaryObject(mediaContent, card);
        verify(card.contentItem);
        return card;
    }
    function types() {
        return [{tag: "filled", type: MD.Card.Filled, elevation: [0, 0, 1, 0, 0, 6]},
                {tag: "elevated", type: MD.Card.Elevated, elevation: [1, 1, 3, 1, 1, 8]},
                {tag: "outlined", type: MD.Card.Outlined, elevation: [0, 0, 1, 0, 0, 6]}];
    }
    function driveState(card, state) {
        if (state === "hover")
            mouseMove(card, card.width / 2, card.height / 2);
        if (state === "focus")
            card.forceActiveFocus(Qt.TabFocusReason);
        if (state === "pressed")
            card.down = true;
        if (state === "dragged")
            card.dragged = true;
        if (state === "disabled")
            card.enabled = false;
    }

    function test_defaultsAndTemplateContracts() {
        const passive = makeCard(false);
        const actionable = makeCard(true);
        verify(passive instanceof T.Pane);
        verify(actionable instanceof T.ItemDelegate);
        for (const card of [passive, actionable]) {
            compare(card.type, MD.Card.Filled);
            compare(card.dragged, false);
            compare(card.leftPadding, 16);
            compare(card.rightPadding, 16);
            compare(card.topPadding, 0);
            compare(card.bottomPadding, 0);
            compare(card.leftPadding, MD.Tokens.card.leadingPadding);
            compare(card.rightPadding, MD.Tokens.card.trailingPadding);
            compareColor(card.containerColor, card.MD.Style.surfaceContainerHighestColor, "container");
            compareColor(card.contentColor, card.MD.Style.onSurfaceColor, "content");
        }
        compare(passive.focusPolicy, Qt.NoFocus);
        compare(actionable.focusPolicy, Qt.StrongFocus);
        verify(!actionable.checkable);
        verify(actionable.implicitWidth >= 48 && actionable.implicitHeight >= 48);
    }

    function test_variantStateTable_data() {
        const rows = [];
        const states = ["rest", "disabled", "hover", "focus", "pressed", "dragged"];
        for (const variant of types()) {
            for (const theme of [MD.Style.Light, MD.Style.Dark]) {
                for (let index = 0; index < states.length; ++index)
                    rows.push({tag: "actionable-" + variant.tag + "-" + theme + "-" + states[index],
                               type: variant.type, theme: theme, state: states[index],
                               elevation: variant.elevation[index], actionable: true});
                for (const index of [0, 1, 5])
                    rows.push({tag: "passive-" + variant.tag + "-" + theme + "-" + states[index],
                               type: variant.type, theme: theme, state: states[index],
                               elevation: variant.elevation[index], actionable: false});
            }
        }
        return rows;
    }
    function test_variantStateTable(data) {
        const card = makeCard(data.actionable, {type: data.type, width: 200, height: 100});
        card.MD.Style.theme = data.theme;
        driveState(card, data.state);
        const visual = background(card);
        const style = card.MD.Style;
        tryCompare(visual, "stateName", data.state);
        tryCompare(visual, "elevation", data.elevation);
        const opacity = {rest: 0, disabled: 0, hover: 0.08, focus: 0, pressed: 0.10, dragged: 0.16};
        tryCompare(visual, "stateOpacity", opacity[data.state]);
        let container = data.type === MD.Card.Filled ? style.surfaceContainerHighestColor
                      : data.type === MD.Card.Elevated ? style.surfaceContainerLowColor : style.surfaceColor;
        if (data.state === "disabled") {
            if (data.type === MD.Card.Filled)
                container = composite(style.surfaceVariantColor, 0.38, style.surfaceContainerHighestColor);
            else if (data.type === MD.Card.Elevated)
                container = style.surfaceColor;
        }
        tryVerify(() => Math.abs(card.containerColor.r - container.r) < 0.005);
        compareColor(card.containerColor, container, "specified container without tonal overlay");
        compareColor(visual.containerColor, card.containerColor, "resolved surface");
        const content = style.onSurfaceColor;
        compareColor(card.contentColor, Qt.rgba(content.r, content.g, content.b,
                                               data.state === "disabled" ? 0.38 : content.a), "content");
        compare(card.contentItem.opacity, 1);
        if (data.actionable)
            compareColor(card.contentItem.color, card.contentColor, "default label applies alpha once");
        compare(visual.outlineWidth, data.type === MD.Card.Outlined ? 1 : 0);
        if (data.type === MD.Card.Outlined) {
            const outline = data.state === "disabled"
                          ? composite(style.outlineColor, 0.12, style.surfaceContainerLowColor)
                          : data.state === "focus" ? style.onSurfaceColor : style.outlineVariantColor;
            tryVerify(() => Math.abs(visual.outlineColor.r - outline.r) < 0.005);
            compareColor(visual.outlineColor, outline, "outlined border");
        }
        const surface = findChild(card, "cardSurface");
        const outline = findChild(card, "cardOutline");
        verify(surface && outline);
        compare(surface.border.width, 0);
        compare(outline.border.width, visual.outlineWidth);
        compareColor(outline.border.color, visual.outlineColor, "foreground outline");
        compare(outline.parent, findChild(card, "cardForeground"));
        for (const property of ["topLeftRadius", "topRightRadius", "bottomLeftRadius", "bottomRightRadius"]) {
            compare(surface[property], 12);
            compare(outline[property], surface[property]);
        }
        const ripple = findChild(card, "cardStateLayer");
        verify(ripple);
        compare(ripple.color, style.onSurfaceColor);
        compare(ripple.pressOpacity, 0.10);
        const focus = findChild(card, "cardFocusIndicator");
        verify(focus);
        compare(focus.visible, data.state === "focus");
    }

    function test_passiveDoesNotIndicatePointerOrFocus_data() { return types(); }
    function test_passiveDoesNotIndicatePointerOrFocus(data) {
        const card = makeCard(false, {type: data.type, width: 200, height: 100});
        const visual = background(card);
        mouseMove(card, 50, 50);
        tryCompare(visual, "stateName", "rest");
        mousePress(card, 50, 50);
        compare(visual.stateOpacity, 0);
        compare(visual.elevation, data.elevation[0]);
        verify(!findChild(card, "cardFocusIndicator").visible);
        verify(!findChild(card, "cardStateLayer").pressed);
        mouseRelease(card, 50, 50);
        verify(!card.activeFocus);
        card.dragged = true;
        tryCompare(visual, "elevation", data.elevation[5]);
        compare(visual.stateOpacity, 0.16);
        card.enabled = false;
        tryCompare(visual, "elevation", data.elevation[1]);
        compare(card.opacity, 1);
        compare(card.contentItem.opacity, 1);
    }

    function test_statePrecedenceAndPersistentFocusRing_data() { return types(); }
    function test_statePrecedenceAndPersistentFocusRing(data) {
        const card = makeCard(true, {type: data.type, width: 200, height: 100});
        const visual = background(card);
        const ring = findChild(card, "cardFocusIndicator");
        card.forceActiveFocus(Qt.TabFocusReason);
        tryCompare(visual, "stateName", "focus");
        mouseMove(card, 50, 50);
        tryCompare(visual, "stateName", "focus");
        verify(ring.visible);
        card.down = true;
        tryCompare(visual, "stateName", "pressed");
        compare(visual.stateOpacity, 0.10);
        verify(ring.visible);
        card.dragged = true;
        tryCompare(visual, "stateName", "dragged");
        compare(visual.stateOpacity, 0.16);
        verify(ring.visible);
        if (data.type === MD.Card.Outlined)
            compare(visual.outlineColor, card.MD.Style.outlineVariantColor);
        card.enabled = false;
        tryCompare(visual, "stateName", "disabled");
        compare(visual.stateOpacity, 0);
        verify(!ring.visible);
        card.enabled = true;
        card.down = false;
        tryCompare(visual, "stateName", "dragged");
        card.dragged = false;
        // Re-establish keyboard focus if the template cleared it while disabled.
        testCase.forceActiveFocus(Qt.TabFocusReason);
        card.forceActiveFocus(Qt.TabFocusReason);
        tryCompare(visual, "stateName", "focus");
    }

    function test_focusRingStrokePlacementAndDrawOrder() {
        const card = makeCard(true, {width: 200, height: 100});
        card.forceActiveFocus(Qt.TabFocusReason);
        const ring = findChild(card, "cardFocusIndicator");
        const inner = findChild(card, "cardFocusInnerStroke");
        const outer = findChild(card, "cardFocusOuterStroke");
        verify(ring && inner && outer);
        tryCompare(ring, "visible", true);
        compare(inner.x, 1);
        compare(inner.y, 1);
        compare(inner.width, 198);
        compare(inner.height, 98);
        compare(inner.border.width, 3);
        compare(inner.border.color, card.MD.Style.onSecondaryColor);
        compare(outer.x, 0);
        compare(outer.y, 0);
        compare(outer.width, 200);
        compare(outer.height, 100);
        compare(outer.border.width, 2);
        compare(outer.border.color, card.MD.Style.secondaryColor);
        for (const property of ["topLeftRadius", "topRightRadius", "bottomLeftRadius", "bottomRightRadius"]) {
            compare(inner[property], 11);
            compare(outer[property], 12);
        }
        compare(ring.children[0], inner);
        compare(ring.children[1], outer);
    }

    function test_explicitColorsRemainFinal_data() { return test_variantStateTable_data(); }
    function test_explicitColorsRemainFinal(data) {
        const container = Qt.rgba(0.2, 0.4, 0.6, 0.7);
        const content = Qt.rgba(0.8, 0.3, 0.1, 0.6);
        const card = makeCard(data.actionable, {type: data.type, width: 200, height: 100,
                                    containerColor: container, contentColor: content});
        card.MD.Style.theme = data.theme;
        driveState(card, data.state);
        compareColor(card.containerColor, container, "caller container override");
        compareColor(card.contentColor, content, "caller content override");
        compareColor(background(card).containerColor, container, "surface uses final caller color");
        compare(card.contentItem.opacity, 1);
        card.MD.Style.theme = data.theme === MD.Style.Dark ? MD.Style.Light : MD.Style.Dark;
        compareColor(card.containerColor, container, "theme leaves override final");
        compareColor(card.contentColor, content, "theme leaves override final");
    }

    function test_pointerTouchActionAndDisabled() {
        const card = makeCard(true, {width: 200, height: 100});
        const action = createTemporaryObject(actionComponent, testCase);
        verify(action);
        card.text = undefined;
        card.action = action;
        compare(card.text, "Open document");
        const clicked = spyFor(card, "clicked");
        const triggered = spyFor(action, "triggered");
        mousePress(card, 30, 40);
        verify(card.pressed);
        compare(clicked.count, 0);
        compare(triggered.count, 0);
        const ripple = findChild(card, "cardStateLayer");
        tryCompare(ripple, "pressed", true);
        const visual = background(card);
        const press = card.mapToItem(visual, 30, 40);
        fuzzyCompare(ripple.pressX, press.x, 0.5);
        fuzzyCompare(ripple.pressY, press.y, 0.5);
        mouseRelease(card, 30, 40);
        compare(clicked.count, 1);
        compare(triggered.count, 1);
        const touch = touchEvent(card);
        touch.press(0, card, 50, 50).commit();
        tryCompare(card, "pressed", true);
        touch.release(0, card, 50, 50).commit();
        tryCompare(clicked, "count", 2);
        compare(triggered.count, 2);
        action.enabled = false;
        compare(card.enabled, false);
        mouseClick(card, 50, 50);
        touch.press(0, card, 50, 50).commit();
        touch.release(0, card, 50, 50).commit();
        keyClick(Qt.Key_Space);
        keyClick(Qt.Key_Return);
        compare(clicked.count, 2);
        compare(triggered.count, 2);
    }

    function test_nativeKeyboardLifecycle_data() {
        return [{tag: "space", key: Qt.Key_Space}, {tag: "return", key: Qt.Key_Return},
                {tag: "enter", key: Qt.Key_Enter}];
    }
    function test_nativeKeyboardLifecycle(data) {
        const card = makeCard(true);
        const action = createTemporaryObject(actionComponent, testCase);
        card.action = action;
        const clicked = spyFor(card, "clicked");
        const released = spyFor(card, "released");
        const triggered = spyFor(action, "triggered");
        card.forceActiveFocus(Qt.TabFocusReason);
        keyPress(data.key);
        verify(card.pressed && card.down);
        compare(clicked.count, 0);
        keyRelease(data.key);
        verify(!card.pressed && !card.down);
        compare(clicked.count, 1);
        compare(released.count, 1);
        compare(triggered.count, 1);
        keyPress(data.key);
        testCase.forceActiveFocus(Qt.TabFocusReason);
        tryCompare(card, "pressed", false);
        keyRelease(data.key);
        compare(clicked.count, 1);
        compare(triggered.count, 1);
    }

    function test_keyboardTraversalSkipsPassiveAndDisabled() {
        const host = createTemporaryObject(navigationComponent, testCase);
        verify(host);
        host.before.forceActiveFocus(Qt.TabFocusReason);
        keyClick(Qt.Key_Tab);
        tryVerify(() => host.childAction.activeFocus);
        compare(host.childAction.Window.window.activeFocusItem, host.childAction);
        compare(host.passive.focusPolicy, Qt.NoFocus);
        keyClick(Qt.Key_Tab);
        tryVerify(() => host.actionable.activeFocus);
        keyClick(Qt.Key_Tab);
        tryVerify(() => host.after.activeFocus);
        verify(!host.disabled.activeFocus);
        keyClick(Qt.Key_Tab, Qt.ShiftModifier);
        tryVerify(() => host.actionable.activeFocus);
        keyClick(Qt.Key_Tab, Qt.ShiftModifier);
        tryVerify(() => host.childAction.activeFocus);
        keyClick(Qt.Key_Tab, Qt.ShiftModifier);
        tryVerify(() => host.before.activeFocus);
    }

    function test_nativeAutoRepeatStopsWhenDragTakesOver() {
        const card = makeCard(true, {width: 200, height: 100, autoRepeat: true,
                                     autoRepeatDelay: 30, autoRepeatInterval: 20});
        const action = createTemporaryObject(actionComponent, testCase);
        verify(action);
        card.action = action;
        const clicked = spyFor(card, "clicked");
        const triggered = spyFor(action, "triggered");

        mousePress(card, 50, 50);
        tryVerify(() => clicked.count >= 2);
        compare(triggered.count, clicked.count);
        verify(card.pressed && card.down);

        card.dragged = true;
        tryCompare(card, "pressed", false);
        compare(card.down, false);
        const completed = clicked.count;
        card.dragged = false;
        wait(100);
        compare(clicked.count, completed);
        compare(triggered.count, completed);
        mouseRelease(card, 50, 50);
        compare(clicked.count, completed);
        compare(triggered.count, completed);

        mouseClick(card, 50, 50);
        compare(clicked.count, completed + 1);
        compare(triggered.count, completed + 1);
    }

    function test_dragCancelsKeyboardReleaseAfterExternalReset_data() {
        return test_nativeKeyboardLifecycle_data();
    }
    function test_dragCancelsKeyboardReleaseAfterExternalReset(data) {
        const card = makeCard(true);
        const clicked = spyFor(card, "clicked");
        const canceled = spyFor(card, "canceled");
        card.forceActiveFocus(Qt.TabFocusReason);
        keyPress(data.key);
        verify(card.pressed);
        card.dragged = true;
        tryCompare(card, "pressed", false);
        tryCompare(canceled, "count", 1);
        card.dragged = false;
        keyRelease(data.key);
        compare(clicked.count, 0);
        card.forceActiveFocus(Qt.TabFocusReason);
        keyClick(data.key);
        compare(clicked.count, 1);
    }

    function test_passiveChildrenKeepIndependentActionsAndDisabledTreatment() {
        const card = createTemporaryObject(passiveActions, testCase);
        verify(card);
        const first = spyFor(card.first, "clicked");
        const second = spyFor(card.second, "clicked");
        mouseClick(card.first, card.first.width / 2, card.first.height / 2);
        compare(first.count, 1);
        compare(second.count, 0);
        mouseClick(card.second, card.second.width / 2, card.second.height / 2);
        compare(first.count, 1);
        compare(second.count, 1);
        card.enabled = false;
        compare(card.contentItem.opacity, 1);
        compare(card.first.enabled, false);
        compare(card.second.enabled, false);
        compare(card.opacity, 1);
        mouseClick(card.first, 20, 20);
        compare(first.count, 1);
    }

    function test_dragCancelsReleaseEvenAfterExternalDragReset_data() {
        return [{tag: "mouse", touch: false}, {tag: "touch", touch: true}];
    }
    function test_dragCancelsReleaseEvenAfterExternalDragReset(data) {
        const card = makeCard(true, {width: 200, height: 100});
        const clicked = spyFor(card, "clicked");
        const canceled = spyFor(card, "canceled");
        const touch = touchEvent(card);
        if (data.touch)
            touch.press(0, card, 50, 50).commit();
        else
            mousePress(card, 50, 50);
        verify(card.pressed);
        card.dragged = true;
        tryCompare(card, "pressed", false);
        tryCompare(canceled, "count", 1);
        card.dragged = false;
        if (data.touch)
            touch.release(0, card, 50, 50).commit();
        else
            mouseRelease(card, 50, 50);
        compare(clicked.count, 0);
        verify(!card.pressed && !card.down);
        mouseClick(card, 50, 50);
        compare(clicked.count, 1);
    }

    function test_scrollingFlickableCancelsCardActivation() {
        const view = createTemporaryObject(flickableComponent, testCase);
        verify(view);
        const clicked = spyFor(view.card, "clicked");
        const canceled = spyFor(view.card, "canceled");
        const touch = touchEvent(view);
        touch.press(0, view, 150, 160).commit();
        wait(16);
        touch.move(0, view, 150, 110).commit();
        wait(16);
        touch.move(0, view, 150, 50).commit();
        wait(16);
        touch.release(0, view, 150, 50).commit();
        tryVerify(() => !view.moving);
        verify(view.contentY > 0);
        compare(clicked.count, 0);
        verify(canceled.count > 0);
        verify(!view.card.pressed && !view.card.down);
    }

    function test_contentImplicitSizeAndCustomization_data() {
        return [{tag: "passive", actionable: false}, {tag: "actionable", actionable: true}];
    }

    function test_inheritedPaddingAndPaneContentParenting_data() {
        return test_contentImplicitSizeAndCustomization_data();
    }
    function test_inheritedPaddingAndPaneContentParenting(data) {
        const card = makeCard(data.actionable, {padding: 0});
        for (const property of ["leftPadding", "rightPadding", "topPadding", "bottomPadding"])
            compare(card[property], 0, "full-bleed " + property);
        card.padding = 7;
        compare(card.leftPadding, 7);
        compare(card.rightPadding, 7);
        compare(card.topPadding, 0);
        compare(card.bottomPadding, 0);
        card.verticalPadding = 7;
        for (const property of ["leftPadding", "rightPadding", "topPadding", "bottomPadding"])
            compare(card[property], 7, "explicit vertical and horizontal " + property);
        card.leftPadding = 3;
        card.padding = 9;
        card.verticalPadding = 9;
        compare(card.leftPadding, 3);
        compare(card.rightPadding, 9);
        if (!data.actionable) {
            const child = createTemporaryObject(sizedContent, card.contentItem);
            verify(child);
            tryCompare(card, "implicitWidth", 85);
            tryCompare(card, "implicitHeight", 47);
            child.implicitWidth = 113;
            tryCompare(card, "implicitWidth", 125);
        }
    }
    function test_horizontalPaddingInheritanceAndRestoration_data() {
        return test_contentImplicitSizeAndCustomization_data();
    }
    function test_horizontalPaddingInheritanceAndRestoration(data) {
        const card = makeCard(data.actionable);
        card.horizontalPadding = 0;
        compare(card.leftPadding, 0);
        compare(card.rightPadding, 0);
        card.horizontalPadding = 7;
        compare(card.leftPadding, 7);
        compare(card.rightPadding, 7);
        card.padding = 9;
        compare(card.leftPadding, 7);
        compare(card.rightPadding, 7);
        card.horizontalPadding = undefined;
        compare(card.leftPadding, 9);
        compare(card.rightPadding, 9);
        card.horizontalPadding = 7;
        card.leftPadding = 3;
        card.horizontalPadding = 11;
        compare(card.leftPadding, 3);
        compare(card.rightPadding, 11);
        card.rightPadding = 5;
        card.LayoutMirroring.enabled = true;
        compare(card.leftPadding, 3);
        compare(card.rightPadding, 5);
        card.leftPadding = undefined;
        card.rightPadding = undefined;
        compare(card.leftPadding, 11);
        compare(card.rightPadding, 11);
        card.horizontalPadding = undefined;
        card.padding = MD.Tokens.card.leadingPadding;
        compare(card.leftPadding, MD.Tokens.card.leadingPadding);
        compare(card.rightPadding, MD.Tokens.card.trailingPadding);
    }
    function test_contentImplicitSizeAndCustomization(data) {
        const card = makeCard(data.actionable, data.actionable ? {text: ""} : {});
        compare(card.implicitHeight, data.actionable ? 48 : 0);
        compare(card.implicitWidth, data.actionable ? 48 : 32);
        const content = createTemporaryObject(sizedContent, card);
        card.contentItem = content;
        tryCompare(card, "implicitWidth", 105);
        tryCompare(card, "implicitHeight", data.actionable ? 48 : 29);
        content.implicitWidth = 173;
        content.implicitHeight = 79;
        tryCompare(card, "implicitWidth", 205);
        tryCompare(card, "implicitHeight", 79);
        card.leftPadding = 3;
        card.rightPadding = 7;
        card.topPadding = 11;
        card.bottomPadding = 13;
        tryCompare(card, "implicitWidth", 183);
        tryCompare(card, "implicitHeight", 103);
        const customBackground = createTemporaryObject(sizedBackground, card);
        card.background = customBackground;
        compare(findChild(card, "cardContentMask").surface, customBackground);
        card.leftInset = 17;
        card.rightInset = 19;
        card.topInset = 23;
        card.bottomInset = 29;
        tryCompare(card, "implicitWidth", 187);
        tryCompare(card, "implicitHeight", 135);
        card.width = 240;
        card.height = 160;
        compare(content.x, 3);
        compare(content.y, 11);
        compare(content.width, 230);
        compare(content.height, 136);
        compare(customBackground.x, 17);
        compare(customBackground.y, 23);
        compare(customBackground.width, 204);
        compare(customBackground.height, 108);
        content.implicitWidth = 10;
        content.implicitHeight = 10;
        compare(card.width, 240);
        compare(card.height, 160);
        card.leftInset = -5;
        card.rightInset = -9;
        tryCompare(card, "implicitWidth", 137);
    }

    function test_composedOrientationAndLayoutDirection_data() {
        return [{tag: "vertical-ltr", horizontal: false, rtl: false},
                {tag: "vertical-rtl", horizontal: false, rtl: true},
                {tag: "horizontal-ltr", horizontal: true, rtl: false},
                {tag: "horizontal-rtl", horizontal: true, rtl: true}];
    }
    function test_composedOrientationAndLayoutDirection(data) {
        const card = createTemporaryObject(compositionComponent, testCase,
                                           {horizontal: data.horizontal});
        verify(card);
        card.LayoutMirroring.enabled = data.rtl;
        card.LayoutMirroring.childrenInherit = true;
        tryVerify(() => card.implicitWidth > 32 && card.implicitHeight > 0);
        const naturalWidth = card.implicitWidth;
        const naturalHeight = card.implicitHeight;
        card.width = 240;
        compare(card.implicitWidth, naturalWidth);
        card.width = 720;
        compare(card.implicitWidth, naturalWidth);
        compare(card.implicitHeight, naturalHeight);
        card.label.text = "A longer dynamically supplied description";
        tryVerify(() => card.implicitWidth > naturalWidth);
    }

    function test_runtimeThemeInheritanceAndLocalOverride_data() { return types(); }
    function test_runtimeThemeInheritanceAndLocalOverride(data) {
        const host = createTemporaryObject(themeComponent, testCase);
        const card = host.card;
        card.type = data.type;
        compare(card.MD.Style.theme, MD.Style.Dark);
        const property = data.type === MD.Card.Filled ? "surfaceContainerHighestColor"
                       : data.type === MD.Card.Elevated ? "surfaceContainerLowColor" : "surfaceColor";
        compareColor(card.containerColor, card.MD.Style[property], "inherited dark");
        const darkColor = Qt.rgba(card.containerColor.r, card.containerColor.g,
                                  card.containerColor.b, card.containerColor.a);
        host.MD.Style.theme = MD.Style.Light;
        tryCompare(card.MD.Style, "theme", MD.Style.Light);
        tryVerify(() => card.containerColor !== darkColor);
        compareColor(card.containerColor, card.MD.Style[property], "runtime inherited light");
        card.MD.Style.theme = MD.Style.Dark;
        compareColor(card.containerColor, darkColor, "local dark override");
        host.MD.Style.theme = MD.Style.Dark;
        host.MD.Style.theme = MD.Style.Light;
        compare(card.MD.Style.theme, MD.Style.Dark);
        card.dragged = true;
        compareColor(card.containerColor, darkColor, "drag does not tint container role");
    }

    function test_actualContentReplacementSharesRoundedMask_data() {
        return [{tag: "passive", actionable: false}, {tag: "actionable", actionable: true}];
    }
    function test_actualContentReplacementSharesRoundedMask(data) {
        const card = makeCard(data.actionable, {width: 180, height: 120, padding: 0});
        const replacement = createTemporaryObject(mediaContent, card);
        card.contentItem = replacement;
        compare(replacement.parent, card);
        const mask = findChild(card, "cardContentMask");
        verify(mask);
        tryCompare(mask, "target", replacement);
        compare(mask.surface, background(card));
        verify(replacement.layer.enabled);
        verify(replacement.layer.effect !== null);
        verify(!card.clip);
        verify(!background(card).clip);
        const surface = findChild(card, "cardSurface");
        verify(surface);
        verify(surface.elevationItem.parent !== replacement);
        card.leftPadding = 9;
        card.topPadding = 7;
        card.leftInset = 3;
        card.topInset = 5;
        tryCompare(replacement, "x", 9);
        tryCompare(replacement, "y", 7);
        tryCompare(background(card), "x", 3);
        tryCompare(background(card), "y", 5);
        const foreground = findChild(card, "cardForeground");
        verify(foreground);
        tryCompare(foreground, "x", 3);
        tryCompare(foreground, "y", 5);
        tryCompare(mask, "offset", Qt.point(6, 2));
        const second = createTemporaryObject(sizedContent, card);
        card.contentItem = second;
        tryCompare(mask, "target", second);
        verify(!replacement.layer.enabled);
    }

    function test_contentMaskMapsBothTransformedAxes_data() {
        return test_contentImplicitSizeAndCustomization_data();
    }
    function test_contentMaskMapsBothTransformedAxes(data) {
        const card = makeCard(data.actionable, {width: 180, height: 120, padding: 0});
        const content = createTemporaryObject(mediaContent, card, {scale: 0.5, rotation: 90});
        card.contentItem = content;
        const mask = findChild(card, "cardContentMask");
        tryVerify(() => mask.mappingValid && Math.abs(mask.offset.x - 120) < 0.001);
        fuzzyCompare(mask.offset.y, 15, 0.001);
        fuzzyCompare(mask.xBasis.x, 0, 0.001);
        fuzzyCompare(mask.xBasis.y, 90, 0.001);
        fuzzyCompare(mask.yBasis.x, -60, 0.001);
        fuzzyCompare(mask.yBasis.y, 0, 0.001);

        const surface = createTemporaryObject(sizedBackground, card, {scale: 0.5, rotation: 90});
        card.background = surface;
        // Equal content and surface transforms cancel in surface-local coordinates.
        tryVerify(() => mask.mappingValid && Math.abs(mask.xBasis.x - 180) < 0.001);
        fuzzyCompare(mask.offset.x, 0, 0.001);
        fuzzyCompare(mask.offset.y, 0, 0.001);
        fuzzyCompare(mask.xBasis.y, 0, 0.001);
        fuzzyCompare(mask.yBasis.x, 0, 0.001);
        fuzzyCompare(mask.yBasis.y, 120, 0.001);
        content.transformOrigin = Item.TopLeft;
        tryVerify(() => Math.abs(mask.offset.x + 30) < 0.001);
        fuzzyCompare(mask.offset.y, 240, 0.001);

        content.width = 0;
        tryCompare(mask, "mappingValid", false);
        tryCompare(mask, "xBasis", Qt.vector2d(0, 0));
        content.width = 180;
        tryCompare(mask, "mappingValid", true);
        surface.height = 0;
        tryCompare(mask, "mappingValid", false);
        tryCompare(mask, "yBasis", Qt.vector2d(0, 0));
        surface.height = 120;
        tryCompare(mask, "mappingValid", true);
        surface.scale = 0;
        tryCompare(mask, "mappingValid", false);
        surface.scale = 0.5;
        tryCompare(mask, "mappingValid", true);
        card.background = null;
        compare(mask.mappingValid, false);
        verify(!content.layer.enabled);
    }
    function test_backgroundRemovalRestoresContentLayer_data() {
        return test_contentImplicitSizeAndCustomization_data();
    }
    function test_backgroundRemovalRestoresContentLayer(data) {
        const card = makeCard(data.actionable, {width: 180, height: 120, padding: 0});
        const content = createTemporaryObject(layeredContent, card);
        const originalEffect = content.customLayerEffect;
        card.contentItem = content;
        const mask = findChild(card, "cardContentMask");
        const foreground = findChild(card, "cardForeground");
        verify(foreground);
        verify(content.layer.enabled);
        verify(content.layer.effect !== null);
        card.background = null;
        tryCompare(foreground, "visible", false);
        compare(mask.surface, null);
        verify(!content.layer.enabled);
        compare(content.layer.effect, originalEffect);
        content.customLayerEffect = null;
        compare(content.layer.effect, null);
        content.customLayerEffect = originalEffect;
        compare(content.layer.effect, originalEffect);
        content.customLayerEnabled = true;
        verify(content.layer.enabled);
        content.customLayerEnabled = false;
        verify(!content.layer.enabled);
        const replacement = createTemporaryObject(sizedBackground, card);
        card.background = replacement;
        compare(mask.surface, replacement);
        verify(content.layer.enabled);
        verify(content.layer.effect !== null);
        for (const property of ["x", "y", "z", "w"])
            compare(mask.clampedShape[property], 12);
        card.background = null;
        verify(!content.layer.enabled);
        compare(content.layer.effect, originalEffect);
        const second = createTemporaryObject(layeredContent, card);
        card.contentItem = second;
        compare(mask.target, second);
        verify(!second.layer.enabled);
        const nextSurface = createTemporaryObject(sizedBackground, card);
        card.background = nextSurface;
        verify(second.layer.enabled);
        verify(second.layer.effect !== null);
        verify(!content.layer.enabled);
    }

    function test_tinyGeometryClampsTheSharedShape_data() {
        return test_contentImplicitSizeAndCustomization_data();
    }
    function test_tinyGeometryClampsTheSharedShape(data) {
        const card = makeCard(data.actionable, {width: 12, height: 8, padding: 0});
        const surface = findChild(card, "cardSurface");
        const outline = findChild(card, "cardOutline");
        const ripple = findChild(card, "cardStateLayer");
        const mask = findChild(card, "cardContentMask");
        verify(surface && outline && ripple && mask);
        for (const property of ["topLeftRadius", "topRightRadius", "bottomLeftRadius", "bottomRightRadius"]) {
            compare(surface[property], 4);
            compare(outline[property], 4);
            compare(ripple[property], 4);
        }
        for (const property of ["x", "y", "z", "w"])
            compare(mask.clampedShape[property], 4);
        card.leftInset = 2;
        card.rightInset = 2;
        card.topInset = 2;
        card.bottomInset = 2;
        tryCompare(surface, "width", 8);
        tryCompare(surface, "height", 4);
        for (const property of ["topLeftRadius", "topRightRadius", "bottomLeftRadius", "bottomRightRadius"]) {
            compare(surface[property], 2);
            compare(outline[property], 2);
            compare(ripple[property], 2);
        }
        for (const property of ["x", "y", "z", "w"])
            compare(mask.clampedShape[property], 2);
        if (data.actionable)
            verify(card.implicitWidth >= 48 && card.implicitHeight >= 48);
    }

    // Set FLUID_TEST_GPU_IMAGES=1 on a graphical GPU backend. The normal
    // offscreen run cannot certify shaders, antialiasing, or shadow appearance.
    function test_gpuOutlinedFullBleedMedia_data() {
        const rows = [];
        for (const actionable of [false, true]) {
            for (const theme of [MD.Style.Light, MD.Style.Dark])
                rows.push({tag: (actionable ? "actionable-" : "passive-") + theme,
                           actionable: actionable, theme: theme});
        }
        return rows;
    }
    function test_gpuOutlinedFullBleedMedia(data) {
        if (!fluidTestGpuImages)
            skip("Requires FLUID_TEST_GPU_IMAGES=1 and a graphical GPU backend");
        const host = createTemporaryObject(gpuHostComponent, testCase);
        const card = makeGpuCard(data.actionable, host);
        card.MD.Style.theme = data.theme;
        const outline = findChild(card, "cardOutline");
        verify(outline);
        // A straight top edge avoids the antialiased corner and covers opaque media.
        tryVerify(() => Math.abs(imagePixel(host, 150, 60).g
                                - card.MD.Style.outlineVariantColor.g) < 0.005);
        compareColor(imagePixel(host, 150, 60), card.MD.Style.outlineVariantColor,
                     "rest outline above full-bleed media");
        tryVerify(() => imagePixelMatches(host, 150, 120, Qt.rgba(1, 0, 0, 1)));
        compareColor(imagePixel(host, 150, 120), Qt.rgba(1, 0, 0, 1), "opaque center");
        if (data.actionable) {
            card.forceActiveFocus(Qt.TabFocusReason);
            const ring = findChild(card, "cardFocusIndicator");
            tryVerify(() => Math.abs(imagePixel(host, 150, 60).r
                                    - card.MD.Style.secondaryColor.r) < 0.005);
            compareColor(imagePixel(host, 150, 60), card.MD.Style.secondaryColor,
                         "keyboard ring above media and outline");
            // Temporarily expose the underlying focus outline, which the independent ring covers.
            ring.visible = false;
            tryVerify(() => Math.abs(imagePixel(host, 150, 60).g
                                    - card.MD.Style.onSurfaceColor.g) < 0.005);
            compareColor(imagePixel(host, 150, 60), card.MD.Style.onSurfaceColor,
                         "focus outline above full-bleed media");
        }
        card.enabled = false;
        const disabledOutline = composite(card.MD.Style.outlineColor, 0.12,
                                           card.MD.Style.surfaceContainerLowColor);
        tryVerify(() => Math.abs(imagePixel(host, 150, 60).g - disabledOutline.g) < 0.005);
        compareColor(imagePixel(host, 150, 60), disabledOutline, "disabled outline composite");
    }
    function test_gpuBackgroundRemovalKeepsContentVisible_data() {
        return test_contentImplicitSizeAndCustomization_data();
    }
    function test_gpuBackgroundRemovalKeepsContentVisible(data) {
        if (!fluidTestGpuImages)
            skip("Requires FLUID_TEST_GPU_IMAGES=1 and a graphical GPU backend");
        const host = createTemporaryObject(gpuHostComponent, testCase);
        const card = makeGpuCard(data.actionable, host);
        tryVerify(() => imagePixel(host, 150, 120).r > 0.95
                       && imagePixel(host, 150, 120).g < 0.05);
        verify(imagePixel(host, 60, 60).g > 0.8);
        card.background = null;
        tryVerify(() => imagePixel(host, 60, 60).r > 0.95
                       && imagePixel(host, 60, 60).g < 0.05);
        compareColor(imagePixel(host, 150, 120), Qt.rgba(1, 0, 0, 1),
                     "background removal preserves opaque content");
        const replacement = createTemporaryObject(sizedBackground, card);
        card.background = replacement;
        tryVerify(() => imagePixel(host, 60, 60).g > 0.8);
        tryVerify(() => imagePixelMatches(host, 150, 120, Qt.rgba(1, 0, 0, 1)));
        compareColor(imagePixel(host, 150, 120), Qt.rgba(1, 0, 0, 1),
                     "replacement surface restores mask without hiding center");
    }

    function test_gpuTransformedContentUsesSurfaceBoundary_data() {
        const rows = [];
        for (const actionable of [false, true]) {
            for (const transform of ["scaled", "rotated", "replacement-background"])
                rows.push({tag: (actionable ? "actionable-" : "passive-") + transform,
                           actionable: actionable, transform: transform});
        }
        return rows;
    }
    function test_gpuTransformedContentUsesSurfaceBoundary(data) {
        if (!fluidTestGpuImages)
            skip("Requires FLUID_TEST_GPU_IMAGES=1 and a graphical GPU backend");
        const host = createTemporaryObject(gpuHostComponent, testCase);
        const card = makeGpuCard(data.actionable, host);
        card.type = MD.Card.Filled;
        card.containerColor = "white";
        const content = createTemporaryObject(mediaContent, card, {scale: 0.5});
        card.contentItem = content;
        let surface = card.background;
        if (data.transform === "rotated")
            content.rotation = 30;
        else if (data.transform === "replacement-background") {
            surface = createTemporaryObject(sizedBackground, card);
            card.background = surface;
            surface.scale = 0.8;
            surface.rotation = 20;
            content.scale = 0.3;
            content.rotation = -20;
        }
        function comparePixel(point, expected, message) {
            tryVerify(() => imagePixelMatches(host, point.x, point.y, expected));
            compareColor(imagePixel(host, point.x, point.y), expected, message);
        }
        const red = Qt.rgba(1, 0, 0, 1);
        const white = Qt.rgba(1, 1, 1, 1);
        // Every content corner is inside the card: scaling/rotation must leave it square.
        for (const point of [Qt.point(8, 8), Qt.point(content.width - 8, 8),
                             Qt.point(8, content.height - 8),
                             Qt.point(content.width - 8, content.height - 8)])
            comparePixel(content.mapToItem(host, point.x, point.y), red,
                         "contained transformed content preserves its corner");

        // Enlarge the same content past the surface and keep its existing rotation.
        // The card's surface coordinates, including a replacement's transform, own the clip.
        content.scale = 2;
        const radius = MD.Tokens.card.filledContainerShape.topLeft;
        for (const point of [Qt.point(surface.width / 2, surface.height / 2),
                             Qt.point(radius * 0.75, radius * 0.75),
                             Qt.point(surface.width - radius * 0.75, radius * 0.75),
                             Qt.point(radius * 0.75, surface.height - radius * 0.75),
                             Qt.point(surface.width - radius * 0.75,
                                      surface.height - radius * 0.75)])
            comparePixel(surface.mapToItem(host, point.x, point.y), red,
                         "intersecting transformed content reaches the rounded interior");
        for (const point of [Qt.point(0, 0), Qt.point(surface.width, 0),
                             Qt.point(0, surface.height),
                             Qt.point(surface.width, surface.height),
                             Qt.point(-4, surface.height / 2),
                             Qt.point(surface.width + 4, surface.height / 2),
                             Qt.point(surface.width / 2, -4),
                             Qt.point(surface.width / 2, surface.height + 4)])
            comparePixel(surface.mapToItem(host, point.x, point.y), white,
                         "surface corners and exterior clip transformed content");
    }

    function test_gpuRoundedMediaForegroundAndUnmaskedShadow() {
        if (!fluidTestGpuImages)
            skip("Requires FLUID_TEST_GPU_IMAGES=1 and a graphical GPU backend");
        const host = createTemporaryObject(gpuComponent, testCase);
        verify(host);
        const card = host.card;
        function pixel(x, y) {
            const image = grabImage(host);
            return image.pixel(Math.floor(x * image.width / host.width),
                               Math.floor(y * image.height / host.height));
        }
        tryVerify(() => pixel(150, 120).r > 0.95 && pixel(150, 120).g < 0.05);
        // Outside the rounded top-left corner the opaque red content must be absent.
        verify(pixel(60, 60).g > 0.8);
        // An elevated shadow survives outside the content mask below the surface.
        tryVerify(() => pixel(150, 181).r < 0.995);
        const replacement = createTemporaryObject(mediaContent, card, {color: "blue"});
        card.contentItem = replacement;
        tryVerify(() => pixel(150, 120).b > 0.95 && pixel(150, 120).r < 0.05);
        verify(pixel(60, 60).r > 0.8);
        const ripple = findChild(card, "cardStateLayer");
        ripple.debugEnabled = true;
        ripple.debugOpacity = 0;
        ripple.debugBackOpacity = 0.16;
        // This tint must appear above opaque replacement media, rather than behind it.
        const expected = composite(card.MD.Style.onSurfaceColor, 0.16, Qt.rgba(0, 0, 1, 1));
        tryVerify(() => Math.abs(pixel(150, 120).b - expected.b) < 0.02);
        compareColor(pixel(150, 120), expected, "foreground tint above media");
        verify(pixel(60, 60).r > 0.8);
        ripple.debugBackOpacity = 0;
        card.forceActiveFocus(Qt.TabFocusReason);
        tryVerify(() => Math.abs(pixel(61, 120).r - card.MD.Style.secondaryColor.r) < 0.02);
        compareColor(pixel(61, 120), card.MD.Style.secondaryColor, "outer stroke overwrites overlap");
        compareColor(pixel(63, 120), card.MD.Style.onSecondaryColor, "inner stroke remains inside outer");
    }
}
