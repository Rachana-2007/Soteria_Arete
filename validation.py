"""Aadhaar validation module for Soteria Arete backend."""


def validate_aadhaar(aadhaar: str | None) -> tuple[bool, str | None]:
    """
    Validate Aadhaar number format.
    
    An Aadhaar number must be:
    - Not None or empty
    - Exactly 12 digits
    - Numeric only
    
    Args:
        aadhaar: The Aadhaar number to validate
        
    Returns:
        Tuple of (is_valid, error_message)
        error_message is None if valid, otherwise contains the error description
        
    Examples:
        >>> validate_aadhaar("123456789012")
        (True, None)
        
        >>> validate_aadhaar("12345")
        (False, "Invalid Aadhaar number")
        
        >>> validate_aadhaar(None)
        (False, "Invalid Aadhaar number")
    """
    # Check for None or empty
    if aadhaar is None or aadhaar == "":
        return (False, "Invalid Aadhaar number")
    
    # Check if numeric only
    if not aadhaar.isdigit():
        return (False, "Invalid Aadhaar number")
    
    # Check for exactly 12 digits
    if len(aadhaar) != 12:
        return (False, "Invalid Aadhaar number")
    
    return (True, None)
