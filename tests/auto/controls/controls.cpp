// SPDX-FileCopyrightText: 2018 Michael Spencer <sonrisesoftware@gmail.com>
// SPDX-License-Identifier: MPL-2.0

#include <QtQuickTest/QtQuickTest>
#include <QGuiApplication>
#include <QQmlContext>
#include <QQmlEngine>
#include <QStyleHints>

class FluidControlsSetup : public QObject
{
    Q_OBJECT

public Q_SLOTS:
    void applicationAvailable()
    {
        auto *hints = QGuiApplication::styleHints();
        m_tabFocusBehavior = hints->tabFocusBehavior();
        // Test reachability consistently across native platform keyboard policies.
        hints->setTabFocusBehavior(Qt::TabFocusAllControls);
    }

    void qmlEngineAvailable(QQmlEngine *engine)
    {
        // Image regressions require a graphical GPU run. Normal offscreen tests
        // still verify the complete public and scene-graph property contracts.
        engine->rootContext()->setContextProperty(
                QStringLiteral("fluidTestGpuImages"),
                qEnvironmentVariableIntValue("FLUID_TEST_GPU_IMAGES") == 1);
    }

    void cleanupTestCase()
    {
        QGuiApplication::styleHints()->setTabFocusBehavior(m_tabFocusBehavior);
    }

private:
    Qt::TabFocusBehavior m_tabFocusBehavior = Qt::TabFocusAllControls;
};

QUICK_TEST_MAIN_WITH_SETUP(tst_controls, FluidControlsSetup)

#include "controls.moc"
