// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

#include "phosphor_stubs.h"

#include <QQmlEngine>

namespace PhosphorStorybook {

LocalizedContext::LocalizedContext(QObject* parent)
    : QObject(parent)
{
}

QString LocalizedContext::i18n(const QString& text) const
{
    return text;
}

QString LocalizedContext::i18n(const QString& text, const QVariant& a1) const
{
    return text.arg(a1.toString());
}

QString LocalizedContext::i18n(const QString& text, const QVariant& a1, const QVariant& a2) const
{
    return text.arg(a1.toString(), a2.toString());
}

QString LocalizedContext::i18n(const QString& text, const QVariant& a1, const QVariant& a2, const QVariant& a3) const
{
    return text.arg(a1.toString(), a2.toString(), a3.toString());
}

QString LocalizedContext::i18nc(const QString& context, const QString& text) const
{
    Q_UNUSED(context);
    return text;
}

QString LocalizedContext::i18np(const QString& singular, const QString& plural, int n) const
{
    QString result = (n == 1) ? singular : plural;
    if (result.contains(QLatin1String("%n"))) {
        result.replace(QLatin1String("%n"), QString::number(n));
    } else if (result.contains(QLatin1String("%1"))) {
        result = result.arg(n);
    }
    return result;
}

QString LocalizedContext::i18ncp(const QString& context, const QString& singular, const QString& plural, int n) const
{
    Q_UNUSED(context);
    return i18np(singular, plural, n);
}

SessionHostStub::SessionHostStub(QObject* parent)
    : QObject(parent)
{
}

SessionHostStub::Availability SessionHostStub::canPowerOff() const
{
    return m_canPowerOff;
}

void SessionHostStub::setCanPowerOff(Availability value)
{
    if (m_canPowerOff == value) {
        return;
    }
    m_canPowerOff = value;
    Q_EMIT capabilitiesChanged();
}

SessionHostStub::Availability SessionHostStub::canReboot() const
{
    return m_canReboot;
}

void SessionHostStub::setCanReboot(Availability value)
{
    if (m_canReboot == value) {
        return;
    }
    m_canReboot = value;
    Q_EMIT capabilitiesChanged();
}

SessionHostStub::Availability SessionHostStub::canSuspend() const
{
    return m_canSuspend;
}

void SessionHostStub::setCanSuspend(Availability value)
{
    if (m_canSuspend == value) {
        return;
    }
    m_canSuspend = value;
    Q_EMIT capabilitiesChanged();
}

SessionHostStub::Availability SessionHostStub::canHibernate() const
{
    return m_canHibernate;
}

void SessionHostStub::setCanHibernate(Availability value)
{
    if (m_canHibernate == value) {
        return;
    }
    m_canHibernate = value;
    Q_EMIT capabilitiesChanged();
}

QString SessionHostStub::lastAction() const
{
    return m_lastAction;
}

void SessionHostStub::refreshCapabilities()
{
}

void SessionHostStub::lock()
{
    recordAction(QStringLiteral("Lock"));
}

void SessionHostStub::suspend()
{
    recordAction(QStringLiteral("Sleep"));
}

void SessionHostStub::hibernate()
{
    recordAction(QStringLiteral("Hibernate"));
}

void SessionHostStub::logout()
{
    recordAction(QStringLiteral("Log out"));
}

void SessionHostStub::reboot()
{
    recordAction(QStringLiteral("Restart"));
}

void SessionHostStub::powerOff()
{
    recordAction(QStringLiteral("Shut down"));
}

void SessionHostStub::recordAction(const QString& name)
{
    if (m_lastAction == name) {
        return;
    }
    m_lastAction = name;
    Q_EMIT lastActionChanged();
}

SystemStatsStub::SystemStatsStub(QObject* parent)
    : QObject(parent)
{
}

QVariantMap SystemStatsStub::snapshot() const
{
    return {};
}

int SystemStatsStub::interval() const
{
    return m_interval;
}

void SystemStatsStub::setInterval(int value)
{
    if (m_interval == value) {
        return;
    }
    m_interval = value;
    Q_EMIT intervalChanged();
}

StatusNotifierHostStub::StatusNotifierHostStub(QObject* parent)
    : QObject(parent)
{
}

StatusNotifierItemModelStub::StatusNotifierItemModelStub(QObject* parent)
    : QObject(parent)
{
}

QObject* StatusNotifierItemModelStub::host() const
{
    return m_host.data();
}

void StatusNotifierItemModelStub::setHost(QObject* value)
{
    if (m_host == value) {
        return;
    }
    m_host = value;
    Q_EMIT hostChanged();
}

TrayItemsStub::TrayItemsStub(QObject* parent)
    : QObject(parent)
{
}

QObject* TrayItemsStub::source() const
{
    return m_source.data();
}

void TrayItemsStub::setSource(QObject* value)
{
    if (m_source == value) {
        return;
    }
    m_source = value;
    Q_EMIT changed();
}

QVariantList TrayItemsStub::order() const
{
    return m_order;
}

void TrayItemsStub::setOrder(const QVariantList& value)
{
    if (m_order == value) {
        return;
    }
    m_order = value;
    Q_EMIT changed();
}

QVariantMap TrayItemsStub::visibility() const
{
    return m_visibility;
}

void TrayItemsStub::setVisibility(const QVariantMap& value)
{
    if (m_visibility == value) {
        return;
    }
    m_visibility = value;
    Q_EMIT changed();
}

int TrayItemsStub::maximumBarIcons() const
{
    return m_maximumBarIcons;
}

void TrayItemsStub::setMaximumBarIcons(int value)
{
    if (m_maximumBarIcons == value) {
        return;
    }
    m_maximumBarIcons = value;
    Q_EMIT changed();
}

bool TrayItemsStub::attentionPromotion() const
{
    return m_attentionPromotion;
}

void TrayItemsStub::setAttentionPromotion(bool value)
{
    if (m_attentionPromotion == value) {
        return;
    }
    m_attentionPromotion = value;
    Q_EMIT changed();
}

QVariantList TrayItemsStub::items() const
{
    return {};
}

QVariantList TrayItemsStub::barItems() const
{
    return {};
}

QVariantMap TrayItemsStub::itemByInstanceKey(const QString&) const
{
    return {};
}

UPowerHostStub::UPowerHostStub(QObject* parent)
    : QObject(parent)
{
}

bool UPowerHostStub::available() const
{
    return false;
}

bool UPowerHostStub::pending() const
{
    return false;
}

QObject* UPowerHostStub::displayDevice() const
{
    return nullptr;
}

void registerPhosphorStorybookTypes()
{
    qmlRegisterType<SessionHostStub>("Phosphor.Service.Session", 1, 0, "SessionHost");
    qmlRegisterType<StatusNotifierHostStub>("Phosphor.Service.Sni", 1, 0, "StatusNotifierHost");
    qmlRegisterType<StatusNotifierItemModelStub>("Phosphor.Service.Sni", 1, 0, "StatusNotifierItemModel");
    qmlRegisterType<TrayItemsStub>("Phosphor.Service.Sni", 1, 0, "TrayItems");
    qmlRegisterType<UPowerHostStub>("Phosphor.Service.UPower", 1, 0, "UPowerHost");
    qmlRegisterUncreatableType<UPowerDeviceStub>("Phosphor.Service.UPower", 1, 0, "UPowerDevice",
                                                 QStringLiteral("A UPowerHost supplies the devices"));
    qmlRegisterSingletonType<PipeWireHostStub>("Phosphor.Service.PipeWire", 1, 0, "PipeWireHost",
                                               [](QQmlEngine* engine, QJSEngine*) -> QObject* {
                                                   return new PipeWireHostStub(engine);
                                               });
    qmlRegisterSingletonType<SystemStatsStub>("Phosphor.Shell", 1, 0, "SystemStats",
                                              [](QQmlEngine* engine, QJSEngine*) -> QObject* {
                                                  return new SystemStatsStub(engine);
                                              });
}

} // namespace PhosphorStorybook
