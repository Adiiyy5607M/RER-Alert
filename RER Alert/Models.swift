import Foundation

// Zi de colectare pentru o stradă
struct ZiColectare: Identifiable, Codable, Hashable {
    var id: String
    var data: String
    var tip: String
    var ziSaptamanii: String
}

// Stradă cu program colectare
struct Strada: Identifiable, Codable, Hashable {
    var id: String
    var nume: String
    var localitate: String
    var zile: [ZiColectare]
}

// Test data
let CALENDARE_TEST: [Strada] = [
    Strada(
        id: "str-libertati",
        nume: "Str. Libertății",
        localitate: "Oradea",
        zile: [
            ZiColectare(id: "1", data: "2026-01-22", tip: "rezidual", ziSaptamanii: "Joi"),
            ZiColectare(id: "2", data: "2026-01-26", tip: "plastic", ziSaptamanii: "Luni"),
            ZiColectare(id: "3", data: "2026-01-29", tip: "hartie", ziSaptamanii: "Joi"),
            ZiColectare(id: "4", data: "2026-02-02", tip: "biodegradabil", ziSaptamanii: "Luni"),
        ]
    ),
    Strada(
        id: "str-aradului",
        nume: "Str. Aradului",
        localitate: "Oradea",
        zile: [
            ZiColectare(id: "5", data: "2026-01-21", tip: "rezidual", ziSaptamanii: "Miercuri"),
            ZiColectare(id: "6", data: "2026-01-23", tip: "plastic", ziSaptamanii: "Vineri"),
            ZiColectare(id: "7", data: "2026-01-30", tip: "hartie", ziSaptamanii: "Vineri"),
            ZiColectare(id: "8", data: "2026-02-04", tip: "biodegradabil", ziSaptamanii: "Miercuri"),
        ]
    ),
    Strada(
        id: "str-republicii",
        nume: "Str. Republicii",
        localitate: "Oradea",
        zile: [
            ZiColectare(id: "9", data: "2026-01-20", tip: "rezidual", ziSaptamanii: "Marți"),
            ZiColectare(id: "10", data: "2026-01-22", tip: "plastic", ziSaptamanii: "Joi"),
            ZiColectare(id: "11", data: "2026-01-27", tip: "hartie", ziSaptamanii: "Marți"),
            ZiColectare(id: "12", data: "2026-02-03", tip: "biodegradabil", ziSaptamanii: "Marți"),
        ]
    ),
]
