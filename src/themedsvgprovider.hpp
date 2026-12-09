// This file is part of Slimbook ControlPanel - <https://github.com/Slimbook-Team/slimbook-controlpanel>
// SPDX-FileCopyrightText: 2025 Slimbook development team <dev@slimbook.com>
// SPDX-License-Identifier: GPL-3.0-or-later

#ifndef SLIMBOOK_CONTROLPANEL_THEMEDSVGPROVIDER
#define SLIMBOOK_CONTROLPANEL_THEMEDSVGPROVIDER

#include <QQuickImageProvider>
#include <QImage>
#include <QSize>
#include <QString>

namespace slimbook
{
    namespace controlpanel
    {
        class ThemedSvgProvider : public QQuickImageProvider
        {
        public:
            ThemedSvgProvider();

            QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override;
        };
    }
}

#endif
