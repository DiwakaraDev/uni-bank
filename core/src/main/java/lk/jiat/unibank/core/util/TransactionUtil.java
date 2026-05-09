package lk.jiat.unibank.core.util;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Random;

public class TransactionUtil {
    private static final DateTimeFormatter REF_DATE_FORMAT = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");
    private static final Random RANDOM = new Random();

    public static String generateReferenceNumber() {
        String timestamp = LocalDateTime.now().format(REF_DATE_FORMAT);
        String randomNum = String.format("%03d", RANDOM.nextInt(1000));
        return String.format("TRX-%s-%s", timestamp, randomNum);
    }

    public static String maskAccountNumber(String accountNumber) {
        if (accountNumber == null || accountNumber.length() < 3) {
            return "***";
        }
        int length = accountNumber.length();
        return "*".repeat(length - 3) + accountNumber.substring(length - 3);
    }
} 