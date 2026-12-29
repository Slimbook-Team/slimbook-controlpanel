// This file is part of Slimbook ControlPanel - <https://github.com/Slimbook-Team/slimbook-controlpanel>
// SPDX-FileCopyrightText: 2025 Slimbook development team <dev@slimbook.com>
// SPDX-License-Identifier: GPL-3.0-or-later

#include "themedsvgprovider.hpp"

#include <QFile>
#include <QUrl>
#include <QUrlQuery>
#include <QRegularExpression>
#include <QSvgRenderer>
#include <QPainter>
#include <QDebug>

using namespace slimbook::controlpanel;

namespace
{
    QString normalizeColor(const QString &color)
    {
        QString c = color.trimmed();
        if (c.isEmpty()) {
            return c;
        }
        if (!c.startsWith('#')) {
            c.prepend('#');
        }
        return c.toLower();
    }

    QString replaceColor(QString content, const QString &from, const QString &to)
    {
        if (from.isEmpty() || to.isEmpty() || from.compare(to, Qt::CaseInsensitive) == 0) {
            return content;
        }

        // Replace hex color tokens case-insensitively (e.g. #0074a7).
        QRegularExpression re(QRegularExpression::escape(from), QRegularExpression::CaseInsensitiveOption);
        return content.replace(re, to);
    }
}

ThemedSvgProvider::ThemedSvgProvider() : QQuickImageProvider(QQuickImageProvider::Image)
{
}

QImage ThemedSvgProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    // Expected id formats:
    //   images/menu-dashboard.svg?color=00aaff
    //   images/menu-dashboard.svg?color=%2300aaff&key=0074a7
    //   :/images/menu-dashboard.svg?color=...
    // "key" (or "from") is the source color to replace; defaults to #0074a7.

    const int queryPos = id.indexOf('?');
    const QString pathPart = (queryPos >= 0) ? id.left(queryPos) : id;
    const QString queryPart = (queryPos >= 0) ? id.mid(queryPos + 1) : QString();

    QUrlQuery query(queryPart);
    const QString color = normalizeColor(query.queryItemValue(QStringLiteral("color"), QUrl::FullyDecoded));
    QString key = normalizeColor(query.queryItemValue(QStringLiteral("key"), QUrl::FullyDecoded));
    if (key.isEmpty()) {
        key = normalizeColor(query.queryItemValue(QStringLiteral("from"), QUrl::FullyDecoded));
    }
    if (key.isEmpty()) {
        key = QStringLiteral("#0074a7");
    }

    QString resourcePath = QUrl::fromPercentEncoding(pathPart.toUtf8());
    if (resourcePath.isEmpty()) {
        qWarning() << "ThemedSvgProvider: empty path in id" << id;
        return QImage();
    }
    if (!resourcePath.startsWith(QStringLiteral(":/")) && !resourcePath.startsWith(QStringLiteral("qrc:/"))) {
        resourcePath.prepend(QStringLiteral(":/"));
    }
    if (resourcePath.startsWith(QStringLiteral("qrc:/"))) {
        resourcePath = resourcePath.mid(3); // qrc:/foo -> :/foo
    }

    QFile file(resourcePath);
    if (!file.open(QIODevice::ReadOnly)) {
        qWarning() << "ThemedSvgProvider: cannot open" << resourcePath << "from id" << id;
        return QImage();
    }

    QString svgContent = QString::fromUtf8(file.readAll());
    file.close();

    if (!color.isEmpty()) {
        svgContent = replaceColor(svgContent, key, color);
    }

    QSvgRenderer renderer(svgContent.toUtf8());

    QSize renderSize = renderer.defaultSize();
    if (!requestedSize.isEmpty()) {
        renderSize = requestedSize;
    }
    if (!renderSize.isValid() || renderSize.isEmpty()) {
        renderSize = QSize(128, 128);
    }

    QImage image(renderSize, QImage::Format_ARGB32_Premultiplied);
    image.fill(Qt::transparent);

    QPainter painter(&image);
    renderer.render(&painter);
    painter.end();

    if (size) {
        *size = image.size();
    }

    return image;
}
