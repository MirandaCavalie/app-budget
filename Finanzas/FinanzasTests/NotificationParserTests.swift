import XCTest
@testable import Finanzas

final class NotificationParserTests: XCTestCase {
    let parser = NotificationParser()

    // MARK: - Mexico: BBVA

    func testBBVACompra() {
        let text = "BBVA: Compra por $350.00 MXN en OXXO. Saldo disponible: $12,450.00"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 350.00)
        XCTAssertEqual(result?.currency, .MXN)
        XCTAssertEqual(result?.merchant, "OXXO")
        XCTAssertEqual(result?.bank, .bbvaMexico)
        XCTAssertEqual(result?.transactionType, .expense)
        XCTAssertEqual(result?.suggestedCategory, .groceries)
        XCTAssertGreaterThanOrEqual(result?.confidence ?? 0, 0.8)
    }

    func testBBVARetiro() {
        let text = "BBVA: Retiro de $500.00 en cajero"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 500.00)
        XCTAssertEqual(result?.bank, .bbvaMexico)
        XCTAssertEqual(result?.transactionType, .expense)
    }

    func testBBVATransferenciaEnviada() {
        let text = "BBVA: Transferencia enviada por $1,000.00 a Juan Perez"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 1000.00)
        XCTAssertEqual(result?.transactionType, .transfer)
    }

    func testBBVATransferenciaRecibida() {
        let text = "BBVA: Transferencia recibida por $5,000.00 de Empresa SA"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 5000.00)
        XCTAssertEqual(result?.transactionType, .income)
    }

    // MARK: - Mexico: Santander

    func testSantanderCargo() {
        let text = "Santander: Cargo $1,200.00 AMAZON*MKTPLACE"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 1200.00)
        XCTAssertEqual(result?.currency, .MXN)
        XCTAssertEqual(result?.merchant, "AMAZON*MKTPLACE")
        XCTAssertEqual(result?.bank, .santanderMexico)
        XCTAssertEqual(result?.suggestedCategory, .shopping)
    }

    func testSantanderAbono() {
        let text = "Santander: Abono $15,000.00 NOMINA"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 15000.00)
        XCTAssertEqual(result?.transactionType, .income)
    }

    // MARK: - Mexico: Citibanamex

    func testCitibanamexTDC() {
        let text = "Citibanamex: Cargo en tu TDC por $500.00 en UBER EATS"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 500.00)
        XCTAssertEqual(result?.currency, .MXN)
        XCTAssertEqual(result?.merchant, "UBER EATS")
        XCTAssertEqual(result?.bank, .citibanamex)
        XCTAssertEqual(result?.suggestedCategory, .restaurants)
    }

    // MARK: - Mexico: Banorte

    func testBanorteCompra() {
        let text = "Banorte: Compra $750.00 LIVERPOOL"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 750.00)
        XCTAssertEqual(result?.merchant, "LIVERPOOL")
        XCTAssertEqual(result?.suggestedCategory, .shopping)
    }

    // MARK: - Argentina: Mercado Pago

    func testMercadoPagoPago() {
        let text = "Mercado Pago: Pagaste $2,500 en Rappi"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 2500)
        XCTAssertEqual(result?.currency, .ARS)
        XCTAssertEqual(result?.merchant, "Rappi")
        XCTAssertEqual(result?.bank, .mercadoPago)
        XCTAssertEqual(result?.suggestedCategory, .restaurants)
    }

    func testMercadoPagoRecibido() {
        let text = "Mercado Pago: Recibiste $5,000 de Carlos Lopez"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 5000)
        XCTAssertEqual(result?.transactionType, .income)
    }

    func testMercadoPagoEnvio() {
        let text = "Mercado Pago: Enviaste $1,500 a Maria Garcia"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 1500)
        XCTAssertEqual(result?.transactionType, .transfer)
    }

    // MARK: - Argentina: Galicia

    func testGaliciaConsumo() {
        let text = "Banco Galicia: Consumo de $15,000 en YPF con tu Visa terminada en 4532"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 15000)
        XCTAssertEqual(result?.currency, .ARS)
        XCTAssertEqual(result?.merchant, "YPF")
        XCTAssertEqual(result?.bank, .galicia)
        XCTAssertEqual(result?.suggestedCategory, .transport)
    }

    // MARK: - Colombia: Bancolombia

    func testBancolombiaCompra() {
        let text = "Bancolombia: Compra aprobada por $45,000 COP en EXITO"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 45000)
        XCTAssertEqual(result?.currency, .COP)
        XCTAssertEqual(result?.merchant, "EXITO")
        XCTAssertEqual(result?.bank, .bancolombia)
        XCTAssertEqual(result?.suggestedCategory, .groceries)
    }

    func testBancolombiaInforma() {
        let text = "Bancolombia le informa compra por $89.900 en ALMACENES EXITO"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 89900)
        XCTAssertEqual(result?.currency, .COP)
    }

    // MARK: - Colombia: Nequi

    func testNequiEnvio() {
        let text = "Nequi: Enviaste $50,000 a Juan Garcia"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 50000)
        XCTAssertEqual(result?.currency, .COP)
        XCTAssertEqual(result?.bank, .nequi)
        XCTAssertEqual(result?.transactionType, .transfer)
    }

    func testNequiRecibido() {
        let text = "Nequi: Recibiste $30,000 de Maria"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 30000)
        XCTAssertEqual(result?.transactionType, .income)
    }

    // MARK: - Chile: BancoEstado

    func testBancoEstadoCompra() {
        let text = "BancoEstado: Compra $25.990 CLP Falabella"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 25990)
        XCTAssertEqual(result?.currency, .CLP)
        XCTAssertEqual(result?.bank, .bancoEstado)
        XCTAssertEqual(result?.suggestedCategory, .shopping)
    }

    // MARK: - Chile: Falabella

    func testCMRFalabellaCompra() {
        let text = "CMR Falabella: Compra $15.990 en Jumbo"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 15990)
        XCTAssertEqual(result?.currency, .CLP)
        XCTAssertEqual(result?.merchant, "Jumbo")
        XCTAssertEqual(result?.suggestedCategory, .groceries)
    }

    // MARK: - Peru: BCP

    func testBCPOperacion() {
        let text = "BCP: Operacion realizada S/150.00 en TOTTUS"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 150.00)
        XCTAssertEqual(result?.currency, .PEN)
        XCTAssertEqual(result?.merchant, "TOTTUS")
        XCTAssertEqual(result?.bank, .bcp)
        XCTAssertEqual(result?.suggestedCategory, .groceries)
    }

    func testBCPCompraTarjeta() {
        let text = "BCP: Compra con tarjeta S/89.90 RAPPI"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 89.90)
        XCTAssertEqual(result?.merchant, "RAPPI")
        XCTAssertEqual(result?.suggestedCategory, .restaurants)
    }

    // MARK: - Peru: Interbank

    func testInterbankCompra() {
        let text = "Interbank: Compra con tu tarjeta S/89.90 RAPPI"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 89.90)
        XCTAssertEqual(result?.currency, .PEN)
        XCTAssertEqual(result?.bank, .interbank)
    }

    // MARK: - Peru: Yape

    func testYapeEnvio() {
        let text = "Yape: Enviaste S/50.00 a Juan"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 50.00)
        XCTAssertEqual(result?.currency, .PEN)
        XCTAssertEqual(result?.bank, .yape)
        XCTAssertEqual(result?.transactionType, .transfer)
    }

    func testYapeRecibido() {
        let text = "Yape: Recibiste S/100.00 de Maria"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 100.00)
        XCTAssertEqual(result?.transactionType, .income)
    }

    // MARK: - Apple Pay

    func testApplePaySpanish() {
        let text = "Pagaste $150.00 MXN a Starbucks"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 150.00)
        XCTAssertEqual(result?.merchant, "Starbucks")
        XCTAssertEqual(result?.suggestedCategory, .restaurants)
    }

    func testApplePayEnglish() {
        let text = "Payment of $25.00 to Uber"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 25.00)
        XCTAssertEqual(result?.merchant, "Uber")
        XCTAssertEqual(result?.suggestedCategory, .transport)
    }

    // MARK: - Edge Cases

    func testEmptyString() {
        XCTAssertNil(parser.parse(""))
    }

    func testWhitespaceOnly() {
        XCTAssertNil(parser.parse("   \n\t  "))
    }

    func testNonFinancialText() {
        XCTAssertNil(parser.parse("Hello, this is not a bank notification"))
    }

    func testGenericAmountFallback() {
        let text = "Compra $250.00 MXN en tienda desconocida"
        let result = parser.parse(text)

        // Should match via generic fallback
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 250.00)
        XCTAssertLessThan(result?.confidence ?? 1, 0.8)  // Low confidence
    }

    func testPeruvianSolesGeneric() {
        let text = "Tu pago de S/ 75.50 fue procesado"
        let result = parser.parse(text)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.amount, 75.50)
        XCTAssertEqual(result?.currency, .PEN)
    }
}

