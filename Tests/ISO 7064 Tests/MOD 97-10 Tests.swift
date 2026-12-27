import Testing
@testable import ISO_7064

enum `ISO.7064.MOD_97_10 Tests` {}

extension `ISO.7064.MOD_97_10 Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.7064.MOD_97_10 Tests`.Test.Unit {

    @Test
    func `the standard's numeric example 794 has check digits 44`() throws {
        #expect(try ISO.`7064`.MOD_97_10.check(for: "794") == "44")
        #expect(ISO.`7064`.MOD_97_10.isValid("79444"))
    }

    @Test
    func `rearranged IBANs leave a remainder of one`() throws {
        #expect(try ISO.`7064`.MOD_97_10.remainder(of: "WEST12345698765432GB82") == 1)
        #expect(try ISO.`7064`.MOD_97_10.remainder(of: "ABNA0417164300NL91") == 1)
    }

    @Test
    func `a single altered digit fails the check`() throws {
        #expect(!ISO.`7064`.MOD_97_10.isValid("79445"))
        #expect(try ISO.`7064`.MOD_97_10.remainder(of: "ABNA0417164300NL92") == 2)
    }

    @Test
    func `the check digits for alphanumeric text match the IBAN check digits`() throws {
        #expect(try ISO.`7064`.MOD_97_10.check(for: "ABNA0417164300NL") == "91")
    }

    @Test
    func `check digits below ten keep their leading zero`() throws {
        #expect(try ISO.`7064`.MOD_97_10.check(for: "30") == "08")
        #expect(ISO.`7064`.MOD_97_10.isValid("3008"))
    }
}

extension `ISO.7064.MOD_97_10 Tests`.Test.`Edge Case` {

    @Test
    func `empty text is refused`() {
        #expect(throws: ISO.`7064`.MOD_97_10.Error.empty) {
            try ISO.`7064`.MOD_97_10.remainder(of: "")
        }
        #expect(!ISO.`7064`.MOD_97_10.isValid(""))
    }

    @Test(arguments: ["12a", "12 34", "1٣", "1\u{301}2", "١٢"])
    func `lower-case letters, punctuation and non-ASCII scalars are refused`(text: String) {
        #expect(throws: ISO.`7064`.MOD_97_10.Error.invalidCharacter) {
            try ISO.`7064`.MOD_97_10.remainder(of: text)
        }
    }

    @Test
    func `long input does not overflow`() throws {
        let digits = String(repeating: "9", count: 400)
        #expect(try ISO.`7064`.MOD_97_10.remainder(of: digits) < 97)
    }
}

extension `ISO.7064.MOD_97_10 Tests`.Test.Unit {

    @Test
    func `an upper-case letter counts as the two digits 10 to 35`() throws {
        #expect(try ISO.`7064`.MOD_97_10.remainder(of: "A") == ISO.`7064`.MOD_97_10.remainder(of: "10"))
        #expect(try ISO.`7064`.MOD_97_10.remainder(of: "Z") == ISO.`7064`.MOD_97_10.remainder(of: "35"))
        #expect(try ISO.`7064`.MOD_97_10.check(for: "1A") == ISO.`7064`.MOD_97_10.check(for: "110"))
    }
}

extension `ISO.7064.MOD_97_10 Tests`.Test.`Edge Case` {

    @Test(arguments: ["79444a", "7944 4", "٧٩٤٤٤"])
    func `isValid returns false for a refused character instead of throwing`(text: String) {
        #expect(!ISO.`7064`.MOD_97_10.isValid(text))
    }
}

extension `ISO.7064.MOD_97_10 Tests`.Test.Unit {

    @Test(arguments: ["30", "794", "1A", "ABNA0417164300NL", "0", "ZZZZ9999"])
    func `appending the two check digits to the text gives text that isValid accepts`(text: String) throws {
        let check = try ISO.`7064`.MOD_97_10.check(for: text)
        #expect(check.count == 2)
        #expect(ISO.`7064`.MOD_97_10.isValid(text + check))
    }
}

extension `ISO.7064.MOD_97_10 Tests`.Test.Unit {

    @Test
    func `the remainder of digits is that of the number they write`() throws {
        for number in 0..<10_000 {
            #expect(Int(try ISO.`7064`.MOD_97_10.remainder(of: String(number))) == number % 97)
        }
        #expect(Int(try ISO.`7064`.MOD_97_10.remainder(of: String(Int.max))) == Int.max % 97)
    }

    @Test
    func `the remainder of letters is that of the two digits each stands for`() throws {
        for (offset, letter) in "ABCDEFGHIJKLMNOPQRSTUVWXYZ".enumerated() {
            let pair = "96\(letter)"
            #expect(Int(try ISO.`7064`.MOD_97_10.remainder(of: pair)) == (9_600 + 10 + offset) % 97)
        }
    }
}
