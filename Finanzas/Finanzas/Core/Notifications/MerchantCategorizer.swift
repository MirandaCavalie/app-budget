import Foundation

final class MerchantCategorizer {
    private let categoryKeywords: [TransactionCategory: Set<String>] = [
        .groceries: [
            // Mexico
            "oxxo", "walmart", "soriana", "chedraui", "aurrera", "superama", "la comer",
            // Colombia
            "exito", "jumbo", "carulla", "d1", "ara", "olimpica",
            // Argentina
            "coto", "dia", "carrefour", "disco", "vea", "changomas",
            // Chile
            "lider", "unimarc", "jumbo", "tottus", "santa isabel",
            // Peru
            "plaza vea", "metro", "tottus", "vivanda", "wong", "mass",
            // Generic
            "supermarket", "supermercado", "mercado", "bodega", "minimarket",
        ],
        .restaurants: [
            "starbucks", "mcdonalds", "burger king", "subway", "dominos", "pizza hut",
            "rappi", "uber eats", "didi food", "pedidosya", "ifood", "cornershop",
            "restaurante", "restaurant", "cafe", "pizza", "sushi", "tacos", "pollo",
        ],
        .transport: [
            "uber", "didi", "cabify", "beat", "indriver",
            "gasolinera", "pemex", "ypf", "copec", "primax", "repsol",
            "estacionamiento", "peaje", "tag", "televia",
            "metro", "metrobus", "subte", "transmilenio",
        ],
        .entertainment: [
            "netflix", "spotify", "disney", "hbo", "amazon prime", "star+",
            "cinepolis", "cinemex", "cinemark", "cine",
            "steam", "playstation", "xbox", "nintendo",
            "youtube", "twitch", "apple tv",
        ],
        .utilities: [
            "cfe", "telmex", "izzi", "totalplay", "megacable",
            "edesur", "edenor", "metrogas", "aysa",
            "enel", "claro", "movistar", "personal", "entel", "bitel",
            "agua", "luz", "gas", "internet", "telefono", "celular",
        ],
        .shopping: [
            "liverpool", "palacio de hierro", "amazon", "mercadolibre", "shein",
            "falabella", "ripley", "paris",
            "zara", "h&m", "nike", "adidas", "forever 21",
        ],
        .health: [
            "farmacia", "pharmacy", "hospital", "clinica", "consultorio",
            "doctor", "dentista", "laboratorio", "salud", "optica",
            "farmacias del ahorro", "san pablo", "similares",
            "farmatodo", "cruz verde", "inkafarma",
        ],
        .education: [
            "universidad", "colegio", "escuela", "udemy",
            "coursera", "platzi", "domestika", "duolingo",
            "libreria", "papeleria",
        ],
        .housing: [
            "renta", "alquiler", "hipoteca", "arriendo",
            "condominio", "mantenimiento", "inmobiliaria",
        ],
    ]

    func categorize(_ merchant: String) -> TransactionCategory {
        let lower = merchant.lowercased()

        for (category, keywords) in categoryKeywords {
            if keywords.contains(where: { lower.contains($0) }) {
                return category
            }
        }

        return .other
    }
}