// MARK: - Currency Parser Tests

final class CurrencyParserTests: XCTestCase {

    func testMexicanPeso() {
        XCTAssertEqual(CurrencyParser.parseAmount("1,250.00", currency: .MXN), 1250.00)
    }

    func testArgentinePeso() {
        // Argentine format: 15.000,50
        XCTAssertEqual(CurrencyParser.parseAmount("15.000,50", currency: .ARS), 15000.50)
    }

    func testColombianPeso() {
        // Colombian: no decimals, dot as thousands separator
        XCTAssertEqual(CurrencyParser.parseAmount("125.000", currency: .COP), 125000)
    }

    func testChileanPeso() {
        XCTAssertEqual(CurrencyParser.parseAmount("25.990", currency: .CLP), 25990)
    }

    func testPeruvianSol() {
        XCTAssertEqual(CurrencyParser.parseAmount("150.00", currency: .PEN), 150.00)
    }

    func testBrazilianReal() {
        XCTAssertEqual(CurrencyParser.parseAmount("125.000,50", currency: .BRL), 125000.50)
    }

    func testSimpleNumber() {
        XCTAssertEqual(CurrencyParser.parseAmount("500", currency: .MXN), 500)
    }
}

// MARK: - Merchant Categorizer Tests

final class MerchantCategorizerTests: XCTestCase {
    let categorizer = MerchantCategorizer()

