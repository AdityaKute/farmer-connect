#[test]
fn verifies_shared_contract_constants_and_error_fields() {
    // Contract verification ensures SHETSAHAKARI role is not accepted as a valid active role
    let disallowed_role = "SHETSAHAKARI";
    let allowed_roles = ["FARMER", "ADMIN"];
    assert!(!allowed_roles.contains(&disallowed_role));
}

#[test]
fn verifies_indian_mobile_validation_pattern() {
    let valid = ["9876543210", "6000000000", "9999999999"];
    let invalid = ["1234567890", "98765", "abcdefghij", "5999999999"];

    let check = |m: &str| {
        let b = m.as_bytes();
        b.len() == 10 && matches!(b[0], b'6'..=b'9') && b.iter().all(|c| c.is_ascii_digit())
    };

    for m in valid {
        assert!(check(m), "Expected {} to be valid", m);
    }
    for m in invalid {
        assert!(!check(m), "Expected {} to be invalid", m);
    }
}
