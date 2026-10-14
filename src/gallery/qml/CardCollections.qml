// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Fluid as MD

GalleryPage {
    id: page
    headline: qsTr("Card collections")
    description: qsTr("Collections share one resting elevation. Filtering and sorting sit outside the collection. Compact screens use horizontal cards in a list; larger screens use vertical cards in multiple columns. Expansion, navigation, swipe, and movement are owned by this example.")

    property string layoutMode: "Adaptive"
    property string categoryFilter: "All"
    property bool alphabetical: false
    property var entries: initialEntries()
    property var expandedIds: []
    property string pickedUpId: ""
    property var selectedEntry: null
    property Item returnFocusItem: null
    property string statusText: ""
    readonly property url concertImage: Qt.resolvedUrl("images/concert.png")
    readonly property real cardGap: MD.Tokens.measurement.space100
    readonly property real preferredCardWidth: MD.Tokens.measurement.space900 * 5
    readonly property real minimumColumnWidth: MD.Tokens.measurement.space800 * 5
    readonly property bool compactCards: page.breakpoint < MD.Breakpoints.Expanded
    readonly property var visibleEntries: {
        const result = entries.filter(entry => categoryFilter === "All" || entry.category === categoryFilter);
        if (alphabetical)
            result.sort((left, right) => left.title.localeCompare(right.title));
        return result;
    }
    readonly property int visibleCount: visibleEntries.length

    Rectangle {
        parent: page
        z: -1
        anchors.fill: parent
        color: page.MD.Style.surfaceColor
    }

    function initialEntries() {
        return [
            {uid: "glass", title: qsTr("Glass Souls’ World Tour"), category: "Live", subhead: qsTr("Friday · Riverside stage"), summary: qsTr("An evening of live music under the open sky."), details: qsTr("Doors open at 18:00. Bring your ticket and enjoy the sunset before the first set. Step-free access is available at the main entrance.")},
            {uid: "relax", title: qsTr("Relaxing songs"), category: "Chill", subhead: qsTr("A mix from your favorites"), summary: qsTr("Slow down with a handpicked collection of familiar tracks."), details: qsTr("This collection combines acoustic favorites and ambient sounds. Choose a comfortable volume and take a moment for yourself.")},
            {uid: "jazz", title: qsTr("Sunset jazz"), category: "Live", subhead: qsTr("Saturday · Garden stage"), summary: qsTr("Jazz, warm lights, and a relaxed atmosphere."), details: qsTr("The garden stage opens an hour before the performance. Seating is unreserved and refreshments are available nearby.")},
            {uid: "dream", title: qsTr("Dreamwave"), category: "Chill", subhead: qsTr("New discoveries"), summary: qsTr("Discover a softer soundtrack for the end of the day."), details: qsTr("Explore atmospheric tracks from new artists. Save your favorites to revisit them later.")},
            {uid: "city", title: qsTr("City ensemble"), category: "Live", subhead: qsTr("Sunday · Main stage"), summary: qsTr("A shared afternoon of rhythm and melody."), details: qsTr("Local musicians meet on the main stage for a special collaborative performance. The event welcomes listeners of all ages.")},
            {uid: "quiet", title: qsTr("Quiet moments"), category: "Chill", subhead: qsTr("Made for your downtime"), summary: qsTr("A few calm songs to accompany an unhurried day."), details: qsTr("A short mix for reading, resting, or simply taking a break. Play it from the beginning or choose a favorite track.")}
        ];
    }
    function toggleExpanded(uid) {
        expandedIds = expandedIds.includes(uid) ? expandedIds.filter(value => value !== uid) : expandedIds.concat([uid]);
    }
    function dismiss(uid) {
        entries = entries.filter(entry => entry.uid !== uid);
        if (pickedUpId === uid) pickedUpId = "";
        statusText = qsTr("Card dismissed. Reset the collection to restore it.");
    }
    function move(uid, step) {
        const visible = visibleEntries;
        const position = visible.findIndex(entry => entry.uid === uid);
        const target = position + step;
        if (position < 0 || target < 0 || target >= visible.length) return;
        const neighbor = visible[target].uid;
        const result = alphabetical ? entries.slice().sort((left, right) => left.title.localeCompare(right.title))
                                    : entries.slice();
        const from = result.findIndex(entry => entry.uid === uid);
        const to = result.findIndex(entry => entry.uid === neighbor);
        const moved = result.splice(from, 1)[0];
        result.splice(to, 0, moved);
        alphabetical = false;
        entries = result;
        pickedUpId = "";
        statusText = step < 0 ? qsTr("Card moved earlier") : qsTr("Card moved later");
    }
    function resetCollection() {
        entries = initialEntries(); expandedIds = []; pickedUpId = "";
        selectedEntry = null; alphabetical = false; categoryFilter = "All";
        statusText = qsTr("Collection restored");
    }
    function openDetail(record, action) {
        returnFocusItem = action;
        selectedEntry = record;
        pickedUpId = "";
        statusText = qsTr("Detail view opened");
        detailBack.forceActiveFocus(Qt.TabFocusReason);
    }
    function closeDetail() {
        selectedEntry = null;
        if (returnFocusItem)
            returnFocusItem.forceActiveFocus(Qt.TabFocusReason);
        returnFocusItem = null;
    }

    GalleryCard {
        objectName: "card-collection-controls"
        visible: page.selectedEntry === null
        gridColumns: page.columns
        fullWidth: true
        title: qsTr("Layout, filtering, and sorting")
        Column {
            width: parent.width
            spacing: page.cardGap
            Flow {
                width: parent.width
                spacing: page.cardGap
                Repeater {
                    model: ["Adaptive", "Grid", "List", "Carousel"]
                    MD.Button {
                        required property string modelData
                        objectName: "card-layout-" + modelData.toLowerCase()
                        text: modelData === "Adaptive" ? qsTr("Adaptive") : modelData === "Grid" ? qsTr("Grid") : modelData === "List" ? qsTr("List") : qsTr("Carousel")
                        checkable: true
                        autoExclusive: true
                        checked: page.layoutMode === modelData
                        type: MD.Button.Type.Tonal
                        onClicked: page.layoutMode = modelData
                    }
                }
            }
            Flow {
                width: parent.width
                spacing: page.cardGap
                Repeater {
                    model: ["All", "Live", "Chill"]
                    MD.Button {
                        required property string modelData
                        objectName: "card-filter-" + modelData.toLowerCase()
                        text: modelData === "All" ? qsTr("All cards") : modelData === "Live" ? qsTr("Live music") : qsTr("Chill mixes")
                        checkable: true
                        autoExclusive: true
                        checked: page.categoryFilter === modelData
                        type: MD.Button.Type.Outlined
                        onClicked: page.categoryFilter = modelData
                    }
                }
                MD.Button {
                    objectName: "card-sort"
                    text: qsTr("Sort A–Z")
                    checkable: true
                    checked: page.alphabetical
                    type: MD.Button.Type.Outlined
                    onClicked: page.alphabetical = !page.alphabetical
                }
                MD.Button {
                    objectName: "card-reset"
                    text: qsTr("Reset collection")
                    type: MD.Button.Type.Text
                    onClicked: page.resetCollection()
                }
            }
            MD.Label {
                objectName: "card-collection-summary"
                width: parent.width
                text: qsTr("%1 cards · %2").arg(page.visibleCount).arg(page.compactCards && page.layoutMode === "Adaptive" ? qsTr("compact horizontal list") : page.layoutMode === "Adaptive" ? qsTr("adaptive columns") : page.layoutMode)
                color: page.MD.Style.onSurfaceVariantColor
                wrapMode: Text.WordWrap
            }
        }
    }

    component CollectionEntry: Item {
        id: entry
        required property var record
        required property int viewIndex
        required property bool horizontalCard
        implicitWidth: page.preferredCardWidth
        implicitHeight: story.implicitHeight
        z: gesture.active ? 1 : 0
        objectName: "collection-entry-" + record.uid
        GalleryStoryCard {
            id: story
            objectName: "collection-card-" + entry.record.uid
            width: entry.width
            type: MD.Card.Elevated
            mediaSource: entry.record.category === "Live" ? page.concertImage : ""
            headline: entry.record.title
            subhead: entry.record.subhead
            supportingText: entry.record.summary
            horizontal: entry.horizontalCard
            expanded: page.expandedIds.includes(entry.record.uid)
            detailText: entry.record.details
            dragged: page.pickedUpId === entry.record.uid
                     || gesture.active && Math.abs(y) > Math.abs(x)
            Behavior on x { enabled: !gesture.active; NumberAnimation { duration: MD.Tokens.motion.duration.short4 } }
            Behavior on y { enabled: !gesture.active; NumberAnimation { duration: MD.Tokens.motion.duration.short4 } }
            footerComponent: Component {
                Flow {
                    width: parent.width
                    spacing: page.cardGap
                    MD.Button {
                        id: openAction
                        objectName: "collection-open-" + entry.record.uid
                        text: qsTr("Open")
                        type: MD.Button.Type.Filled
                        onClicked: page.openDetail(entry.record, openAction)
                    }
                    MD.Button {
                        objectName: "collection-expand-" + entry.record.uid
                        text: story.expanded ? qsTr("Collapse") : qsTr("Expand")
                        type: MD.Button.Type.Outlined
                        onClicked: page.toggleExpanded(entry.record.uid)
                    }
                    MD.Button {
                        objectName: "collection-dismiss-" + entry.record.uid
                        text: qsTr("Dismiss")
                        type: MD.Button.Type.Text
                        onClicked: page.dismiss(entry.record.uid)
                    }
                    MD.Button {
                        objectName: "collection-pickup-" + entry.record.uid
                        text: page.pickedUpId === entry.record.uid ? qsTr("Put down") : qsTr("Pick up")
                        type: MD.Button.Type.Text
                        onClicked: page.pickedUpId = page.pickedUpId === entry.record.uid ? "" : entry.record.uid
                    }
                    MD.Button {
                        objectName: "collection-earlier-" + entry.record.uid
                        text: qsTr("Earlier")
                        enabled: entry.viewIndex > 0
                        type: MD.Button.Type.Text
                        onClicked: page.move(entry.record.uid, -1)
                    }
                    MD.Button {
                        objectName: "collection-later-" + entry.record.uid
                        text: qsTr("Later")
                        enabled: entry.viewIndex < page.visibleCount - 1
                        type: MD.Button.Type.Text
                        onClicked: page.move(entry.record.uid, 1)
                    }
                }
            }
        }
        DragHandler {
            id: gesture
            target: story
            enabled: page.layoutMode !== "Carousel"
            xAxis.enabled: page.pickedUpId !== entry.record.uid
            yAxis.enabled: page.pickedUpId === entry.record.uid
            onActiveChanged: {
                if (active) return;
                const horizontal = story.x;
                const vertical = story.y;
                story.x = 0; story.y = 0;
                if (Math.abs(horizontal) > entry.width / 3 && Math.abs(horizontal) > Math.abs(vertical))
                    page.dismiss(entry.record.uid);
                else if (Math.abs(vertical) > entry.height / 3)
                    page.move(entry.record.uid, vertical < 0 ? -1 : 1);
            }
        }
    }

    GalleryCard {
        id: collectionSection
        objectName: "card-collection-section"
        visible: page.selectedEntry === null
        gridColumns: page.columns
        fullWidth: true
        title: qsTr("A coplanar collection")
        Column {
            width: parent.width
            spacing: page.contentSpacing
            GridLayout {
                id: collectionGrid
                objectName: "card-collection-grid"
                width: Math.min(parent.width, columns * (horizontalCards ? page.preferredCardWidth * 2 : page.preferredCardWidth)
                                + (columns - 1) * page.cardGap)
                x: (parent.width - width) / 2
                visible: page.layoutMode !== "Carousel"
                readonly property bool horizontalCards: page.layoutMode === "List"
                                                        || page.layoutMode === "Adaptive" && page.compactCards
                columns: page.layoutMode === "List" || page.layoutMode === "Adaptive" && page.compactCards
                         ? 1 : Math.max(1, Math.min(3, Math.floor((parent.width + page.cardGap)
                                                               / (page.minimumColumnWidth + page.cardGap))))
                columnSpacing: page.cardGap
                rowSpacing: page.cardGap
                uniformCellWidths: true
                Repeater {
                    model: page.layoutMode === "Carousel" ? [] : page.visibleEntries
                    CollectionEntry {
                        required property var modelData
                        required property int index
                        record: modelData
                        viewIndex: index
                        horizontalCard: collectionGrid.horizontalCards
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.alignment: Qt.AlignTop
                    }
                }
            }
            Flickable {
                id: carousel
                objectName: "card-collection-carousel"
                width: parent.width
                height: carouselRow.implicitHeight + page.cardGap * 2
                visible: page.layoutMode === "Carousel"
                contentWidth: carouselRow.implicitWidth + page.cardGap * 2
                contentHeight: height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.HorizontalFlick
                Row {
                    id: carouselRow
                    x: page.cardGap
                    y: page.cardGap
                    spacing: page.cardGap
                    Repeater {
                        model: page.layoutMode === "Carousel" ? page.visibleEntries : []
                        CollectionEntry {
                            required property var modelData
                            required property int index
                            record: modelData
                            viewIndex: index
                            horizontalCard: false
                            width: Math.min(page.preferredCardWidth, Math.max(0, carousel.width - page.cardGap * 2))
                        }
                    }
                }
            }
            MD.Label {
                width: parent.width
                text: qsTr("Swipe one card horizontally to dismiss it. Choose Pick up, then drag vertically to move it one position. Dismiss, Earlier, and Later provide equivalent button actions. The carousel scrolls horizontally; reset restores dismissed cards.")
                color: page.MD.Style.onSurfaceVariantColor
                wrapMode: Text.WordWrap
            }
        }
    }

    GalleryCard {
        objectName: "card-collection-details"
        gridColumns: page.columns
        fullWidth: true
        visible: page.selectedEntry !== null
        title: qsTr("Detail view")
        Column {
            width: parent.width
            spacing: page.contentSpacing
            MD.Button {
                id: detailBack
                objectName: "card-detail-back"
                text: qsTr("Back to collection")
                type: MD.Button.Type.Text
                onClicked: page.closeDetail()
            }
            GalleryStoryCard {
                objectName: "card-detail-content"
                width: Math.min(implicitWidth, parent.width)
                headline: page.selectedEntry ? page.selectedEntry.title : ""
                subhead: page.selectedEntry ? page.selectedEntry.subhead : ""
                supportingText: page.selectedEntry ? page.selectedEntry.details : ""
                mediaSource: page.selectedEntry && page.selectedEntry.category === "Live" ? page.concertImage : ""
            }
        }
    }
    MD.Label {
        objectName: "card-collection-status"
        Layout.columnSpan: page.columns
        Layout.fillWidth: true
        text: page.statusText
        visible: text.length > 0
        color: page.MD.Style.onSurfaceColor
        wrapMode: Text.WordWrap
    }
}
