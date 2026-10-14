// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

#pragma once

#include <QObject>
#include <QPointer>
#include <QtQml/qqmlregistration.h>

class QQuickAbstractButton;

namespace Fluid {

// Cancel the template's native press when an application takes over dragging.
class CardPressGuard : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QObject *target READ target WRITE setTarget NOTIFY targetChanged FINAL)
    Q_PROPERTY(bool dragged READ dragged WRITE setDragged NOTIFY draggedChanged FINAL)

public:
    explicit CardPressGuard(QObject *parent = nullptr);
    QObject *target() const;
    void setTarget(QObject *target);
    bool dragged() const;
    void setDragged(bool dragged);

Q_SIGNALS:
    void targetChanged();
    void draggedChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    void cancelPress();

    QPointer<QQuickAbstractButton> m_target;
    bool m_dragged = false;
    bool m_canceledSequence = false;
};

} // namespace Fluid
