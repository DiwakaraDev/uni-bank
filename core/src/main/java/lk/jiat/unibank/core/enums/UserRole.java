package lk.jiat.unibank.core.enums;

public enum UserRole {
    ADMIN("Administrator"),
    USER("Regular User");

    private final String description;

    UserRole(String description) {
        this.description = description;
    }

    public String getDescription() {
        return description;
    }
}
