import Foundation
import Testing
@testable import XinChat

@Suite("EmailValidator Domain Utility")
struct EmailValidatorTests {
    @Test("EmailValidator validates and normalizes emails")
    func emailValidation() {
        #expect(EmailValidator.normalize("  user@example.com \n") == "user@example.com")
        #expect(EmailValidator.isValid("user@example.com"))
        #expect(EmailValidator.isValid("  alice.bob+1@sub.domain.co "))
        #expect(!EmailValidator.isValid("invalid-email"))
        #expect(!EmailValidator.isValid("user@"))
    }
}
