import XCTest

/// Parcours complet : saisir, copier, effacer, consulter le mois, changer un tarif.
final class SaisieUITests: XCTestCase {
    private var app: XCUIApplication!

    @MainActor
    override func setUp() async throws {
        continueAfterFailure = true // DIAG
        app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        // iPhone réglé sur un fuseau lointain : les horaires affichés ne doivent pas bouger.
        app.launchEnvironment["TZ"] = "America/New_York"
        app.launch()
    }

    @MainActor
    func testParcoursComplet() throws {
        let days = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'jour-'"))
        XCTAssertTrue(days.element(boundBy: 0).waitForExistence(timeout: 15))
        XCTAssertEqual(days.count, 7)
        XCTAssertTrue(days.element(boundBy: 0).label.hasSuffix("repos"))
        capture("01-semaine-vide")

        // Semaine précédente : elle est entièrement passée et appartient à un mois connu.
        app.buttons["Semaine précédente"].tap()

        // Lundi : 08:00 - 17:00, pause 30 min, panier, zone 2.
        days.element(boundBy: 0).tap()
        sleep(2); capture("diag-editeur") // DIAG
        XCTAssertTrue(waitForLabel(of: app.staticTexts["duree-nette"], toEndWith: "8h00"))
        app.buttons["Pause de 30 minutes"].tap()
        XCTAssertTrue(waitForLabel(of: app.staticTexts["duree-nette"], toEndWith: "8h30"))
        let meal = app.switches["panier"]
        meal.coordinate(withNormalizedOffset: CGVector(dx: 0.93, dy: 0.5)).tap()
        XCTAssertEqual(meal.value as? String, "1")
        app.buttons["Z2"].tap()
        XCTAssertTrue(app.buttons["Z2"].isSelected)
        capture("02-saisie")
        app.buttons["Enregistrer"].tap()
        XCTAssertTrue(waitForLabel(of: days.element(boundBy: 0), toEndWith: "8h30, panier repas, zone 2"))

        // Mardi à vendredi : copie de la veille.
        for index in 1...4 {
            days.element(boundBy: index).tap()
            app.buttons["copier"].tap()
            app.buttons["Enregistrer"].tap()
            XCTAssertTrue(waitForLabel(of: days.element(boundBy: index), toEndWith: "8h30, panier repas, zone 2"))
        }
        XCTAssertEqual(app.staticTexts["total-semaine"].label, "42h30")
        XCTAssertTrue(app.staticTexts["Heures sup., 7h30"].exists)
        capture("03-semaine-remplie")

        // Vendredi : effacé.
        days.element(boundBy: 4).tap()
        let delete = app.buttons["Effacer la journée"]
        app.swipeUp()
        XCTAssertTrue(delete.waitForExistence(timeout: 5))
        delete.tap()
        let confirm = app.buttons["Effacer"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        capture("04-effacer")
        confirm.tap()
        XCTAssertTrue(waitForLabel(of: days.element(boundBy: 4), toEndWith: "repos"))
        XCTAssertTrue(waitForLabel(of: app.staticTexts["total-semaine"], toEndWith: "34h00"))

        // Mois.
        app.tabBars.buttons["Mois"].tap()
        XCTAssertTrue(app.buttons["Exporter le mois"].waitForExistence(timeout: 5))
        capture("05-mois")
        app.buttons["Exporter le mois"].tap()
        XCTAssertTrue(app.otherElements["ActivityListView"].waitForExistence(timeout: 10))
        capture("06-partage")
    }

    @MainActor
    func testParametres() throws {
        app.tabBars.buttons["Paramètres"].tap()
        sleep(2); capture("diag-parametres") // DIAG
        let field = app.textFields["Montant du panier"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        XCTAssertEqual(field.value as? String, "11,50")
        capture("07-parametres")

        field.tap()
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 5) + "12,3")
        app.buttons["OK"].firstMatch.tap()
        XCTAssertEqual(field.value as? String, "12,30")

        app.swipeUp()
        let amounts = app.switches["Afficher les montants en euros"]
        XCTAssertTrue(amounts.waitForExistence(timeout: 5))
        capture("08-parametres-bas")
        amounts.coordinate(withNormalizedOffset: CGVector(dx: 0.93, dy: 0.5)).tap()
        XCTAssertFalse(app.textFields["Taux horaire"].waitForExistence(timeout: 2))

        app.tabBars.buttons["Semaine"].tap()
        XCTAssertTrue(app.staticTexts["Jours en zone, 0"].waitForExistence(timeout: 5))
        capture("09-semaine-sans-montants")
    }

    @MainActor
    private func waitForLabel(of element: XCUIElement, toEndWith suffix: String) -> Bool {
        let predicate = NSPredicate(format: "label ENDSWITH %@", suffix)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        return XCTWaiter().wait(for: [expectation], timeout: 10) == .completed
    }

    @MainActor
    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        for line in app.debugDescription.split(separator: "\n") { print("ARBRE \(name) \(line)") } // DIAG
    }
}
