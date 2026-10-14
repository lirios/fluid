// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

#pragma once

#include <QtCore/qobject.h>
#include <QtQml/qqmlregistration.h>

#include "elevationtokens.h"
#include "shapetokens.h"
#include "statetokens.h"

// AndroidX ElevatedCardTokens.kt and FilledCardTokens.kt VERSION: v0_210,
// OutlinedCardTokens.kt VERSION: v0_192; system StateTokens.kt VERSION: v0_210:
// https://android.googlesource.com/platform/frameworks/support/+/5ba2cdd61be7b6945db999b238d14f3c626136fb/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/tokens/
// ../Card.kt supplies DisabledAlpha for content. State opacity getters resolve
// the corresponding shared StateTokens values, rather than older ripple defaults.
// Leading/trailing padding comes from https://m3.material.io/components/cards/specs
// (published content revision 2026-09-23_06-10-05); no vertical padding is specified.

namespace Fluid {

/*!
    \brief Immutable Material Design 3 elevated, filled, and outlined card metrics.

    Component color defaults resolve through the active attached Style. These are semantic roles,
    not values stored in this gadget. The generated container roles come from AndroidX
    ElevatedCardTokens.kt and FilledCardTokens.kt VERSION v0_210 and OutlinedCardTokens.kt VERSION
    v0_192, at the repository's pinned revision
    \c 5ba2cdd61be7b6945db999b238d14f3c626136fb.

    <table>
    <tr><th>Appearance</th><th>Enabled container</th><th>Enabled content</th>
        <th>Disabled container</th><th>Disabled content</th></tr>
    <tr><td>Elevated</td><td>surfaceContainerLow</td><td>onSurface</td>
        <td>surface composited at 0.38 over surface (surface)</td>
        <td>onSurface at 0.38 opacity</td></tr>
    <tr><td>Filled</td><td>surfaceContainerHighest</td><td>onSurface</td>
        <td>surfaceVariant composited at 0.38 over surfaceContainerHighest</td>
        <td>onSurface at 0.38 opacity</td></tr>
    <tr><td>Outlined</td><td>surface</td><td>onSurface</td>
        <td>surface</td><td>onSurface at 0.38 opacity</td></tr>
    </table>

    Outlined cards use outlineVariant for the enabled border at rest, hover, press, and drag;
    focused outlined cards use onSurface. A disabled outlined border uses outline composited at
    0.12 over surfaceContainerLow. Each appearance uses onSurface for its hover, focus, press, and
    drag state layer, with the corresponding opacity in this gadget. Disabled content opacity is
    applied once. Passive child controls keep their own disabled treatment.

    A caller-provided containerColor or contentColor replaces that semantic default in every
    state. The controls expose no separate disabled-color properties; custom content is responsible
    for binding contentColor and for its own disabled treatment. These disabled composites follow
    the pinned AndroidX Card.kt platform recipe.

    Generated token provenance:
    https://android.googlesource.com/platform/frameworks/support/+/5ba2cdd61be7b6945db999b238d14f3c626136fb/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/tokens/

    Platform recipe for disabled color compositing:
    https://android.googlesource.com/platform/frameworks/support/+/5ba2cdd61be7b6945db999b238d14f3c626136fb/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/Card.kt
 */
struct Card
{
    Q_GADGET
    QML_ANONYMOUS