    func testGroceries() {
        XCTAssertEqual(categorizer.categorize("OXXO"), .groceries)
        XCTAssertEqual(categorizer.categorize("Walmart Supercenter"), .groceries)
        XCTAssertEqual(categorizer.categorize("TOTTUS LIMA"), .groceries)
        XCTAssertEqual(categorizer.categorize("EXITO COLOMBIA"), .groceries)
    }

    func testRestaurants() {
        XCTAssertEqual(categorizer.categorize("STARBUCKS REFORMA"), .restaurants)
        XCTAssertEqual(categorizer.categorize("UBER EATS"), .restaurants)
        XCTAssertEqual(categorizer.categorize("Rappi"), .restaurants)
    }

    func testTransport() {
        XCTAssertEqual(categorizer.categorize("UBER TRIP"), .transport)
        XCTAssertEqual(categorizer.categorize("YPF ESTACION"), .transport)
        XCTAssertEqual(categorizer.categorize("PEMEX GASOLINERA"), .transport)
    }

    func testEntertainment() {
        XCTAssertEqual(categorizer.categorize("NETFLIX.COM"), .entertainment)
        XCTAssertEqual(categorizer.categorize("SPOTIFY"), .entertainment)
    }

    func testShopping() {
        XCTAssertEqual(categorizer.categorize("AMAZON MKTPLACE"), .shopping)
        XCTAssertEqual(categorizer.categorize("LIVERPOOL"), .shopping)
        XCTAssertEqual(categorizer.categorize("MERCADOLIBRE"), .shopping)
    }

    func testUnknownMerchant() {
        XCTAssertEqual(categorizer.categorize("TIENDA RANDOM"), .other)
    }
}
