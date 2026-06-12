import pytest
from main import calculate_sci_fi

# Test cases for the sci-fi calculator logic
@pytest.mark.parametrize("v1, v2, operation, expected", [
    # Warp Factor (Multiplication)
    (10.0, 5.0, "warp", 50.0),
    (2.5, 4.0, "warp", 10.0),
    (0.0, 100.0, "warp", 0.0),

    # Time Dilation (Division)
    (100.0, 2.0, "dilation", 50.0),
    (10.0, 0.5, "dilation", 20.0),
    (10.0, 0.0, "dilation", 0.0), # Handling division by zero gracefully

    # Energy Output (Addition)
    (50.0, 50.0, "energy", 100.0),
    (1.0, 0.0, "energy", 1.0),
])
def test_calculate_sci_fi_valid(v1, v2, operation, expected):
    """Tests the calculation logic for various valid operations."""
    result = calculate_sci_fi(v1, v2, operation)
    # Using pytest.approx for float comparison
    assert result == pytest.approx(expected)

def test_calculate_sci_fi_invalid_operation():
    """Tests handling of unsupported operations."""
    with pytest.raises(ValueError) as excinfo:
        calculate_sci_fi(10, 5, "unknown_op")
    assert "Unsupported sci-fi operation" in str(excinfo.value)

def test_calculate_sci_fi_type_handling():
    """Tests basic type handling (e.g., non-numeric inputs if types were looser)."""
    # Since we use type hints (float), this test ensures the logic handles standard floats.
    assert calculate_sci_fi(1.1, 2.2, "energy") == pytest.approx(3.3)
