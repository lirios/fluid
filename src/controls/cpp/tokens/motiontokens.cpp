// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

#include <cmath>

#include "motiontokens.h"

namespace Fluid {

MotionAnimationValue MotionAnimationTokens::expressiveDefaultSpatial() const
{
    return { 400, { 0.38, 1.21, 0.22, 1.00, 1.0, 1.0 } };
}

MotionAnimationValue MotionAnimationTokens::expressiveFastSpatial() const
{
    return { 350, { 0.42, 1.67, 0.21, 0.90, 1.0, 1.0 } };
}

MotionAnimationValue MotionAnimationTokens::expressiveFastEffects() const
{
    return { 150, { 0.31, 0.94, 0.34, 1.00, 1.0, 1.0 } };
}

MotionAnimationValue MotionAnimationTokens::expressiveSlowEffects() const
{
    return { 300, { 0.34, 0.88, 0.34, 1.00, 1.0, 1.0 } };
}

// The spring is solved analytically and sampled into piecewise cubic Hermite curves.
// Source: pinned AndroidX MotionScheme.kt and tokens/StandardMotionTokens.kt, VERSION v0_14_0.
MotionAnimationValue MotionAnimationTokens::fromSpring(const MotionSpringValue &spring) const
{
    const qreal damping = spring.damping;
    if (damping <= 0.0 || spring.stiffness <= 0.0)
        return { };

    const qreal omega = std::sqrt(spring.stiffness);
    const int duration = static_cast<int>(std::ceil(1000.0 * std::log(1000.0) / (damping * omega)));
    const qreal seconds = duration / 1000.0;
    // Damped angular frequency, zero when the spring does not oscillate
    const qreal wd = damping < 1.0 ? omega * std::sqrt(1.0 - damping * damping) : 0.0;

    const auto value = [=](qreal t) {
        if (damping >= 1.0)
            return 1.0 - (1.0 + omega * t) * std::exp(-omega * t);
        return 1.0
                - std::exp(-damping * omega * t)
                * (std::cos(wd * t) + damping * omega / wd * std::sin(wd * t));
    };
    const auto slope = [=](qreal t) {
        if (damping >= 1.0)
            return omega * omega * t * std::exp(-omega * t);
        return omega * omega / wd * std::exp(-damping * omega * t) * std::sin(wd * t);
    };

    // Qt's BezierEase allocates ten curve/interval slots and does not resize them
    // in init(). Keep the analytic approximation within that native capacity.
    // https://code.qt.io/cgit/qt/qtbase.git/tree/src/corelib/tools/qeasingcurve.cpp
    constexpr int count = 10;
    const qreal interval = seconds / count;
    const qreal end = value(seconds);

    QList<qreal> curve;
    curve.reserve(count * 6);
    for (int i = 0; i < count; ++i) {
        const qreal startT = seconds * i / count;
        const qreal endT = seconds * (i + 1) / count;
        curve << (i + 1.0 / 3.0) / count << (value(startT) + slope(startT) * interval / 3.0) / end
              << (i + 2.0 / 3.0) / count << (value(endT) - slope(endT) * interval / 3.0) / end
              << static_cast<qreal>(i + 1) / count << (i == count - 1 ? 1.0 : value(endT) / end);
    }

    return { duration, curve };
}

} // namespace Fluid
