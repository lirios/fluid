// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

#pragma once

#include <QtQml/qqmlregistration.h>
#include <QtQuickTemplates2/private/qquickitemdelegate_p.h>

namespace Fluid {

// ItemDelegate interaction and composition, with the whole-card button role.
class CardDelegateBase : public QQuickItemDelegate
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit CardDelegateBase(QQuickItem *parent = nullptr);

protected:
#if QT_CONFIG(accessibility)
    QAccessible::Role accessibleRole() const override;
#endif
};

} // namespace Fluid
