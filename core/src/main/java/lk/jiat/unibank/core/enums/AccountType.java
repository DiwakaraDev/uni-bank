package lk.jiat.unibank.core.enums;

public enum AccountType {
    SAVINGS("Savings Account"),
    CURRENT("Current Account"),
    STUDENT("Student Account"),
    SENIOR("Senior Citizen Account");

    private final String description;

    AccountType(String description) {
        this.description = description;
    }

    public String getDescription() {
        return description;
    }
}
