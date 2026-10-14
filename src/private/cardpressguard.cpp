// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

#include <QEvent>
#include <QKeyEvent>
#include <QtQuickTemplates2/private/qquickabstractbutton_p_p.h>

#include "cardpressguard.h"

namespace Fluid {

CardPressGuard::CardPressGuard(QObject *parent)
    : QObject(parent)
{
}

QObject *CardPressGuard::target() const
{
    return m_target;
}

void CardPressGuard::setTarget(QObject *target)
{
    auto *button = qobject_cast<QQuickAbstractButton *>(target);
    if (m_target == button)
        return;
    if (m_target)
        m_target->removeEventFilter(this);
    m_target = button;
    m_canceledSequence = false;
    if (m_target) {
        m_target->installEventFilter(this);
        if (m_dragged)
            cancelPress();
    }
    Q_EMIT targetChanged();
}

bool CardPressGuard::dragged() const
{
    return m_dragged;
}

void CardPressGuard::setDragged(bool dragged)
{
    if (m_dragged == dragged)
        return;
    m_dragged = dragged;
    if (m_dragged) {
        cancelPress();
        // A caller may take over inside pressed(). The native handler can arm
        // its timers after that signal returns, so cancel those on the next turn.
        QMetaObject::invokeMethod(this, [this] {
            if (m_dragged || m_canceledSequence)
                cancelPress();
        }, Qt::QueuedConnection);
    }
    Q_EMIT draggedChanged();
}

void CardPressGuard::cancelPress()
{
    if (!m_target)
        return;
    m_canceledSequence = m_canceledSequence || m_target->isPressed();
    // Clears native pressed/down state and the repeat/hold timers together.
    auto *button = QQuickAbstractButtonPrivate::get(m_target);
    button->handleUngrab();
    button->stopPressRepeat();
    button->stopPressAndHold();
    m_target->ungrabMouse();
    m_target->ungrabTouchPoints();
}

bool CardPressGuard::eventFilter(QObject *watched, QEvent *event)
{
    if (watched != m_target)
        return false;

    bool press = event->type() == QEvent::MouseButtonPress || event->type() == QEvent::TouchBegin;
    bool release = event->type() == QEvent::MouseButtonRelease || event->type() == QEvent::TouchEnd;
    if (event->type() == QEvent::KeyPress || event->type() == QEvent::KeyRelease) {
        const auto *key = static_cast<QKeyEvent *>(event);
        if (key->key() != Qt::Key_Space && key->key() != Qt::Key_Return
            && key->key() != Qt::Key_Enter)
            return false;
        if (key->isAutoRepeat() && (m_canceledSequence || !m_target->autoRepeat())) {
            event->accept();
            return true;
        }
        press = event->type() == QEvent::KeyPress;
        release = event->type() == QEvent::KeyRelease;
    }
    if (m_dragged && (press || release)) {
        event->accept();
        return true;
    }
    if (release && m_canceledSequence) {
        m_canceledSequence = false;
        event->accept();
        return true;
    }
    if (press)
        m_canceledSequence = false;
    return false;
}

} // namespace Fluid
