package fr.tp.jenkins;

public final class Main {
    private Main() { }

    public static void main(String[] args) {
        var calculator = new Calculator();
        System.out.println("TP Jenkins Pipeline - Aymane Ouchchate");
        System.out.println("Addition : 8 + 4 = " + calculator.add(8, 4));
        System.out.println("Soustraction : 8 - 4 = " + calculator.subtract(8, 4));
        System.out.println("Multiplication : 8 * 4 = " + calculator.multiply(8, 4));
        System.out.println("Division : 8 / 4 = " + calculator.divide(8, 4));
    }
}
