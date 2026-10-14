// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import QtTest
import Fluid as MD
import "../../../src/gallery/qml" as Gallery

TestCase {
    id: testCase

    name: "GalleryTests"
    width: 1800
    height: 800
    visible: true
    when: windowShown

    Component {
        id: pageComponent

        Gallery.GalleryPage {
            id: galleryPage

            width: 480
            height: 600
            headline: "Headline"
            description: "Description"

            Gallery.GalleryCard {
                objectName: "standardGalleryCard"
                gridColumns: galleryPage.columns
                title: "Standard"

                Item {
                    implicitHeight: 40
                }
            }

            Gallery.GalleryCard {
                objectName: "fullWidthGalleryCard"
                gridColumns: galleryPage.columns
                fullWidth: true
                title: "Full width"

                Item {
                    implicitHeight: 40
                }
            }
        }
    }

    function test_adaptiveCardSpans_data() {
        return [
            {
                tag: "compact",
                width: 480,
                columns: 4,
                standardSpan: 4
            },
            {
                tag: "medium",
                width: 720,
                columns: 8,
                standardSpan: 4
            },
            {
                tag: "large",
                width: 1280,
                columns: 12,
                standardSpan: 6
            }
        ];
    }

    function test_adaptiveCardSpans(data) {
        const page = createTemporaryObject(pageComponent, testCase, {
            width: data.width
        });
        verify(page);
        tryCompare(page, "columns", data.columns);

        const standardCard = findChild(page, "standardGalleryCard");
        const fullWidthCard = findChild(page, "fullWidthGalleryCard");
        verify(standardCard);
        verify(fullWidthCard);
        compare(standardCard.Layout.columnSpan, data.standardSpan);
        compare(fullWidthCard.Layout.columnSpan, data.columns);
        compare(findChild(page, "galleryPageHeadline").text, "Headline");
        compare(findChild(page, "galleryPageDescription").text, "Description");
    }

    function test_galleryPages_data() {
        const pages = [["app-bars", "AppBars.qml"], ["button-groups", "ButtonGroups.qml"], ["colors", "Colors.qml"], ["components", "Components.qml"], ["divider", "Divider.qml"], ["elevation", "Elevation.qml"], ["exposed-dropdown-menus", "ExposedDropdownMenus.qml"], ["fab", "FAB.qml"], ["fab-menu", "FabMenu.qml"], ["grids", "Grids.qml"], ["icon-button", "IconButton.qml"], ["indicators", "Indicators.qml"], ["segmented-buttons", "SegmentedButtons.qml"], ["slider", "Slider.qml"], ["lists", "Lists.qml"], ["menus", "Menus.qml"], ["navigation-rails", "NavigationRails.qml"], ["symbols", "Symbols.qml"], ["text-fields", "TextFields.qml"], ["typography", "Typography.qml"], ["tooltips", "ToolTips.qml"]];

        pages.push(["split-buttons", "SplitButtons.qml"]);
        pages.push(["badges", "Badges.qml"]);
        pages.push(["tabs", "Tabs.qml"]);
        pages.push(["cards", "Cards.qml"]);
        pages.push(["card-anatomy", "CardAnatomy.qml"]);
        pages.push(["card-collections", "CardCollections.qml"]);
        const rows = [];
        for (const page of pages) {
            rows.push({
                tag: page[0] + "-compact",
                file: page[1],
                width: 480,
                columns: 4
            });
            rows.push({
                tag: page[0] + "-medium",
                file: page[1],
                width: 720,
                columns: 8
            });
            rows.push({
                tag: page[0] + "-large",
                file: page[1],
                width: 1280,
                columns: 12
            });
        }
        return rows;
    }

    function test_galleryPages(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/" + data.file));
        tryCompare(component, "status", Component.Ready);
        if (component.status !== Component.Ready)
            fail(component.errorString());

        const page = createTemporaryObject(component, testCase, {
            width: data.width,
            height: 700
        });
        verify(page);
        wait(0);

        const grid = findChild(page, "galleryPageGrid");
        const headline = findChild(page, "galleryPageHeadline");
        const description = findChild(page, "galleryPageDescription");
        verify(grid);
        compare(grid.columns, data.columns);
        verify(headline && headline.text.length > 0);
        verify(description && description.text.length > 0);
    }

    function test_tabsExamples_data() {
        return [{tag: "compact", width: 480}, {tag: "medium", width: 720},
                {tag: "large", width: 1280}];
    }

    function test_tabsExamples(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/Tabs.qml"));
        tryCompare(component, "status", Component.Ready);
        if (component.status !== Component.Ready)
            fail(component.errorString());
        const page = createTemporaryObject(component, testCase, {width: data.width, height: 700});
        verify(page);
        for (const suffix of ["primary-fixed", "primary-scrollable", "secondary",
                             "secondary-scrollable", "stack", "inline", "narrow", "rtl",
                             "swipe", "icon-only", "badges", "theme", "primary-secondary"])
            verify(findChild(page, "tab-gallery-" + suffix), "Tabs gallery example " + suffix);
        const primary = findChild(page, "tab-gallery-primary-fixed");
        const scrollable = findChild(page, "tab-gallery-primary-scrollable");
        const secondary = findChild(page, "tab-gallery-secondary");
        const secondaryScrollable = findChild(page, "tab-gallery-secondary-scrollable");
        compare(primary.variant, MD.TabBar.Primary);
        compare(primary.layoutMode, MD.TabBar.Fixed);
        compare(scrollable.layoutMode, MD.TabBar.Scrollable);
        compare(secondary.variant, MD.TabBar.Secondary);
        compare(secondaryScrollable.variant, MD.TabBar.Secondary);
        compare(secondaryScrollable.layoutMode, MD.TabBar.Scrollable);
        verify(findChild(page, "tab-gallery-rtl").mirrored);
    }

    function test_fabPropertiesLayout_data() {
        return [
            { tag: "compact", width: 480 },
            { tag: "medium", width: 720 },
            { tag: "large", width: 1280 }
        ];
    }

    function test_fabPropertiesLayout(data) {
        const component = Qt.createComponent(
                            Qt.resolvedUrl("../../../src/gallery/qml/FAB.qml"));
        tryCompare(component, "status", Component.Ready);
        if (component.status !== Component.Ready)
            fail(component.errorString());

        const page = createTemporaryObject(component, testCase, {
            width: data.width,
            height: 700
        });
        verify(page);
        wait(0);

        const controlsGrid = findChild(page, "fabPropertyControlsGrid");
        const examplesGrid = findChild(page, "fabPropertyExamplesGrid");
        verify(controlsGrid);
        verify(examplesGrid);

        const controls = [
            "fabEnabledSwitch",
            "fabLoweredSwitch",
            "fabInteractiveExample",
            "fabActivationCount"
        ];
        const examples = [
            "fabCustomColorsExample",
            "fabSourceImageExample",
            "fabMirroredIconExample",
            "fabLabeledSourceImageExample",
            "fabRtlLabelExample",
            "fabTextOnlyExample",
            "fabDisabledExample"
        ];

        for (const objectName of controls)
            verifyItemContained(findChild(page, objectName), controlsGrid, objectName);
        for (const objectName of examples)
            verifyItemContained(findChild(page, objectName), examplesGrid, objectName);

        const firstControl = findChild(page, controls[0]);
        const activationCount = findChild(page, "fabActivationCount");
        compare(activationCount.lineCount, 1);
        const firstPosition = firstControl.mapToItem(controlsGrid, 0, 0);
        const rowCenter = firstPosition.y + firstControl.height / 2;
        for (const objectName of controls.slice(1)) {
            const item = findChild(page, objectName);
            const position = item.mapToItem(controlsGrid, 0, 0);
            verify(Math.abs(position.y + item.height / 2 - rowCenter) <= 0.5,
                   objectName + " is not in the controls row");
        }
    }

    function verifyItemContained(item, container, name) {
        verify(item, name + " exists");
        const position = item.mapToItem(container, 0, 0);
        verify(position.x >= 0, name + " starts before its grid");
        verify(position.y >= 0, name + " starts above its grid");
        verify(position.x + item.width <= container.width,
               name + " extends past its grid width");
        verify(position.y + item.height <= container.height,
               name + " extends past its grid height");
    }

    function test_splitButtonGalleryCoverage() {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/SplitButtons.qml"));
        tryCompare(component, "status", Component.Ready);
        if (component.status !== Component.Ready)
            fail(component.errorString());
        const page = createTemporaryObject(component, testCase, {width: 1280, height: 700});
        verify(page);
        const types = ["filled", "tonal", "elevated", "outlined"];
        const sizes = ["extrasmall", "small", "medium", "large", "extralarge"];
        for (let type = 0; type < types.length; ++type) {
            for (let size = 0; size < sizes.length; ++size) {
                const button = findChild(page, "splitButton-" + types[type] + "-" + sizes[size]);
                verify(button);
                compare(button.type, type);
                compare(button.size, size);
            }
        }
        const label = findChild(page, "splitButton-labelOnly");
        const icon = findChild(page, "splitButton-iconOnly");
        const combined = findChild(page, "splitButton-combined");
        const source = findChild(page, "splitButton-sourceIcon");
        verify(label && icon && combined && source);
        verify(label.text.length > 0);
        compare(label.icon.name, "");
        compare(icon.text, "");
        verify(icon.icon.name.length > 0);
        verify(icon.leadingButton.Accessible.name.length > 0);
        verify(combined.text.length > 0 && combined.icon.name.length > 0);
        verify(source.icon.source.toString().length > 0);
        verify(findChild(page, "splitButton-rtl-control").mirrored);
        const disabled = findChild(page, "splitButton-disabled");
        verify(disabled);
        verify(!disabled.leadingButton.enabled && !disabled.trailingButton.enabled);
        compare(findChild(page, "splitButton-lightTheme").MD.Style.theme, MD.Style.Light);
        compare(findChild(page, "splitButton-darkTheme").MD.Style.theme, MD.Style.Dark);
        const managed = findChild(page, "splitButton-managedMenu");
        verify(managed && managed.menu);
        managed.openMenu();
        tryCompare(managed.menu, "opened", true);
        managed.closeMenu();
        tryCompare(managed.menu, "visible", false);
        const custom = findChild(page, "splitButton-customPopup");
        verify(custom);
        compare(custom.menu, null);
        const popup = findChild(page, "splitButton-customPopup-menu");
        verify(popup);
        for (const pageWidth of [1280, 960]) {
            page.width = pageWidth;
            custom.locale = Qt.locale(pageWidth === 960 ? "ar" : "en");
            wait(0);
            custom.trailingButton.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            tryCompare(custom, "expanded", true);
            tryCompare(popup, "opened", true);
            compare(popup.parent, custom.trailingButton);
            const mirrored = custom.mirrored || custom.locale.textDirection === Qt.RightToLeft;
            const expectedX = mirrored ? custom.trailingButton.width - popup.width : 0;
            const expectedY = custom.trailingButton.background.y
                + custom.trailingButton.background.height + MD.Tokens.splitButton.menuAnchorGap;
            verify(Math.abs(popup.x - expectedX) <= 0.5, "custom popup follows the current logical edge");
            verify(Math.abs(popup.y - expectedY) <= 0.5, "custom popup follows the current visible bottom");
            compare(popup.background.color, custom.MD.Style.surfaceContainerColor);
            compare(popup.contentItem.color, custom.MD.Style.onSurfaceColor);
            custom.trailingButton.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            tryCompare(custom, "expanded", false);
            tryCompare(popup, "visible", false);
        }
        custom.trailingButton.forceActiveFocus(Qt.TabFocusReason);
        keyClick(Qt.Key_Space);
        tryCompare(popup, "opened", true);
        keyClick(Qt.Key_Escape);
        tryCompare(custom, "expanded", false);
        tryCompare(popup, "visible", false);
        verify(findChild(page, "splitButton-constrained"));
    }

    function test_splitButtonAppearanceLayout_data() {
        const rows = [];
        for (const type of ["filled", "tonal", "elevated", "outlined"]) {
            for (const width of [480, 720, 1280])
                rows.push({ tag: type + "-" + width, type: type, width: width });
        }
        return rows;
    }

    function splitButtonAppearanceGeometry(page, type) {
        const card = findChild(page, "splitButton-appearancesCard");
        const layout = findChild(page, "splitButton-appearancesLayout");
        const appearance = findChild(page, "splitButton-appearance-" + type);
        const flow = findChild(page, "splitButton-appearanceFlow-" + type);
        verify(card && layout && appearance && flow);
        compare(card.contentItem, layout);
        compare(flow.spacing, MD.Tokens.measurement.space200);
        verifyItemContained(flow, appearance, type + " examples flow");
        verifyItemContained(appearance, layout, type + " appearance");
        verifyItemContained(layout, card, "appearances content");
        verify(Math.abs(card.height - (layout.implicitHeight + card.topPadding + card.bottomPadding)) <= 0.5,
               "the card includes every wrapped appearance's full height");

        const rows = [];
        const sizes = ["extrasmall", "small", "medium", "large", "extralarge"];
        const tokenSizes = ["ExtraSmall", "Small", "Medium", "Large", "ExtraLarge"];
        const captions = ["XS", "S", "M", "L", "XL"];
        for (let index = 0; index < sizes.length; ++index) {
            const suffix = type + "-" + sizes[index];
            const example = findChild(page, "splitButton-example-" + suffix);
            const button = findChild(page, "splitButton-" + suffix);
            const caption = findChild(page, "splitButton-caption-" + suffix);
            verify(example && button && caption, suffix + " example and caption exist");
            compare(button.size, index);
            compare(caption.text, captions[index]);
            verifyItemContained(example, flow, suffix + " example");
            verifyItemContained(button, example, suffix + " button");
            verifyItemContained(caption, example, suffix + " caption");
            verifyItemContained(button, card.background, suffix + " button inside the outline");
            verifyItemContained(caption, card.background, suffix + " caption inside the outline");
            const preferredWidth = Math.ceil(button.implicitWidth);
            verify(Math.abs(button.width - Math.min(preferredWidth, flow.width)) <= 0.5,
                   suffix + " retains its pixel-aligned preferred width unless one example exceeds the viewport");
            const label = findChild(button, "splitButtonLabel");
            verify(label, suffix + " primary label exists");
            if (flow.width >= preferredWidth)
                verify(!label.truncated, suffix + " shows the full primary label when its preferred width fits");
            const tokenSize = tokenSizes[index];
            compare(button.trailingButton.width,
                    Math.max(MD.Tokens.measurement.minimumInteractiveSize,
                             MD.Tokens.splitButton["trailingIconSize" + tokenSize]
                             + MD.Tokens.splitButton["trailingButtonLeadingSpace" + tokenSize]
                             + MD.Tokens.splitButton["trailingButtonTrailingSpace" + tokenSize]));
            const buttonPosition = button.mapToItem(example, 0, 0);
            const captionPosition = caption.mapToItem(example, 0, 0);
            // Layout rounds caption width and alignment independently of the fractional button width.
            verify(Math.abs(buttonPosition.x + button.width / 2
                            - captionPosition.x - caption.width / 2) <= 1,
                   suffix + " caption stays centered below its button");
            verify(captionPosition.y >= buttonPosition.y + button.height
                   + MD.Tokens.measurement.space100 - 0.5,
                   suffix + " caption follows its button with the specified spacing");

            const position = example.mapToItem(flow, 0, 0);
            const lastRow = rows.length > 0 ? rows[rows.length - 1] : null;
            if (lastRow && Math.abs(position.y - lastRow.y) <= 0.5) {
                verify(position.x >= lastRow.right + flow.spacing - 0.5,
                       suffix + " follows the previous size without horizontal overlap");
                lastRow.right = position.x + example.width;
                lastRow.bottom = Math.max(lastRow.bottom, position.y + example.height);
            } else {
                if (lastRow) {
                    verify(position.y >= lastRow.bottom + flow.spacing - 0.5,
                           suffix + " starts below the previous row's tallest example");
                }
                verify(Math.abs(position.x) <= 0.5, suffix + " begins a row at the flow's leading edge");
                rows.push({ y: position.y, right: position.x + example.width,
                            bottom: position.y + example.height });
            }
        }
        verify(Math.abs(flow.height - rows[rows.length - 1].bottom) <= 0.5,
               type + " flow height includes the final row and its captions");

        const types = ["filled", "tonal", "elevated", "outlined"];
        const nextType = types.indexOf(type) + 1;
        if (nextType < types.length) {
            const nextAppearance = findChild(page, "splitButton-appearance-" + types[nextType]);
            verify(nextAppearance.y >= appearance.y + appearance.height + layout.spacing - 0.5,
                   "the next appearance follows all wrapped examples and captions");
        }
        return { rows: rows.length, height: flow.height, cardHeight: card.height };
    }

    function test_splitButtonAppearanceLayout(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/SplitButtons.qml"));
        tryCompare(component, "status", Component.Ready);
        if (component.status !== Component.Ready)
            fail(component.errorString());
        const page = createTemporaryObject(component, testCase, {width: data.width, height: 700});
        verify(page);
        verify(waitForPolish(page.Window.window), "the initial responsive layout finishes polishing");

        // The appearance matrix remains complete at every responsive breakpoint.
        for (const type of ["filled", "tonal", "elevated", "outlined"]) {
            for (const size of ["extrasmall", "small", "medium", "large", "extralarge"]) {
                verify(findChild(page, "splitButton-" + type + "-" + size));
                verify(findChild(page, "splitButton-caption-" + type + "-" + size));
            }
        }
        const initial = splitButtonAppearanceGeometry(page, data.type);
        if (data.width <= 720)
            verify(initial.rows > 1, "the examples wrap at compact and medium widths");

        page.width = 480;
        verify(waitForPolish(page.Window.window), "the compact responsive layout finishes polishing");
        const narrow = splitButtonAppearanceGeometry(page, data.type);
        verify(narrow.rows > 1, "the compact flow contains multiple rows");
        page.width = 1280;
        verify(waitForPolish(page.Window.window), "the widened responsive layout finishes polishing");
        const wide = splitButtonAppearanceGeometry(page, data.type);
        verify(wide.rows < narrow.rows, "widening uses fewer example rows");
        verify(wide.height < narrow.height, "widening reduces the appearance's height");
        verify(wide.cardHeight < narrow.cardHeight, "the card follows the reduced content height");
        page.width = data.width;
        verify(waitForPolish(page.Window.window), "the restored responsive layout finishes polishing");
        const restored = splitButtonAppearanceGeometry(page, data.type);
        compare(restored.rows, initial.rows);
        verify(Math.abs(restored.height - initial.height) <= 0.5,
               "the original flow height returns after the resize cycle");
        verify(Math.abs(restored.cardHeight - initial.cardHeight) <= 0.5,
               "the original card height returns after the resize cycle");
    }

    function test_splitButtonConstrainedLayout_data() {
        return [
            { tag: "compact", width: 480 },
            { tag: "medium", width: 720 },
            { tag: "large", width: 1280 }
        ];
    }

    function test_splitButtonConstrainedLayout(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/SplitButtons.qml"));
        tryCompare(component, "status", Component.Ready);
        if (component.status !== Component.Ready)
            fail(component.errorString());
        const page = createTemporaryObject(component, testCase, {width: 208, height: 700});
        verify(page);
        wait(0);

        const card = findChild(page, "splitButton-constrainedCard");
        const layout = findChild(page, "splitButton-constrainedLayout");
        const description = findChild(page, "splitButton-constrainedDescription");
        const button = findChild(page, "splitButton-constrained");
        verify(card && layout && description && button);
        tryVerify(() => layout.width > 0 && description.lineCount > 1);
        const narrowWidth = layout.width;
        const narrowHeight = layout.height;
        verify(button.width < button.implicitWidth * 0.65,
               "the button shrinks to the narrow card's available width");

        page.width = data.width;
        tryVerify(() => layout.width > narrowWidth && description.width === layout.width);
        wait(0);

        compare(card.contentItem, layout);
        compare(layout.spacing, MD.Tokens.measurement.space200);
        compare(description.wrapMode, Text.WordWrap);
        verify(!description.truncated, "the full explanation remains visible");
        if (data.width <= 720)
            verify(description.lineCount > 1, "the explanation wraps at compact and medium widths");
        verifyItemContained(description, layout, "constrained explanation");
        verifyItemContained(button, layout, "constrained split button");
        verifyItemContained(layout, card, "constrained content");
        verifyItemContained(description, card.background, "explanation inside the outline");
        verifyItemContained(button, card.background, "split button inside the outline");
        verify(button.y >= description.y + description.height + layout.spacing - 0.5,
               "the button follows the wrapped explanation without overlap");
        verify(Math.abs(button.width - Math.min(layout.width, button.implicitWidth * 0.65)) <= 0.5,
               "the button retains its constrained preferred width");
        verify(Math.abs(card.height - (layout.implicitHeight + card.topPadding + card.bottomPadding)) <= 0.5,
               "the card's height includes both children and their spacing");

        const label = findChild(button, "splitButtonLabel");
        verify(label);
        verify(label.truncated, "the primary action still demonstrates text elision");
        verifyItemContained(button.leadingButton, button, "primary target");
        verifyItemContained(button.trailingButton, button, "secondary target");
        verify(button.leadingButton.x + button.leadingButton.width < button.trailingButton.x,
               "the primary and secondary targets remain distinct");
        compare(button.trailingButton.width,
                Math.max(MD.Tokens.measurement.minimumInteractiveSize,
                         MD.Tokens.splitButton.trailingIconSizeSmall
                         + MD.Tokens.splitButton.trailingButtonLeadingSpaceSmall
                         + MD.Tokens.splitButton.trailingButtonTrailingSpaceSmall));

        page.width = 208;
        tryCompare(layout, "width", narrowWidth);
        tryCompare(layout, "height", narrowHeight);
        verifyItemContained(description, layout, "resized constrained explanation");
        verifyItemContained(button, layout, "resized constrained split button");
    }

    function test_dividerGalleryLayout() {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/Divider.qml"));
        tryCompare(component, "status", Component.Ready);
        if (component.status !== Component.Ready)
            fail(component.errorString());

        const page = createTemporaryObject(component, testCase, {
            width: 480,
            height: 700
        });
        verify(page);

        const horizontalExamples = [
            ["fullWidthHorizontalDividerLabel", "fullWidthHorizontalDivider", "Full-width"],
            ["insetHorizontalDividerLabel", "insetHorizontalDivider", "Inset"],
            ["middleInsetHorizontalDividerLabel", "middleInsetHorizontalDivider", "Middle-inset"]
        ];
        for (const example of horizontalExamples) {
            const label = findChild(page, example[0]);
            const divider = findChild(page, example[1]);
            verify(label);
            verify(divider);
            compare(label.text, example[2]);
            verify(label.x + label.width <= divider.x);
        }

        const row = findChild(page, "verticalDividerRow");
        const fullHeightDivider = findChild(page, "fullHeightVerticalDivider");
        const insetDivider = findChild(page, "insetVerticalDivider");
        const middleInsetDivider = findChild(page, "middleInsetVerticalDivider");
        verify(row);
        verify(fullHeightDivider);
        verify(insetDivider);
        verify(middleInsetDivider);

        verify(row.implicitHeight > MD.Tokens.measurement.space800);
        tryCompare(fullHeightDivider, "height", MD.Tokens.measurement.space800);
        compare(fullHeightDivider.width, MD.Tokens.divider.thickness);
        compare(insetDivider.width, MD.Tokens.divider.thickness);
        compare(middleInsetDivider.width, MD.Tokens.divider.thickness);

        compare(lineForDivider(fullHeightDivider).height, fullHeightDivider.height);
        compare(lineForDivider(insetDivider).height,
                insetDivider.height - MD.Tokens.divider.inset);
        compare(lineForDivider(middleInsetDivider).height,
                middleInsetDivider.height - 2 * MD.Tokens.divider.inset);

        const verticalExamples = [
            ["fullHeightVerticalDividerLabel", "fullHeightVerticalDividerSample", "Full-width"],
            ["insetVerticalDividerLabel", "insetVerticalDividerSample", "Inset"],
            ["middleInsetVerticalDividerLabel", "middleInsetVerticalDividerSample", "Middle-inset"]
        ];
        for (const example of verticalExamples) {
            const label = findChild(page, example[0]);
            const sample = findChild(page, example[1]);
            verify(label);
            verify(sample);
            compare(label.text, example[2]);
            verify(label.y + label.height <= sample.y);
        }
    }

    function lineForDivider(divider) {
        const line = findChild(divider, "dividerLine");
        verify(line);
        return line;
    }
    function test_cardsGallerySectionsStayContained_data() {
        const rows = [];
        for (const width of [480, 600, 720, 839, 840, 960, 1096, 1199, 1200, 1280, 1600]) {
            for (const statusVisible of [false, true])
                rows.push({tag: width + (statusVisible ? "-status" : "-idle"), width, statusVisible});
        }
        return rows;
    }

    function test_cardAnatomyExamples_data() {
        return [{tag: "compact", width: 480}, {tag: "medium", width: 720},
                {tag: "wide", width: 1280}];
    }

    function test_cardAnatomyExamples(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/CardAnatomy.qml"));
        tryCompare(component, "status", Component.Ready);
        const page = createTemporaryObject(component, testCase, {width: data.width, height: 700});
        verify(page);
        verify(waitForPolish(page.Window.window));
        const diagram = findChild(page, "card-anatomy-container");
        verify(diagram instanceof MD.Card);
        compare(diagram.focusPolicy, Qt.NoFocus);
        for (let number = 1; number <= 6; ++number)
            verify(findChild(page, "card-anatomy-callout-" + number));
        for (const part of ["media", "headline", "subhead", "supporting", "actions"])
            verify(findChild(page, "card-anatomy-" + part));
        const concert = findChild(page, "card-concert-example");
        const music = findChild(page, "card-music-example");
        verify(concert && music);
        compare(concert.type, MD.Card.Elevated);
        compare(concert.hasMedia, true);
        tryCompare(findChild(concert, "storyCardMedia"), "status", Image.Ready);
        const mask = findChild(concert, "cardContentMask");
        verify(mask);
        tryCompare(mask, "mappingValid", true);
        verify(concert.height >= findChild(concert, "storyCardMedia").height);
        compare(music.hasMedia, false);
        compare(music.headline, qsTr("Play\nrelaxing songs"));
        findChild(concert, "storyCardPrimaryAction").clicked();
        compare(page.statusText, qsTr("Tickets selected for Glass Souls"));
        findChild(music, "storyCardPrimaryAction").clicked();
        compare(page.statusText, qsTr("Relaxing songs selected"));
        const examples = findChild(page, "card-anatomy-examples");
        for (const card of [concert, music]) {
            const position = card.mapToItem(examples.contentItem, 0, 0);
            verify(position.x + card.width <= examples.availableWidth + 0.5);
        }
    }

    function test_cardCollectionBehaviors_data() { return test_cardAnatomyExamples_data(); }

    function test_cardShowcaseGeometry_data() {
        const rows = [];
        for (const file of ["CardAnatomy.qml", "CardCollections.qml"]) {
            for (const width of [480, 600, 720, 840, 1096, 1280, 1920, 2560])
                rows.push({tag: file + "-" + width, file, width});
        }
        return rows;
    }

    function test_cardShowcaseGeometry(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/" + data.file));
        tryCompare(component, "status", Component.Ready);
        const page = createTemporaryObject(component, testCase, {width: data.width, height: 760});
        verify(page);
        verify(waitForPolish(page.Window.window));
        const names = data.file === "CardAnatomy.qml"
                    ? ["card-anatomy-section", "card-anatomy-examples"]
                    : ["card-collection-controls", "card-collection-section"];
        for (const name of names) {
            const section = findChild(page, name);
            verify(section);
            const point = section.mapToItem(page, 0, 0);
            verify(point.x >= -0.5 && point.x + section.width <= page.width + 0.5,
                   name + " remains within the viewport");
        }
        if (data.file === "CardCollections.qml") {
            const section = findChild(page, "card-collection-section");
            for (const record of page.visibleEntries) {
                const entry = findChild(page, "collection-entry-" + record.uid);
                const position = entry.mapToItem(section.contentItem, 0, 0);
                verify(position.x >= -0.5 && position.x + entry.width <= section.availableWidth + 0.5,
                       record.uid + " remains within the collection");
                const card = findChild(entry, "collection-card-" + record.uid);
                verify(card.width <= card.preferredCardWidth * (card.horizontal ? 2 : 1) + 0.5,
                       "cards do not stretch across an expanded viewport");
            }
        }
    }

    function test_cardStoryHorizontalMirroring() {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/GalleryStoryCard.qml"));
        tryCompare(component, "status", Component.Ready);
        const card = createTemporaryObject(component, testCase, {
            width: 480, headline: "Music", horizontal: true,
            mediaSource: Qt.resolvedUrl("../../../src/gallery/qml/images/concert.png")
        });
        verify(card);
        card.LayoutMirroring.enabled = true;
        card.LayoutMirroring.childrenInherit = true;
        verify(waitForPolish(card.Window.window));
        const media = findChild(card, "storyCardMedia");
        const headline = findChild(card, "storyCardHeadline");
        verify(media.mapToItem(card, 0, 0).x > headline.mapToItem(card, 0, 0).x,
               "RTL places the thumbnail on the logical leading side");
        compare(headline.effectiveHorizontalAlignment, Text.AlignRight);
    }

    function test_cardStoryPhotoClipping() {
        if (!fluidTestGpuImages)
            skip("Requires FLUID_TEST_GPU_IMAGES=1 and a graphical GPU backend");
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/GalleryStoryCard.qml"));
        tryCompare(component, "status", Component.Ready);
        const card = createTemporaryObject(component, testCase, {
            width: 360, headline: "Concert",
            mediaSource: Qt.resolvedUrl("../../../src/gallery/qml/images/concert.png")
        });
        verify(card);
        tryCompare(findChild(card, "storyCardMedia"), "status", Image.Ready);
        tryCompare(findChild(card, "cardContentMask"), "mappingValid", true);
        verify(waitForRendering(card));
        const image = grabImage(card);
        // grabImage samples the window behind the item, so an outside corner is
        // the white test-window background rather than a transparent pixel.
        const corner = image.pixel(0, 0);
        verify(corner.r > 0.99 && corner.g > 0.99 && corner.b > 0.99,
               "photo must not fill the rounded outside corner");
        const inside = image.pixel(image.width / 2, 30);
        verify(inside.a > 0.99 && (inside.r < 0.95 || inside.g < 0.95 || inside.b < 0.95),
               "photo remains visible inside the container");
    }

    function test_cardCollectionBehaviors(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/CardCollections.qml"));
        tryCompare(component, "status", Component.Ready);
        const page = createTemporaryObject(component, testCase, {width: data.width, height: 700});
        verify(page);
        verify(waitForPolish(page.Window.window));
        compare(page.visibleCount, 6);
        const grid = findChild(page, "card-collection-grid");
        verify(grid);
        if (data.width < 840) compare(grid.columns, 1);
        else verify(grid.columns > 1);
        const first = findChild(page, "collection-card-glass");
        verify(first);
        compare(first.horizontal, data.width < 840);
        compare(findChild(first, "cardBackground").elevation, 1);
        const earlier = findChild(page, "collection-earlier-glass");
        compare(earlier.enabled, false);
        tryCompare(earlier.contentItem, "opacity", MD.Tokens.button.disabledLabelTextOpacity);
        findChild(page, "collection-pickup-glass").clicked();
        compare(page.pickedUpId, "glass");
        compare(first.dragged, true);
        compare(findChild(first, "cardBackground").elevation, 8);
        findChild(page, "collection-pickup-glass").clicked();
        compare(first.dragged, false);
        findChild(page, "collection-expand-glass").clicked();
        compare(first.expanded, true);
        verify(findChild(first, "storyCardDetails").visible);
        findChild(page, "collection-expand-glass").clicked();
        compare(first.expanded, false);
        findChild(page, "collection-open-glass").clicked();
        compare(page.selectedEntry.uid, "glass");
        verify(findChild(page, "card-collection-details").visible);
        verify(!findChild(page, "card-collection-section").visible);
        tryCompare(findChild(page, "card-detail-back"), "activeFocus", true);
        findChild(page, "card-detail-back").clicked();
        compare(page.selectedEntry, null);
        tryCompare(findChild(page, "collection-open-glass"), "activeFocus", true);
        findChild(page, "card-filter-live").clicked();
        compare(page.visibleCount, 3);
        for (const record of page.visibleEntries) compare(record.category, "Live");
        findChild(page, "card-sort").clicked();
        compare(page.visibleEntries[0].uid, "city");
        findChild(page, "collection-later-city").clicked();
        compare(page.alphabetical, false);
        compare(page.visibleEntries[0].uid, "glass");
        compare(page.visibleEntries[1].uid, "city");
        findChild(page, "card-reset").clicked();
        tryCompare(page, "visibleCount", 6);
        findChild(page, "collection-later-glass").clicked();
        compare(page.entries[1].uid, "glass");
        findChild(page, "collection-dismiss-glass").clicked();
        compare(page.visibleCount, 5);
        findChild(page, "card-reset").clicked();
        compare(page.visibleCount, 6);
        findChild(page, "card-layout-carousel").clicked();
        verify(waitForPolish(page.Window.window));
        const carousel = findChild(page, "card-collection-carousel");
        verify(carousel.visible);
        verify(carousel.contentWidth > carousel.width);
    }

    function test_cardCollectionChoices() {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/CardCollections.qml"));
        tryCompare(component, "status", Component.Ready);
        const page = createTemporaryObject(component, testCase, {width: 720, height: 760});
        verify(page);
        verify(waitForPolish(page.Window.window));
        for (const mode of ["Adaptive", "Grid", "List", "Carousel"]) {
            const choice = findChild(page, "card-layout-" + mode.toLowerCase());
            mouseClick(choice);
            compare(page.layoutMode, mode);
            mouseClick(choice);
            compare(choice.checked, true, "clicking the active layout retains its selection");
            for (const other of ["Adaptive", "Grid", "List", "Carousel"])
                compare(findChild(page, "card-layout-" + other.toLowerCase()).checked, other === mode);
        }
        for (const category of ["All", "Live", "Chill"]) {
            const choice = findChild(page, "card-filter-" + category.toLowerCase());
            mouseClick(choice);
            compare(page.categoryFilter, category);
            mouseClick(choice);
            compare(choice.checked, true, "clicking the active filter retains its selection");
        }
    }

    function test_cardCollectionGestures() {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/CardCollections.qml"));
        tryCompare(component, "status", Component.Ready);
        const page = createTemporaryObject(component, testCase, {width: 480, height: 760});
        verify(page);
        verify(waitForPolish(page.Window.window));
        let card = findChild(page, "collection-card-glass");
        verify(card);
        mouseDrag(card, 40, 40, card.width / 2, 0, Qt.LeftButton);
        tryCompare(page, "visibleCount", 5);
        verify(!page.entries.some(entry => entry.uid === "glass"));
        page.resetCollection();
        verify(waitForPolish(page.Window.window));
        findChild(page, "collection-pickup-glass").clicked();
        card = findChild(page, "collection-card-glass");
        mouseDrag(card, 40, 40, 0, card.height / 2, Qt.LeftButton);
        tryVerify(() => page.entries[1].uid === "glass");
        compare(page.pickedUpId, "");
        page.layoutMode = "Carousel";
        verify(waitForPolish(page.Window.window));
        const carousel = findChild(page, "card-collection-carousel");
        card = findChild(page, "collection-card-relax");
        verify(card);
        const count = page.visibleCount;
        mouseDrag(carousel, carousel.width - 40, 40, -160, 0, Qt.LeftButton);
        tryVerify(() => carousel.contentX > 0);
        compare(page.visibleCount, count);
    }

    function test_cardsGalleryCollectionGaps_data() {
        return [{tag: "compact", width: 480}, {tag: "expanded", width: 960},
                {tag: "wide", width: 1280}];
    }

    function test_cardsGalleryCollectionGaps(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/Cards.qml"));
        tryCompare(component, "status", Component.Ready);
        const page = createTemporaryObject(component, testCase, {width: data.width, height: 700});
        verify(page);
        verify(waitForPolish(page.Window.window));
        for (const name of ["cards-passive-collection", "cards-actionable-collection",
                            "cards-media-collection", "cards-direction-collection"]) {
            const collection = findChild(page, name);
            verify(collection, name);
            const cards = collection.children.filter(item => item instanceof MD.Card
                                                            || item instanceof MD.CardDelegate);
            verify(cards.length >= 2, name + " contains adjacent cards");
            for (let index = 1; index < cards.length; ++index) {
                const previous = cards[index - 1];
                const current = cards[index];
                const horizontalGap = current.x - previous.x - previous.width;
                if (Math.abs(current.y - previous.y) < 0.5) {
                    fuzzyCompare(horizontalGap, 8, 0.5, name + " horizontal edge gap");
                } else {
                    let rowBottom = previous.y + previous.height;
                    for (let preceding = index - 2; preceding >= 0; --preceding) {
                        if (Math.abs(cards[preceding].y - previous.y) >= 0.5)
                            break;
                        rowBottom = Math.max(rowBottom,
                                             cards[preceding].y + cards[preceding].height);
                    }
                    const rowGap = current.y - rowBottom;
                    verify(rowGap >= -0.5 && rowGap <= 8.5,
                           name + " wrapped row gap is at most 8dp");
                }
            }
        }
    }

    function test_cardsGallerySectionsStayContained(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/Cards.qml"));
        tryCompare(component, "status", Component.Ready);
        const page = createTemporaryObject(component, testCase, {width: data.width, height: 700});
        verify(page);
        verify(waitForPolish(page.Window.window));
        if (data.statusVisible)
            findChild(page, "cards-drag-alternative").clicked();
        verify(waitForPolish(page.Window.window));
        function verifySections() {
            const rectangles = [];
            for (const name of ["cards-passive-variants", "cards-actionable-variants",
                                "cards-media-composition", "cards-responsive-width",
                                "cards-composition-directions", "cards-application-behavior",
                                "cards-theme-switch", "cards-status"]) {
                const item = findChild(page, name);
                verify(item, name);
                if (!item.visible)
                    continue;
                const position = item.mapToItem(page, 0, 0);
                verify(position.x >= -0.5, name + " starts inside the page");
                verify(position.x + item.width <= page.width + 0.5,
                       name + " exceeds page width " + page.width + ": x=" + position.x
                       + ", width=" + item.width);
                for (const other of rectangles) {
                    const overlapX = Math.min(position.x + item.width, other.x + other.width)
                                   - Math.max(position.x, other.x);
                    const overlapY = Math.min(position.y + item.height, other.y + other.height)
                                   - Math.max(position.y, other.y);
                    verify(overlapX <= 0.5 || overlapY <= 0.5,
                           name + " overlaps " + other.name);
                }
                rectangles.push({name, x: position.x, y: position.y,
                                 width: item.width, height: item.height});
            }
        }
        verifySections();
        for (const width of [600, 840, 1200, data.width]) {
            page.width = width;
            verify(waitForPolish(page.Window.window));
            verifySections();
        }
    }

    function test_cardsGalleryExamples_data() {
        return [{tag: "compact", width: 480}, {tag: "wide", width: 1280}];
    }

    function test_cardsGalleryExamples(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/Cards.qml"));
        tryCompare(component, "status", Component.Ready);
        verify(component.status === Component.Ready, component.errorString());
        const page = createTemporaryObject(component, testCase, {width: data.width, height: 700});
        verify(page);
        verify(waitForPolish(page.Window.window), "the initial card layout finishes polishing");
        compare(findChild(page, "galleryPageHeadline").text, qsTr("Cards"));
        for (const variant of [{name: "filled", type: MD.Card.Filled},
                               {name: "elevated", type: MD.Card.Elevated},
                               {name: "outlined", type: MD.Card.Outlined}]) {
            const passive = findChild(page, "cards-" + variant.name + "-passive");
            const actionable = findChild(page, "cards-" + variant.name + "-actionable");
            verify(passive && actionable);
            compare(passive.type, variant.type);
            compare(passive.focusPolicy, Qt.NoFocus);
            compare(passive.leftPadding, 16);
            compare(passive.rightPadding, 16);
            compare(passive.topPadding, 16);
            compare(passive.bottomPadding, 16);
            compare(actionable.type, variant.type);
            compare(actionable.focusPolicy, Qt.StrongFocus);
            verify(actionable.text.length > 0);
            tryVerify(() => passive.width > 0 && passive.height > 0
                      && actionable.width > 0 && actionable.height > 0);
            actionable.clicked();
            verify(findChild(page, "cards-status").text.length > 0);
        }
        const disabled = findChild(page, "cards-disabled");
        const media = findChild(page, "cards-fullbleed");
        const dragged = findChild(page, "cards-dragged-preview");
        const alternative = findChild(page, "cards-drag-alternative");
        const rtl = findChild(page, "cards-rtl");
        const responsive = findChild(page, "cards-responsive-card");
        verify(disabled && media && dragged && alternative && rtl && responsive);
        const dragSection = findChild(page, "cards-application-behavior");
        const explanation = findChild(page, "cards-drag-explanation");
        verify(dragSection && explanation);
        function verifyDragContainment() {
            for (const item of [dragged, explanation]) {
                const position = item.mapToItem(dragSection.contentItem, 0, 0);
                verify(position.x >= -0.5, item.objectName + " starts inside its section");
                verify(position.x + item.width <= dragSection.availableWidth + 0.5,
                       item.objectName + " ends inside its section");
            }
        }
        verifyDragContainment();
        compare(disabled.enabled, false);
        compare(media.leftPadding, 0);
        compare(media.rightPadding, 0);
        compare(media.topPadding, 0);
        compare(media.bottomPadding, 0);
        compare(dragged.dragged, true);
        compare(dragged.focusPolicy, Qt.NoFocus);
        const visual = findChild(dragged, "cardBackground");
        verify(visual);
        compare(visual.elevation, 8);
        compare(rtl.LayoutMirroring.enabled, true);
        alternative.clicked();
        compare(findChild(page, "cards-status").text, qsTr("Move action selected"));
        tryVerify(() => responsive.width > 0 && responsive.width < page.width);
        const width = responsive.width;
        page.width = data.width === 480 ? 1280 : 480;
        verify(waitForPolish(page.Window.window), "the resized card layout finishes polishing");
        tryVerify(() => data.width === 480 ? responsive.width > width : responsive.width < width);
        verifyDragContainment();

        const inheritedToggle = findChild(page, "cards-inherited-theme");
        const localToggle = findChild(page, "cards-local-theme");
        const localCard = findChild(page, "cards-runtime-theme-card");
        const inheritedCard = findChild(page, "cards-filled-passive");
        verify(inheritedToggle && localToggle && localCard && inheritedCard);
        const canvas = findChild(page, "cards-theme-canvas");
        const themeSection = findChild(page, "cards-theme-switch");
        verify(canvas && themeSection);
        function verifyCanvasColor() {
            for (const channel of ["r", "g", "b", "a"])
                fuzzyCompare(canvas.color[channel], page.MD.Style.surfaceColor[channel], 0.005,
                             "gallery canvas follows the inherited surface " + channel);
        }
        verifyCanvasColor();
        inheritedToggle.checked = true;
        inheritedToggle.toggled();
        tryCompare(inheritedCard.MD.Style, "theme", MD.Style.Dark);
        compare(themeSection.MD.Style.theme, MD.Style.Dark);
        verifyCanvasColor();
        compare(localCard.MD.Style.theme, MD.Style.Light);
        localToggle.checked = true;
        localToggle.toggled();
        tryCompare(localCard.MD.Style, "theme", MD.Style.Dark);
        inheritedToggle.checked = false;
        inheritedToggle.toggled();
        tryCompare(inheritedCard.MD.Style, "theme", MD.Style.Light);
        compare(themeSection.MD.Style.theme, MD.Style.Light);
        verifyCanvasColor();
        compare(localCard.MD.Style.theme, MD.Style.Dark);
    }

    function test_badgeGalleryBoundState_data() {
        return [{tag: "compact", width: 480}, {tag: "medium", width: 720},
                {tag: "large", width: 1280}];
    }

    function test_badgeGalleryBoundState(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/Badges.qml"));
        tryCompare(component, "status", Component.Ready);
        verify(component.status === Component.Ready, component.errorString());
        const page = createTemporaryObject(component, testCase, {width: data.width, height: 700});
        verify(page);
        const action = findChild(page, "badge-unread-count-action");
        const toggle = findChild(page, "badge-unread-count-toggle");
        const destination = findChild(page, "badge-updates-destination");
        const reset = findChild(page, "badge-updates-reset");
        verify(action && toggle && destination && reset);
        compare(action.badgeContent, 12);
        compare(action.Accessible.name, "Inbox, 12 unread messages");
        toggle.checked = false;
        compare(action.badgeContent, "");
        compare(action.Accessible.name, "Inbox");
        toggle.checked = true;
        compare(action.badgeContent, 12);
        verify(destination.badgeNotification);
        destination.clicked();
        compare(page.updatesUnread, false);
        compare(destination.badgeNotification, false);
        compare(destination.Accessible.name, "Updates");
        reset.checked = true;
        reset.toggled();
        compare(page.updatesUnread, true);
        compare(destination.badgeNotification, true);
        verify(destination.Accessible.name.length > destination.text.length);
    }

    function test_badgeGalleryComposition_data() {
        return test_badgeGalleryBoundState_data();
    }

    function badgeAppBarActionDelegate(item, action) {
        if (item.actionData !== undefined && item.actionData === action)
            return item;
        for (const child of item.children) {
            const match = badgeAppBarActionDelegate(child, action);
            if (match)
                return match;
        }
        return null;
    }

    function test_badgeGalleryComposition(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../../src/gallery/qml/Badges.qml"));
        tryCompare(component, "status", Component.Ready);
        verify(component.status === Component.Ready, component.errorString());
        const page = createTemporaryObject(component, testCase, {width: data.width, height: 700});
        verify(page);
        const wideBar = findChild(page, "badge-app-bar-wide");
        const narrowBar = findChild(page, "badge-app-bar-narrow");
        verify(wideBar && narrowBar);
        tryVerify(() => wideBar.width > 0 && narrowBar.width > 0
                  && wideBar.height > 0 && narrowBar.height > 0);
        tryVerify(() => narrowBar.mapToItem(page, 0, 0).y
                  >= wideBar.mapToItem(page, 0, 0).y + wideBar.height + page.sectionSpacing);
        tryCompare(wideBar.visibleActions, "length", 2);
        tryCompare(narrowBar.visibleActions, "length", 1);
        for (const sample of [{bar: wideBar, action: page.searchAction},
                              {bar: wideBar, action: page.unreadAction},
                              {bar: narrowBar, action: page.narrowUnreadAction}]) {
            const delegate = badgeAppBarActionDelegate(sample.bar, sample.action);
            verify(delegate);
            tryVerify(() => delegate.visible && delegate.loadedAction !== null);
            const host = delegate.loadedAction;
            const badge = findChild(host, "iconButtonBadge");
            verify(host.visible && badge && badge.visible);
            compare(badge.effectiveVariant, MD.Badge.Small);
            compare(badge.width, MD.Tokens.badge.size);
            compare(badge.height, MD.Tokens.badge.size);
            compare(badge.displayText, "");
            verify(host.Accessible.name.length > host.text.length);
        }

        const mailTab = findChild(page, "badge-mail-tab");
        const activityTab = findChild(page, "badge-activity-tab");
        const icon = findChild(page, "badge-mail-tab-icon");
        const mailLabel = findChild(page, "badge-mail-tab-label");
        const overlay = findChild(page, "badge-mail-tab-overlay");
        const activityLabel = findChild(page, "badge-activity-tab-label");
        const trailing = findChild(page, "badge-activity-tab-trailing");
        verify(mailTab && activityTab && icon && mailLabel && overlay && activityLabel && trailing);
        for (const item of [mailTab, activityTab, icon, mailLabel, overlay, activityLabel, trailing]) {
            verify(item.visible);
            tryVerify(() => item.width > 0 && item.height > 0);
        }
        verify(mailTab.x + mailTab.width <= activityTab.x);
        compare(overlay.target, icon);
        compare(overlay.x, icon.x + icon.width - MD.Tokens.badge.horizontalOffset);
        compare(overlay.y, icon.y + MD.Tokens.badge.verticalOffset - overlay.height);
        compare(overlay.effectiveVariant, MD.Badge.Small);
        compare(trailing.effectiveVariant, MD.Badge.Large);
        compare(trailing.displayText, "4");
        tryCompare(trailing, "x", activityLabel.x + activityLabel.width + page.compactSpacing);

        compare(mailTab.Accessible.name, "Mail, " + qsTr("New notification"));
        compare(activityTab.Accessible.name, "Activity, " + trailing.accessibleDescription);
        compare(trailing.accessibleDescription, Number(4).toLocaleString(trailing.locale, 'f', 0));
        for (const item of [icon, mailLabel, overlay, activityLabel, trailing])
            verify(item.Accessible.ignored);
        for (const badge of [overlay, trailing])
            compare(badge.focusPolicy, Qt.NoFocus);

        overlay.accessibleDescription = "Unread mail";
        compare(mailTab.Accessible.name, "Mail, Unread mail");
        overlay.visible = false;
        compare(mailTab.Accessible.name, "Mail");
        overlay.accessibleDescription = "New mail while hidden";
        compare(mailTab.Accessible.name, "Mail");
        overlay.visible = true;
        compare(mailTab.Accessible.name, "Mail, New mail while hidden");

        trailing.visible = false;
        compare(activityTab.Accessible.name, "Activity");
        trailing.text = "Updated";
        compare(activityTab.Accessible.name, "Activity");
        trailing.visible = true;
        compare(trailing.displayText, "Upd…");
        compare(activityTab.Accessible.name, "Activity, Updated");

        mailTab.checked = false;
        activityTab.checked = false;
        mailTab.Accessible.pressAction();
        verify(mailTab.checked);
        activityTab.Accessible.pressAction();
        verify(activityTab.checked);
        verify(!mailTab.checked);
        mailTab.enabled = false;
        mailTab.Accessible.pressAction();
        verify(!mailTab.checked);
        verify(activityTab.checked);
    }

}
