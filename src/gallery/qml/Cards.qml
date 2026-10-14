// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Fluid as MD

Item {
    id: root

    readonly property real contentSpacing: MD.Tokens.measurement.space200
    readonly property real cardSpacing: MD.Tokens.measurement.space100
    property bool inheritedDarkPreview: false
    MD.Style.theme: inheritedDarkPreview ? MD.Style.Dark : MD.Style.Light

    Rectangle {
        objectName: "cards-theme-canvas"
        anchors.fill: parent
        color: root.MD.Style.surfaceColor
    }

    GalleryPage {
        id: page
        anchors.fill: parent
        headline: qsTr("Cards")
        description: qsTr("Cards group related content. Choose a non-actionable Card when child actions are independent, or a directly actionable CardDelegate when the entire surface is one action.")

        GalleryCard {
            objectName: "cards-passive-variants"
            gridColumns: page.columns
            fullWidth: true
            title: qsTr("Non-actionable cards")

            Flow {
                objectName: "cards-passive-collection"
                width: parent.width
                spacing: root.cardSpacing

                MD.Card {
                    id: filledContainer
                    objectName: "cards-filled-passive"
                    type: MD.Card.Filled
                    implicitWidth: 240
                    verticalPadding: root.contentSpacing
                    Column {
                        spacing: root.contentSpacing
                        MD.Label { text: qsTr("Filled card"); typescale: MD.Tokens.typescale.titleMedium; color: filledContainer.contentColor }
                        MD.Label { width: 208; wrapMode: Text.WordWrap; text: qsTr("A non-actionable surface has no card-level hover, ripple, or tab stop."); color: filledContainer.contentColor }
                        MD.Button { text: qsTr("Independent action"); onClicked: page.statusText = qsTr("Passive child action") }
                    }
                }
                MD.Card {
                    id: elevatedContainer
                    objectName: "cards-elevated-passive"
                    type: MD.Card.Elevated
                    implicitWidth: 240
                    verticalPadding: root.contentSpacing
                    Column {
                        spacing: root.contentSpacing
                        MD.Label { text: qsTr("Elevated card"); typescale: MD.Tokens.typescale.titleMedium; color: elevatedContainer.contentColor }
                        MD.Label { width: 208; wrapMode: Text.WordWrap; text: qsTr("The content determines the card height."); color: elevatedContainer.contentColor }
                        MD.Button { text: qsTr("More information"); onClicked: page.statusText = qsTr("More information") }
                    }
                }
                MD.Card {
                    id: outlinedContainer
                    objectName: "cards-outlined-passive"
                    type: MD.Card.Outlined
                    implicitWidth: 240
                    verticalPadding: root.contentSpacing
                    Column {
                        spacing: root.contentSpacing
                        MD.Label { text: qsTr("Outlined card"); typescale: MD.Tokens.typescale.titleMedium; color: outlinedContainer.contentColor }
                        MD.Label { width: 208; wrapMode: Text.WordWrap; text: qsTr("Non-actionable cards can hold independently actionable children."); color: outlinedContainer.contentColor }
                        MD.Button { text: qsTr("Open menu"); onClicked: page.statusText = qsTr("Menu action") }
                    }
                }
            }
        }

        GalleryCard {
            objectName: "cards-actionable-variants"
            gridColumns: page.columns
            fullWidth: true
            title: qsTr("Directly actionable cards")

            Flow {
                objectName: "cards-actionable-collection"
                width: parent.width
                spacing: root.cardSpacing

                MD.CardDelegate {
                    id: filledActionable
                    objectName: "cards-filled-actionable"
                    verticalPadding: root.contentSpacing
                    type: MD.Card.Filled
                    implicitWidth: 240
                    text: qsTr("Filled actionable card")
                    contentItem: MD.Label {
                        text: qsTr("Activate with pointer, touch, Space, or Enter.")
                        wrapMode: Text.WordWrap
                        color: filledActionable.contentColor
                    }
                    onClicked: page.statusText = qsTr("Filled card activated")
                }
                MD.CardDelegate {
                    id: elevatedActionable
                    objectName: "cards-elevated-actionable"
                    verticalPadding: root.contentSpacing
                    type: MD.Card.Elevated
                    implicitWidth: 240
                    text: qsTr("Elevated actionable card")
                    contentItem: MD.Label { text: qsTr("CardDelegate inherits the template action and focus APIs."); wrapMode: Text.WordWrap; color: elevatedActionable.contentColor }
                    onClicked: page.statusText = qsTr("Elevated card activated")
                }
                MD.CardDelegate {
                    id: outlinedActionable
                    objectName: "cards-outlined-actionable"
                    verticalPadding: root.contentSpacing
                    type: MD.Card.Outlined
                    implicitWidth: 240
                    text: qsTr("Outlined actionable card")
                    contentItem: MD.Label { text: qsTr("Keep buttons and links outside whole-card actions."); wrapMode: Text.WordWrap; color: outlinedActionable.contentColor }
                    onClicked: page.statusText = qsTr("Outlined card activated")
                }
                MD.CardDelegate {
                    id: disabledCard
                    objectName: "cards-disabled"
                    verticalPadding: root.contentSpacing
                    type: MD.Card.Filled
                    enabled: false
                    text: qsTr("Disabled actionable card")
                    contentItem: MD.Label { text: qsTr("Disabled state uses semantic card colors."); wrapMode: Text.WordWrap; color: disabledCard.contentColor }
                }
            }
        }

        GalleryCard {
            objectName: "cards-media-composition"
            gridColumns: page.columns
            title: qsTr("Media and custom composition")

            Flow {
                objectName: "cards-media-collection"
                width: parent.width
                spacing: root.cardSpacing

                MD.Card {
                    id: fullBleedCard
                    objectName: "cards-fullbleed"
                    type: MD.Card.Elevated
                    padding: 0
                    implicitWidth: 280
                    Column {
                        width: parent.width
                        spacing: 0
                        Rectangle {
                            width: parent.width
                            height: 120
                            color: fullBleedCard.MD.Style.tertiaryContainerColor
                            Text { anchors.centerIn: parent; text: qsTr("Media"); color: fullBleedCard.MD.Style.onTertiaryContainerColor }
                        }
                        Item {
                            width: parent.width
                            implicitHeight: paddedText.implicitHeight + MD.Tokens.measurement.space200 * 2
                            Column {
                                id: paddedText
                                anchors.fill: parent
                                anchors.margins: MD.Tokens.measurement.space200
                                spacing: root.contentSpacing
                                MD.Label { width: parent.width; text: qsTr("Full-bleed image area"); typescale: MD.Tokens.typescale.titleMedium }
                                MD.Label { width: parent.width; text: qsTr("Pad text separately when the media reaches the card edges."); wrapMode: Text.WordWrap }
                            }
                        }
                    }
                }
                MD.Card {
                    id: customCard
                    objectName: "cards-custom-colors"
                    verticalPadding: root.contentSpacing
                    type: MD.Card.Filled
                    containerColor: MD.Tokens.light.primaryContainer
                    contentColor: MD.Tokens.light.onPrimaryContainer
                    implicitWidth: 240
                    Column {
                        width: parent.width
                        MD.Label {
                            width: parent.width
                            text: qsTr("Caller-selected semantic colors")
                            color: customCard.contentColor
                            wrapMode: Text.WordWrap
                        }
                        MD.Label {
                            width: parent.width
                            text: qsTr("Custom content binds contentColor and chooses its own disabled treatment.")
                            color: customCard.contentColor
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }

        GalleryCard {
            objectName: "cards-responsive-width"
            gridColumns: page.columns
            fullWidth: true
            title: qsTr("Compact and wide layouts")

            ColumnLayout {
                width: parent.width
                MD.CardDelegate {
                    id: responsiveCard
                    objectName: "cards-responsive-card"
                    verticalPadding: root.contentSpacing
                    Layout.fillWidth: true
                    Layout.minimumWidth: MD.Tokens.measurement.minimumInteractiveSize
                    Layout.preferredWidth: 480
                    type: MD.Card.Filled
                    text: qsTr("A content-sized card adapts to available width")
                    contentItem: MD.Label {
                        text: qsTr("This card fills wide layouts and wraps its content as a compact layout narrows. The card does not choose a fixed width for its caller.")
                        wrapMode: Text.WordWrap
                        color: responsiveCard.contentColor
                    }
                    onClicked: page.statusText = qsTr("Responsive card activated")
                }
            }
        }

        GalleryCard {
            objectName: "cards-composition-directions"
            gridColumns: page.columns
            title: qsTr("Vertical, horizontal, and RTL composition")

            Flow {
                objectName: "cards-direction-collection"
                width: parent.width
                spacing: root.cardSpacing

                MD.Card {
                    type: MD.Card.Outlined
                    implicitWidth: 300
                    verticalPadding: root.contentSpacing
                    Row {
                        spacing: root.contentSpacing
                        MD.Label { text: qsTr("Horizontal"); anchors.verticalCenter: parent.verticalCenter }
                        MD.Label { text: qsTr("Caller composes a row or column."); wrapMode: Text.WordWrap; width: 160 }
                    }
                }
                MD.Card {
                    objectName: "cards-rtl"
                    verticalPadding: root.contentSpacing
                    type: MD.Card.Outlined
                    LayoutMirroring.enabled: true
                    LayoutMirroring.childrenInherit: true
                    implicitWidth: 280
                    Column {
                        width: parent.width
                        MD.Label { width: parent.width; text: qsTr("RTL composition"); typescale: MD.Tokens.typescale.titleMedium }
                        MD.Label { width: parent.width; text: qsTr("Logical layout direction follows the surrounding locale."); wrapMode: Text.WordWrap }
                    }
                }
            }
        }

        GalleryCard {
            objectName: "cards-application-behavior"
            gridColumns: page.columns
            title: qsTr("Application-managed drag preview")

            ColumnLayout {
                width: parent.width
                MD.Card {
                    id: draggedPreview
                    objectName: "cards-dragged-preview"
                    verticalPadding: root.contentSpacing
                    Layout.fillWidth: true
                    type: MD.Card.Elevated
                    dragged: true
                    contentItem: MD.Label {
                        text: qsTr("Dragged appearance is controlled by the application.")
                        color: draggedPreview.contentColor
                        wrapMode: Text.WordWrap
                    }
                }
                MD.Button {
                    objectName: "cards-drag-alternative"
                    text: qsTr("Move card using menu action")
                    onClicked: page.statusText = qsTr("Move action selected")
                }
                MD.Label {
                    objectName: "cards-drag-explanation"
                    Layout.fillWidth: true
                    text: qsTr("Cards do not provide navigation, swipe, drag gestures, expansion, collection layout, or an internal scroller. Applications own those behaviors and should provide an accessible button or menu action alongside drag or swipe interactions.")
                    wrapMode: Text.WordWrap
                    color: page.MD.Style.onSurfaceVariantColor
                }
            }
        }

        GalleryCard {
            id: themeSection
            objectName: "cards-theme-switch"
            gridColumns: page.columns
            title: qsTr("Inherited and local theme changes")
            property bool darkPreview: false

            ColumnLayout {
                width: parent.width
                MD.Switch {
                    objectName: "cards-inherited-theme"
                    text: qsTr("Dark inherited theme")
                    checked: root.inheritedDarkPreview
                    onToggled: root.inheritedDarkPreview = checked
                }
                MD.Switch {
                    objectName: "cards-local-theme"
                    text: qsTr("Dark local theme")
                    checked: themeSection.darkPreview
                    onToggled: themeSection.darkPreview = checked
                }
                MD.CardDelegate {
                    id: themeCard
                    objectName: "cards-runtime-theme-card"
                    verticalPadding: root.contentSpacing
                    Layout.fillWidth: true
                    MD.Style.theme: themeSection.darkPreview ? MD.Style.Dark : MD.Style.Light
                    type: MD.Card.Filled
                    text: qsTr("Theme-aware card")
                    contentItem: MD.Label {
                        text: qsTr("Semantic colors update with inherited style changes.")
                        color: themeCard.contentColor
                        wrapMode: Text.WordWrap
                    }
                    onClicked: page.statusText = qsTr("Theme-aware card activated")
                }
            }
        }

        MD.Label {
            objectName: "cards-status"
            Layout.columnSpan: page.columns
            Layout.fillWidth: true
            text: page.statusText
            visible: text.length > 0
        }

        property string statusText: ""
    }
}
