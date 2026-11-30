workspace extends "../scrum-2163-search-and-link/workspace.dsl" {
    !identifiers hierarchical
    !impliedRelationships false

    model {
        !element client {
            description "Управляет своими привязками и автоплатежами. Смотрит начисления и результаты оплат."
        }
        !element platidom.mobile {
            description "Показывает привязки, начисления, правила и историю. Принимает подтверждения клиента."
        }
        !element platidom.api {
            description "Проверяет доступ. Управляет привязками и правилами. Выдаёт историю владельца."
        }
        !element platidom.db {
            description "Хранит привязки, снимки, правила, задания и попытки оплаты."
        }

        !element platidom {
            worker = container "Фоновый обработчик автоплатежей" "Запускает задания по расписанию, передаёт оплаты и сверяет результаты." "Стек фонового приложения уточняется" {
                properties {
                    "Статус" "Proposed"
                    "Источник" "SCRUM-2166/2168, BR-11, BR-15–BR-17, D-01"
                }
            }
        }

        bankAccounts = softwareSystem "Банковская система счетов" "Предполагаемый источник сведений о платёжных инструментах и доступных средствах." "External" {
            properties {
                "Статус" "Proposed — граница ответственности уточняется"
                "Источник" "SCRUM-2167/2168, BR-09, BR-12, D-03"
            }
        }

        cardProcessing = softwareSystem "Процессинг карт" "Принимает оплату и подтверждает состояние исходной платёжной операции." "External" {
            properties {
                "Статус" "Учебное допущение, контракт уточняется"
                "Источник" "SCRUM-2168, BR-15–BR-17, A-09, A-12, D-04"
            }
        }

        client -> platidom.mobile "Управляет автоплатежом и смотрит свои результаты" "Интерфейс мобильного банка" "Autopay"
        platidom.mobile -> platidom.api "Читает свои привязки, правила и историю" "HTTPS/JSON, синхронно (предложение)" "Autopay"
        platidom.mobile -> platidom.api "Передаёт согласие и команды по правилу" "HTTPS/JSON, синхронно (предложение)" "Autopay"
        platidom.api -> platidom.db "Читает историю и сохраняет подтверждённые правила" "SQL, синхронно (предложение)" "Autopay"
        platidom.api -> bankAccounts "Проверяет доступные клиенту источники оплаты" "API банка (предложение), протокол уточняется" "Autopay"
        platidom.worker -> platidom.db "Берёт задания. Читает правила, сохраняет попытки и исходы" "SQL, синхронно (предложение)" "Autopay"
        platidom.worker -> gis "Проверяет актуальность, сумму и состояние начисления" "API источника (предложение), протокол уточняется" "Autopay"
        platidom.worker -> bankAccounts "Проверяет инструмент и достаточность средств" "API банка (предложение), протокол уточняется" "Autopay"
        platidom.worker -> cardProcessing "Передаёт оплату с суммой и ключом операции" "Синхронный API (предложение), протокол уточняется" "Autopay"
        platidom.worker -> cardProcessing "Сверяет состояние исходной операции по ключу или ID" "Синхронный API (предложение), протокол уточняется" "Autopay"
    }

    views {
        container platidom "AutopayManagement" "Настройка правил и история автоплатежей" {
            include client platidom.mobile platidom.api platidom.db bankAccounts
            exclude relationship.tag!=Autopay
            title "ПлатиДом — управление автоплатежами (C4 L2)"
            autoLayout lr 215 165
        }
        container platidom "AutopayExecution" "Фоновая оплата и сверка состояния операции" {
            include platidom.worker platidom.db gis bankAccounts cardProcessing
            exclude relationship.tag!=Autopay
            title "ПлатиДом — исполнение и сверка автоплатежей (C4 L2)"
            autoLayout tb 215 95
        }
    }
}
