package lk.jiat.unibank.core.enums;

public enum UserStatus {
    PENDING("Pending approval"),
    ACTIVE("Active"),
    SUSPENDED("Suspended"),
    DEACTIVATED("Deactivated");

    private final String description;

    UserStatus(String description) {
        this.description = description;
    }

    public String getDescription() {
        return description;
    }
}
