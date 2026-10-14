// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Fluid as MD

GalleryPage {
    id: page
    headline: qsTr("Card anatomy")
    description: qsTr("The container is the only required element. Media, headline, subhead, supporting text, and actions are optional compositions. Examples follow the Material 3 cards guidance.")
    property string statusText: ""
    readonly property url concertImage: Qt.resolvedUrl("images/concert.png")
    readonly property real cardGap: MD.Tokens.measurement.space100
    readonly property real textPadding: MD.Tokens.measurement.space200
    readonly property real calloutGutter: MD.Tokens.measurement.space400
    readonly property real calloutSize: MD.Tokens.measurement.space300

    Rectangle {
        parent: page
        z: -1
        anchors.fill: parent
        color: page.MD.Style.surfaceColor
    }

    component Callout: Item {
        id: marker
        required property int number
        required property real targetX
        required property real targetY
        required property bool trailing
        objectName: "card-anatomy-callout-" + number
        width: page.calloutSize
        height: width
        x: trailing ? diagram.width - width : 0
        y: targetY - height / 2
        readonly property real lineLength: Math.max(0, trailing ? x - targetX : targetX - x - width)
        Rectangle {
            x: marker.trailing ? -marker.lineLength : marker.width
            y: marker.height / 2
            width: marker.lineLength
            height: MD.Tokens.divider.thickness
            color: page.MD.Style.onSurfaceVariantColor
        }
        Rectangle {
            x: marker.trailing ? -marker.lineLength - width / 2 : marker.width + marker.lineLength - width / 2
            y: (marker.height - height) / 2
            width: page.cardGap
            height: width
            radius: width / 2
            color: page.MD.Style.surfaceColor
            border.width: MD.Tokens.divider.thickness
            border.color: page.MD.Style.onSurfaceVariantColor
        }
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: page.MD.Style.inverseSurfaceColor
            MD.Label {
                anchors.centerIn: parent
                text: marker.number
                color: page.MD.Style.inverseOnSurfaceColor
                typescale: MD.Tokens.typescale.labelLarge
            }
        }
    }

    GalleryCard {
        objectName: "card-anatomy-section"
        gridColumns: page.columns
        fullWidth: true
        title: qsTr("Anatomy")

        GridLayout {
            width: parent.width
            columns: page.breakpoint >= MD.Breakpoints.Expanded ? 2 : 1
            columnSpacing: page.contentSpacing
            rowSpacing: page.contentSpacing

            Item {
                id: diagram
                objectName: "card-anatomy-diagram"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: page.calloutGutter * 16
                Layout.maximumWidth: page.calloutGutter * 16
                implicitHeight: anatomyCard.implicitHeight + page.textPadding * 2

                MD.Card {
                    id: anatomyCard
                    objectName: "card-anatomy-container"
                    type: MD.Card.Elevated
                    x: page.calloutGutter
                    y: page.textPadding
                    width: Math.max(0, diagram.width - page.calloutGutter * 2)
                    padding: 0

                    Column {
                        width: parent.width
                        spacing: 0
                        Rectangle {
                            id: mediaBlock
                            objectName: "card-anatomy-media"
                            width: parent.width
                            height: width * 2 / 5
                            color: page.MD.Style.primaryContainerColor
                        }
                        Item {
                            width: parent.width
                            implicitHeight: anatomyText.implicitHeight + page.textPadding * 2
                            ColumnLayout {
                                id: anatomyText
                                x: page.textPadding
                                y: page.textPadding
                                width: parent.width - page.textPadding * 2
                                spacing: page.cardGap
                                MD.Label {
                                    id: anatomyHeadline
                                    objectName: "card-anatomy-headline"
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    text: qsTr("Headline")
                                    horizontalAlignment: Text.AlignLeft
                                    typescale: MD.Tokens.typescale.headlineMedium
                                    color: anatomyCard.contentColor
                                }
                                MD.Label {
                                    id: anatomySubhead
                                    objectName: "card-anatomy-subhead"
                                    Layout.fillWidth: true
                                    text: qsTr("Subhead")
                                    horizontalAlignment: Text.AlignLeft
                                    typescale: MD.Tokens.typescale.titleMedium
                                    color: anatomyCard.contentColor
                                }
                                MD.Label {
                                    id: anatomySupporting
                                    objectName: "card-anatomy-supporting"
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.topMargin: page.textPadding
                                    text: qsTr("Explain more about the topic shown in the headline and subhead through supporting text.")
                                    horizontalAlignment: Text.AlignLeft
                                    typescale: MD.Tokens.typescale.bodyMedium
                                    color: page.MD.Style.onSurfaceVariantColor
                                    wrapMode: Text.WordWrap
                                }
                                RowLayout {
                                    id: anatomyActions
                                    objectName: "card-anatomy-actions"
                                    Layout.fillWidth: true
                                    Layout.topMargin: page.textPadding
                                    spacing: page.cardGap
                                    Item { Layout.fillWidth: true }
                                    MD.Button {
                                        text: qsTr("Action")
                                        type: MD.Button.Type.Outlined
                                        onClicked: page.statusText = qsTr("Secondary action selected")
                                    }
                                    MD.Button {
                                        text: qsTr("Action")
                                        type: MD.Button.Type.Filled
                                        onClicked: page.statusText = qsTr("Primary action selected")
                                    }
                                }
                            }
                        }
                    }
                }
                Callout { number: 1; trailing: false; targetX: anatomyCard.x; targetY: anatomyCard.y + mediaBlock.height / 2 }
                Callout { number: 2; trailing: true; targetX: anatomyCard.x + anatomyCard.width; targetY: anatomyCard.y + mediaBlock.height - page.textPadding }
                Callout { number: 3; trailing: true; targetX: anatomyCard.x + anatomyCard.width - page.textPadding; targetY: anatomyCard.y + mediaBlock.height + page.textPadding + anatomyActions.y + anatomyActions.height / 2 }
                Callout { number: 4; trailing: false; targetX: anatomyCard.x + page.textPadding; targetY: anatomyCard.y + mediaBlock.height + page.textPadding + anatomySupporting.y + anatomySupporting.height / 2 }
                Callout { number: 5; trailing: false; targetX: anatomyCard.x + page.textPadding; targetY: anatomyCard.y + mediaBlock.height + page.textPadding + anatomySubhead.y + anatomySubhead.height / 2 }
                Callout { number: 6; trailing: false; targetX: anatomyCard.x + page.textPadding; targetY: anatomyCard.y + mediaBlock.height + page.textPadding + anatomyHeadline.y + anatomyHeadline.height / 2 }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignTop
                spacing: page.contentSpacing
                Repeater {
                    model: [qsTr("1. Container — holds every element and defines shape and elevation."),
                            qsTr("2. Media — an optional photo, thumbnail, illustration, or video."),
                            qsTr("3. Actions — buttons, icon buttons, links, or selection controls."),
                            qsTr("4. Supporting text — additional information about the topic."),
                            qsTr("5. Subhead — a byline, category, or location."),
                            qsTr("6. Headline — the subject of the card.")]
                    MD.Label {
                        required property string modelData
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: modelData
                        typescale: MD.Tokens.typescale.bodyLarge
                        color: page.MD.Style.onSurfaceColor
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }

    GalleryCard {
        objectName: "card-anatomy-examples"
        gridColumns: page.columns
        fullWidth: true
        title: qsTr("Content determines the composition")
        Flow {
            width: parent.width
            spacing: page.cardGap
            GalleryStoryCard {
                objectName: "card-concert-example"
                width: Math.min(implicitWidth, parent.width)
                type: MD.Card.Elevated
                mediaSource: page.concertImage
                headline: qsTr("Glass Souls’ World Tour")
                subhead: qsTr("From your recent favorites")
                actionText: qsTr("Buy tickets")
                alignActionsEnd: false
                onPrimaryAction: page.statusText = qsTr("Tickets selected for Glass Souls")
            }
            GalleryStoryCard {
                objectName: "card-music-example"
                width: Math.min(implicitWidth, parent.width)
                type: MD.Card.Filled
                headline: qsTr("Play\nrelaxing songs")
                subhead: qsTr("From your recent favorites")
                actionText: qsTr("Get started")
                onPrimaryAction: page.statusText = qsTr("Relaxing songs selected")
            }
        }
    }
    MD.Label {
        objectName: "card-anatomy-status"
        Layout.columnSpan: page.columns
        Layout.fillWidth: true
        visible: text.length > 0
        text: page.statusText
        color: page.MD.Style.onSurfaceColor
        wrapMode: Text.WordWrap
    }
}
