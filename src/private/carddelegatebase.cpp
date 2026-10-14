// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

#include "carddelegatebase.h"

namespace Fluid {

CardDelegateBase::CardDelegateBase(QQuickItem *parent)
    : QQuickItemDelegate(parent)
{
}

#if QT_CONFIG(accessibility)
QAccessible::Role CardDelegateBase::accessibleRole() const
{
    return QAccessible::Button;
}
#endif

} // namespace Fluid
