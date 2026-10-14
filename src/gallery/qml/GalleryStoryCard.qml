// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Fluid as MD

// A gallery composition; these optional content blocks are not public Card slots.
MD.Card {
    id: card

    property string headline: ""
    property string subhead: ""
    property string supportingText: ""
    property url mediaSource
    property bool horizontal: false
    property string actionText: ""
    property string secondaryActionText: ""
    property bool alignActionsEnd: true
    property Component footerComponent: null
    property bool expanded: false
    property string detailText: ""
    readonly property real contentPadding: MD.Tokens.measurement.space200
    readonly property real blockSpacing: MD.Tokens.measurement.space100
    readonly property real thumbnailWidth: MD.Tokens.measurement.space900 * 2
    readonly property real preferredCardWidth: MD.Tokens.measurement.space900 * 5
    readonly property bool hasMedia: mediaSource.toString().length > 0

    signal primaryAction()
    signal secondaryAction()

    implicitWidth: preferredCardWidth
    padding: 0

    GridLayout {
        width: parent.width
        columns: card.horizontal && card.hasMedia ? 2 : 1
        columnSpacing: 0
        rowSpacing: 0

        Image {
            objectName: "storyCardMedia"
            visible: card.hasMedia
            source: card.mediaSource
            fillMode: Image.PreserveAspectCrop
            Layout.fillWidth: !card.horizontal
            Layout.fillHeight: card.horizontal
            Layout.minimumWidth: 0
            Layout.minimumHeight: 0
            Layout.preferredWidth: card.horizontal ? Math.min(card.thumbnailWidth, card.width / 3) : card.width
            Layout.preferredHeight: card.horizontal ? card.thumbnailWidth : card.width * 2 / 5
            Accessible.ignored: true
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.margins: card.contentPadding
            spacing: card.blockSpacing

            MD.Label {
                objectName: "storyCardHeadline"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                visible: text.length > 0
                text: card.headline
                typescale: MD.Tokens.typescale.headlineSmall
                color: card.contentColor
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignLeft
            }
            MD.Label {
                objectName: "storyCardSubhead"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                visible: text.length > 0
                text: card.subhead
                typescale: MD.Tokens.typescale.bodyMedium
                color: card.MD.Style.onSurfaceVariantColor
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignLeft
            }
            MD.Label {
                objectName: "storyCardSupporting"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.topMargin: card.blockSpacing
                visible: text.length > 0
                text: card.supportingText
                typescale: MD.Tokens.typescale.bodyMedium
                color: card.MD.Style.onSurfaceVariantColor
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignLeft
            }
            MD.Divider {
                Layout.fillWidth: true
                visible: card.expanded && card.detailText.length > 0
            }
            MD.Label {
                objectName: "storyCardDetails"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                visible: card.expanded && text.length > 0
                text: card.detailText
                horizontalAlignment: Text.AlignLeft
                typescale: MD.Tokens.typescale.bodyMedium
                color: card.contentColor
                wrapMode: Text.WordWrap
            }
            Loader {
                objectName: "storyCardFooter"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.topMargin: card.blockSpacing
                active: card.footerComponent !== null
                visible: active
                sourceComponent: card.footerComponent
            }
            RowLayout {
                objectName: "storyCardActions"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.topMargin: card.blockSpacing
                visible: card.footerComponent === null
                         && (card.actionText.length > 0 || card.secondaryActionText.length > 0)
                spacing: card.blockSpacing
                Item { Layout.fillWidth: true; visible: card.alignActionsEnd }
                MD.Button {
                    objectName: "storyCardSecondaryAction"
                    visible: text.length > 0
                    text: card.secondaryActionText
                    type: MD.Button.Type.Outlined
                    onClicked: card.secondaryAction()
                }
                MD.Button {
                    objectName: "storyCardPrimaryAction"
                    visible: text.length > 0
                    text: card.actionText
                    type: MD.Button.Type.Filled
                    onClicked: card.primaryAction()
                }
            }
        }
    }
}
