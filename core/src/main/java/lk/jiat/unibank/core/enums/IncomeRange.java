package lk.jiat.unibank.core.enums;

public enum IncomeRange {
    UNDER_25000("Under LKR 25,000"),
    RANGE_25000_50000("LKR 25,000 - 50,000"),
    RANGE_50000_100000("LKR 50,000 - 100,000"),
    RANGE_100000_200000("LKR 100,000 - 200,000"),
    RANGE_200000_500000("LKR 200,000 - 500,000"),
    OVER_500000("Over LKR 500,000");

    private final String description;

    IncomeRange(String description) {
        this.description = description;
    }

    public String getDescription() {
        return description;
    }
}