    Q_PROPERTY(Fluid::ShapeValue elevatedContainerShape READ elevatedContainerShape CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedContainerElevation READ elevatedContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedDisabledContainerElevation READ
                       elevatedDisabledContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedHoverContainerElevation READ
                       elevatedHoverContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedFocusContainerElevation READ
                       elevatedFocusContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedPressedContainerElevation READ
                       elevatedPressedContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedDraggedContainerElevation READ
                       elevatedDraggedContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedHoverStateLayerOpacity READ
                       elevatedHoverStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedFocusStateLayerOpacity READ
                       elevatedFocusStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedPressedStateLayerOpacity READ
                       elevatedPressedStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedDraggedStateLayerOpacity READ
                       elevatedDraggedStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedIconSize READ elevatedIconSize CONSTANT FINAL)
    Q_PROPERTY(qreal elevatedDisabledContainerOpacity READ
                       elevatedDisabledContainerOpacity CONSTANT FINAL)
    Q_PROPERTY(Fluid::ShapeValue filledContainerShape READ filledContainerShape CONSTANT FINAL)
    Q_PROPERTY(qreal filledContainerElevation READ filledContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal filledDisabledContainerElevation READ
                       filledDisabledContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal filledHoverContainerElevation READ
                       filledHoverContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal filledFocusContainerElevation READ
                       filledFocusContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal filledPressedContainerElevation READ
                       filledPressedContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal filledDraggedContainerElevation READ
                       filledDraggedContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal filledHoverStateLayerOpacity READ filledHoverStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal filledFocusStateLayerOpacity READ filledFocusStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal filledPressedStateLayerOpacity READ
                       filledPressedStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal filledDraggedStateLayerOpacity READ
                       filledDraggedStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal filledIconSize READ filledIconSize CONSTANT FINAL)
    Q_PROPERTY(qreal filledDisabledContainerOpacity READ
                       filledDisabledContainerOpacity CONSTANT FINAL)
    Q_PROPERTY(Fluid::ShapeValue outlinedContainerShape READ outlinedContainerShape CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedContainerElevation READ outlinedContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedDisabledContainerElevation READ
                       outlinedDisabledContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedHoverContainerElevation READ
                       outlinedHoverContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedFocusContainerElevation READ
                       outlinedFocusContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedPressedContainerElevation READ
                       outlinedPressedContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedDraggedContainerElevation READ
                       outlinedDraggedContainerElevation CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedHoverStateLayerOpacity READ
                       outlinedHoverStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedFocusStateLayerOpacity READ
                       outlinedFocusStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedPressedStateLayerOpacity READ
                       outlinedPressedStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedDraggedStateLayerOpacity READ
                       outlinedDraggedStateLayerOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedIconSize READ outlinedIconSize CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedOutlineWidth READ outlinedOutlineWidth CONSTANT FINAL)
    Q_PROPERTY(qreal outlinedDisabledOutlineOpacity READ
                       outlinedDisabledOutlineOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal disabledContentOpacity READ disabledContentOpacity CONSTANT FINAL)
    Q_PROPERTY(qreal leadingPadding READ leadingPadding CONSTANT FINAL)
    Q_PROPERTY(qreal trailingPadding READ trailingPadding CONSTANT FINAL)

public:
    constexpr ShapeValue elevatedContainerShape() const
    {
        return ShapeTokens().cornerMedium();
    }
    constexpr qreal elevatedContainerElevation() const
    {
        return ElevationTokens().level1();
    }
    constexpr qreal elevatedDisabledContainerElevation() const
    {
        return ElevationTokens().level1();
    }
    constexpr qreal elevatedHoverContainerElevation() const
    {
        return ElevationTokens().level2();
    }
    constexpr qreal elevatedFocusContainerElevation() const
    {
        return ElevationTokens().level1();
    }
    constexpr qreal elevatedPressedContainerElevation() const
    {
        return ElevationTokens().level1();
    }
    constexpr qreal elevatedDraggedContainerElevation() const
    {
        return ElevationTokens().level4();
    }
    constexpr qreal elevatedHoverStateLayerOpacity() const
    {
        return StateTokens().hoverStateLayerOpacity();
    }
    constexpr qreal elevatedFocusStateLayerOpacity() const
    {
        return StateTokens().focusStateLayerOpacity();
    }
    constexpr qreal elevatedPressedStateLayerOpacity() const
    {
        return StateTokens().pressedStateLayerOpacity();
    }
    constexpr qreal elevatedDraggedStateLayerOpacity() const
    {
        return StateTokens().draggedStateLayerOpacity();
    }
    constexpr qreal elevatedIconSize() const
    {
        return 24.0;
    }
    constexpr qreal elevatedDisabledContainerOpacity() const
    {
        return 0.38;
    }
    constexpr ShapeValue filledContainerShape() const
    {
        return ShapeTokens().cornerMedium();
    }
    constexpr qreal filledContainerElevation() const
    {
        return ElevationTokens().level0();
    }
    constexpr qreal filledDisabledContainerElevation() const
    {
        return ElevationTokens().level0();
    }
    constexpr qreal filledHoverContainerElevation() const
    {
        return ElevationTokens().level1();
    }
    constexpr qreal filledFocusContainerElevation() const
    {
        return ElevationTokens().level0();
    }
    constexpr qreal filledPressedContainerElevation() const
    {
        return ElevationTokens().level0();
    }
    constexpr qreal filledDraggedContainerElevation() const
    {
        return ElevationTokens().level3();
    }
    constexpr qreal filledHoverStateLayerOpacity() const
    {
        return StateTokens().hoverStateLayerOpacity();
    }
    constexpr qreal filledFocusStateLayerOpacity() const
    {
        return StateTokens().focusStateLayerOpacity();
    }
    constexpr qreal filledPressedStateLayerOpacity() const
    {
        return StateTokens().pressedStateLayerOpacity();
    }
    constexpr qreal filledDraggedStateLayerOpacity() const
    {
        return StateTokens().draggedStateLayerOpacity();
    }
    constexpr qreal filledIconSize() const
    {
        return 24.0;
    }
    constexpr qreal filledDisabledContainerOpacity() const
    {
        return 0.38;
    }
    constexpr ShapeValue outlinedContainerShape() const
    {
        return ShapeTokens().cornerMedium();
    }
    constexpr qreal outlinedContainerElevation() const
    {
        return ElevationTokens().level0();
    }
    constexpr qreal outlinedDisabledContainerElevation() const
    {
        return ElevationTokens().level0();
    }
    constexpr qreal outlinedHoverContainerElevation() const
    {
        return ElevationTokens().level1();
    }
    constexpr qreal outlinedFocusContainerElevation() const
    {
        return ElevationTokens().level0();
    }
    constexpr qreal outlinedPressedContainerElevation() const
    {
        return ElevationTokens().level0();
    }
    constexpr qreal outlinedDraggedContainerElevation() const
    {
        return ElevationTokens().level3();
    }
    constexpr qreal outlinedHoverStateLayerOpacity() const
    {
        return StateTokens().hoverStateLayerOpacity();
    }
    constexpr qreal outlinedFocusStateLayerOpacity() const
    {
        return StateTokens().focusStateLayerOpacity();
    }
    constexpr qreal outlinedPressedStateLayerOpacity() const
    {
        return StateTokens().pressedStateLayerOpacity();
    }
    constexpr qreal outlinedDraggedStateLayerOpacity() const
    {
        return StateTokens().draggedStateLayerOpacity();
    }
    constexpr qreal outlinedIconSize() const
    {
        return 24.0;
    }
    constexpr qreal outlinedOutlineWidth() const
    {
        return 1.0;
    }
    constexpr qreal outlinedDisabledOutlineOpacity() const
    {
        return 0.12;
    }
    constexpr qreal disabledContentOpacity() const
    {
        return 0.38;
    }
    constexpr qreal leadingPadding() const
    {
        return 16.0;
    }
    constexpr qreal trailingPadding() const
    {
        return 16.0;
    }
};

} // namespace Fluid
