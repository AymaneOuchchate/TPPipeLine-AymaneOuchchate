package fr.tp.jenkins;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class CalculatorTest {
    private final Calculator calculator = new Calculator();

    @Test void addsPositiveNumbers() { assertEquals(12, calculator.add(8, 4)); }
    @Test void addsNegativeNumbers() { assertEquals(-12, calculator.add(-8, -4)); }
    @Test void zeroIsNeutralForAddition() { assertEquals(8, calculator.add(8, 0)); }
    @Test void subtractionCanBeNegative() { assertEquals(-4, calculator.subtract(4, 8)); }
    @Test void multipliesNumbers() { assertEquals(32, calculator.multiply(8, 4)); }
    @Test void multiplicationByZeroReturnsZero() { assertEquals(0, calculator.multiply(8, 0)); }
    @Test void dividesWithoutIntegerTruncation() { assertEquals(2.5, calculator.divide(5, 2)); }
    @Test void dividesNegativeNumbers() { assertEquals(-2.5, calculator.divide(-5, 2)); }
    @Test void rejectsDivisionByZero() {
        assertThrows(IllegalArgumentException.class, () -> calculator.divide(5, 0));
    }
    @Test void detectsAdditionOverflow() {
        assertThrows(ArithmeticException.class, () -> calculator.add(Integer.MAX_VALUE, 1));
    }
    @Test void detectsSubtractionOverflow() {
        assertThrows(ArithmeticException.class, () -> calculator.subtract(Integer.MIN_VALUE, 1));
    }
    @Test void detectsMultiplicationOverflow() {
        assertThrows(ArithmeticException.class, () -> calculator.multiply(Integer.MAX_VALUE, 2));
    }
}
