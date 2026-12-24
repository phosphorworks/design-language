// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

#pragma once

#include <QObject>
#include <QPointer>
#include <QString>
#include <QVariant>
#include <QVariantMap>

namespace PhosphorStorybook {

/// Minimal i18n() context object for shipped QML surfaces that call i18n() without linking KF6::I18n.
class LocalizedContext : public QObject
{
    Q_OBJECT

public:
    explicit LocalizedContext(QObject* parent = nullptr);

    Q_INVOKABLE QString i18n(const QString& text) const;
    Q_INVOKABLE QString i18n(const QString& text, const QVariant& a1) const;
    Q_INVOKABLE QString i18n(const QString& text, const QVariant& a1, const QVariant& a2) const;
    Q_INVOKABLE QString i18n(const QString& text, const QVariant& a1, const QVariant& a2, const QVariant& a3) const;
    Q_INVOKABLE QString i18nc(const QString& context, const QString& text) const;
    Q_INVOKABLE QString i18np(const QString& singular, const QString& plural, int n) const;
    Q_INVOKABLE QString i18ncp(const QString& context, const QString& singular, const QString& plural, int n) const;
};

/// Offline SessionHost stand-in for Phosphor.Power.PowerMenu so it renders and responds without logind.
class SessionHostStub : public QObject
{
    Q_OBJECT

public:
    enum class Availability {
        Unknown,
        Yes,
        No,
        NotApplicable,
        Challenge,
    };
    Q_ENUM(Availability)

    Q_PROPERTY(Availability canPowerOff READ canPowerOff WRITE setCanPowerOff NOTIFY capabilitiesChanged)
    Q_PROPERTY(Availability canReboot READ canReboot WRITE setCanReboot NOTIFY capabilitiesChanged)
    Q_PROPERTY(Availability canSuspend READ canSuspend WRITE setCanSuspend NOTIFY capabilitiesChanged)
    Q_PROPERTY(Availability canHibernate READ canHibernate WRITE setCanHibernate NOTIFY capabilitiesChanged)
    Q_PROPERTY(QString lastAction READ lastAction NOTIFY lastActionChanged)

    explicit SessionHostStub(QObject* parent = nullptr);

    Availability canPowerOff() const;
    void setCanPowerOff(Availability value);

    Availability canReboot() const;
    void setCanReboot(Availability value);

    Availability canSuspend() const;
    void setCanSuspend(Availability value);

    Availability canHibernate() const;
    void setCanHibernate(Availability value);

    QString lastAction() const;

    Q_INVOKABLE void refreshCapabilities();
    Q_INVOKABLE void lock();
    Q_INVOKABLE void suspend();
    Q_INVOKABLE void hibernate();
    Q_INVOKABLE void logout();
    Q_INVOKABLE void reboot();
    Q_INVOKABLE void powerOff();

Q_SIGNALS:
    void capabilitiesChanged();
    void lastActionChanged();

private:
    void recordAction(const QString& name);

    Availability m_canPowerOff = Availability::Yes;
    Availability m_canReboot = Availability::Yes;
    Availability m_canSuspend = Availability::Yes;
    Availability m_canHibernate = Availability::Yes;
    QString m_lastAction;
};

/// Offline SystemStats singleton for Phosphor.Bar's StatsModel so importing Phosphor.Bar needs no live /proc polling.
class SystemStatsStub : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QVariantMap snapshot READ snapshot CONSTANT)
    Q_PROPERTY(int interval READ interval WRITE setInterval NOTIFY intervalChanged)

public:
    explicit SystemStatsStub(QObject* parent = nullptr);

    QVariantMap snapshot() const;
    int interval() const;
    void setInterval(int value);

Q_SIGNALS:
    void intervalChanged();

private:
    int m_interval = 2000;
};

/// Offline SNI host stand-in for Phosphor.Bar's TrayModel so importing Phosphor.Bar needs no D-Bus watcher.
class StatusNotifierHostStub : public QObject
{
    Q_OBJECT

public:
    explicit StatusNotifierHostStub(QObject* parent = nullptr);
};

/// Offline SNI item model stand-in for Phosphor.Bar's TrayModel.
class StatusNotifierItemModelStub : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QObject* host READ host WRITE setHost NOTIFY hostChanged)

public:
    explicit StatusNotifierItemModelStub(QObject* parent = nullptr);

    QObject* host() const;
    void setHost(QObject* value);

Q_SIGNALS:
    void hostChanged();

private:
    QPointer<QObject> m_host;
};

/// Offline tray presentation stand-in for Phosphor.Bar's TrayModel.
class TrayItemsStub : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QObject* source READ source WRITE setSource NOTIFY changed)
    Q_PROPERTY(QVariantList order READ order WRITE setOrder NOTIFY changed)
    Q_PROPERTY(QVariantMap visibility READ visibility WRITE setVisibility NOTIFY changed)
    Q_PROPERTY(int maximumBarIcons READ maximumBarIcons WRITE setMaximumBarIcons NOTIFY changed)
    Q_PROPERTY(bool attentionPromotion READ attentionPromotion WRITE setAttentionPromotion NOTIFY changed)
    Q_PROPERTY(QVariantList items READ items CONSTANT)
    Q_PROPERTY(QVariantList barItems READ barItems CONSTANT)

public:
    explicit TrayItemsStub(QObject* parent = nullptr);

    QObject* source() const;
    void setSource(QObject* value);

    QVariantList order() const;
    void setOrder(const QVariantList& value);

    QVariantMap visibility() const;
    void setVisibility(const QVariantMap& value);

    int maximumBarIcons() const;
    void setMaximumBarIcons(int value);

    bool attentionPromotion() const;
    void setAttentionPromotion(bool value);

    QVariantList items() const;
    QVariantList barItems() const;

    Q_INVOKABLE QVariantMap itemByInstanceKey(const QString& key) const;

Q_SIGNALS:
    void changed();

private:
    QPointer<QObject> m_source;
    QVariantList m_order;
    QVariantMap m_visibility;
    int m_maximumBarIcons = 5;
    bool m_attentionPromotion = true;
};

/// The device states that Phosphor.Bar's BatteryReading compares with. A story supplies the device itself.
class UPowerDeviceStub : public QObject
{
    Q_OBJECT

public:
    /// The values of PhosphorServiceUPower::UPowerDevice::DeviceState.
    enum DeviceState {
        UnknownState = 0,
        Charging = 1,
        Discharging = 2,
        Empty = 3,
        FullyCharged = 4,
        PendingCharge = 5,
        PendingDischarge = 6,
    };
    Q_ENUM(DeviceState)

    using QObject::QObject;
};

/// Offline UPower host for Phosphor.Bar's BatteryReading. It reports no battery and needs no system bus.
class UPowerHostStub : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool available READ available CONSTANT)
    Q_PROPERTY(bool pending READ pending CONSTANT)
    Q_PROPERTY(QObject* displayDevice READ displayDevice CONSTANT)

public:
    explicit UPowerHostStub(QObject* parent = nullptr);

    bool available() const;
    bool pending() const;
    QObject* displayDevice() const;
};

/// Offline PipeWire host for Phosphor.Bar's PanelVolume, which listens to its errors. It never has one.
class PipeWireHostStub : public QObject
{
    Q_OBJECT

public:
    using QObject::QObject;

Q_SIGNALS:
    void error(const QString& message);
};

/// Registers the offline Phosphor.Service.* and Phosphor.Shell stub types for shipped stories.
void registerPhosphorStorybookTypes();

} // namespace PhosphorStorybook
