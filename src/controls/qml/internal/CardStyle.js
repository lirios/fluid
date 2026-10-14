.pragma library

// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

function clampShape(shape, surfaceWidth, surfaceHeight) {
    const maximumRadius = Math.max(0, Math.min(surfaceWidth, surfaceHeight) / 2);
    return Qt.vector4d(Math.min(maximumRadius, Math.max(0, shape.bottomRight)),
                       Math.min(maximumRadius, Math.max(0, shape.topRight)),
                       Math.min(maximumRadius, Math.max(0, shape.bottomLeft)),
                       Math.min(maximumRadius, Math.max(0, shape.topLeft)));
}

// Source-over composition for the pinned Card.kt disabled recipes.
function composite(color, opacity, background) {
    const alpha = color.a * opacity;
    const resultAlpha = alpha + background.a * (1 - alpha);
    if (resultAlpha === 0)
        return Qt.rgba(0, 0, 0, 0);
    return Qt.rgba((color.r * alpha + background.r * background.a * (1 - alpha)) / resultAlpha,
                   (color.g * alpha + background.g * background.a * (1 - alpha)) / resultAlpha,
                   (color.b * alpha + background.b * background.a * (1 - alpha)) / resultAlpha,
                   resultAlpha);
}

function containerColor(type, filled, elevated, enabled, style, tokens) {
    if (type === elevated)
        return enabled ? style.surfaceContainerLowColor
                       : composite(style.surfaceColor, tokens.elevatedDisabledContainerOpacity,
                                   style.surfaceColor);
    if (type === filled)
        return enabled ? style.surfaceContainerHighestColor
                       : composite(style.surfaceVariantColor, tokens.filledDisabledContainerOpacity,
                                   style.surfaceContainerHighestColor);
    return style.surfaceColor;
}

function contentColor(enabled, style, tokens) {
    const color = style.onSurfaceColor;
    return Qt.rgba(color.r, color.g, color.b,
                   color.a * (enabled ? 1 : tokens.disabledContentOpacity));
}
