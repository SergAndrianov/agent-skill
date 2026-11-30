workspace "ПлатиДом" "SCRUM-2163 — поиск и привязка начислений по лицевому счёту" {
    !identifiers hierarchical
    !impliedRelationships false

    model {
        client = person "Клиент банка" "Ищет начисления и просматривает свои привязки."
        gis = softwareSystem "ГИС ЖКХ" "Учебный источник начислений ЖКУ по поставщику и лицевому счёту." "External" {
            properties {
                "Источник" "knowledge/Допущения.md, A-01"
                "Статус" "Учебное допущение"
            }
        }

        platidom = softwareSystem "ПлатиДом" "Раздел мобильного банка для регулярных начислений семьи." {
            mobile = container "Мобильное приложение банка" "Показывает начисления и привязки. Принимает реквизиты и подтверждение." "Мобильный стек уточняется" {
                properties {
                    "Статус" "Proposed — включение интерфейса в границу ПлатиДома"
                    "Источник" "Глоссарий, SCRUM-2164/2165, D-01"
                }
            }
            api = container "Серверное приложение ПлатиДома" "Проверяет доступ и счёт. Ищет начисления. Сохраняет привязку с первым снимком." "Серверный стек уточняется" {
                properties {
                    "Статус" "Proposed"
                    "Источник" "SCRUM-2164/2165, BR-01–BR-08, D-01"
                }
            }
            db = container "Хранилище ПлатиДома" "Хранит привязки, контекст поиска и последние успешные снимки с отметкой времени." "Реляционная БД, СУБД уточняется" "Database" {
                properties {
                    "Статус" "Proposed"
                    "Источник" "SCRUM-2165, BR-05–BR-08, A-13, D-04"
                }
            }
        }

        client -> platidom.mobile "Ищет начисления, подтверждает и открывает свои привязки" "Интерфейс мобильного банка"
        platidom.mobile -> platidom.api "Загружает привязки, ищет и обновляет начисления" "HTTPS/JSON, синхронно (предложение)"
        platidom.mobile -> platidom.api "Передаёт явное подтверждение привязки" "HTTPS/JSON, синхронно (предложение)"
        platidom.api -> gis "Запрашивает начисления по поставщику и лицевому счёту" "Синхронный API (предложение), протокол уточняется"
        platidom.api -> platidom.db "Читает и сохраняет привязки, контекст поиска и снимки" "SQL, синхронно (предложение)"
    }

    views {
        container platidom "SearchAndLink" "Проектная модель для SCRUM-2163" {
            include *
            title "ПлатиДом — поиск и привязка начислений по лицевому счёту (C4 L2)"
            autoLayout lr 235 190
        }

        styles {
            element "Element" {
                width 430
                height 235
                color #ffffff
                fontSize 24
            }
            element "Person" {
                shape Person
                background #164e63
            }
            element "Container" {
                background #1e40af
            }
            element "Database" {
                shape Cylinder
            }
            element "External" {
                background #475569
            }
            relationship "Relationship" {
                color #475569
                fontSize 23
                width 310
                style solid
            }
        }
    }
}
