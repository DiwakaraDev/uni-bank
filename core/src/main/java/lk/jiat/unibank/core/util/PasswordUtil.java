package lk.jiat.unibank.core.util;

import org.mindrot.jbcrypt.BCrypt;
import java.security.SecureRandom;
import java.util.logging.Logger;

public class PasswordUtil {

    private static final Logger LOGGER = Logger.getLogger(PasswordUtil.class.getName());
    private static final int BCRYPT_ROUNDS = 12;

    public static String hashPassword(String password) {
        if (password == null || password.trim().isEmpty()) {
            throw new IllegalArgumentException("Password cannot be null or empty");
        }

        try {
            String salt = BCrypt.gensalt(BCRYPT_ROUNDS);
            String hashedPassword = BCrypt.hashpw(password, salt);

            LOGGER.info("Password hashed successfully using BCrypt");
            return hashedPassword;

        } catch (Exception e) {
            LOGGER.severe("Error hashing password with BCrypt: " + e.getMessage());
            throw new RuntimeException("Error hashing password", e);
        }
    }

    public static boolean verifyPassword(String password, String hashedPassword) {
        if (password == null || hashedPassword == null) {
            return false;
        }

        try {
            boolean matches = BCrypt.checkpw(password, hashedPassword);
            LOGGER.info("Password verification " + (matches ? "successful" : "failed"));
            return matches;

        } catch (Exception e) {
            LOGGER.severe("Error verifying password with BCrypt: " + e.getMessage());
            return false;
        }
    }

    public static String generateAccountNumber() {
        SecureRandom random = new SecureRandom();
        StringBuilder accountNumber = new StringBuilder();

        accountNumber.append(random.nextInt(9) + 1);

        for (int i = 0; i < 9; i++) {
            accountNumber.append(random.nextInt(10));
        }

        return accountNumber.toString();
    }

    private static String generateSalt() {
        return BCrypt.gensalt(BCRYPT_ROUNDS);
    }

    public static boolean isPasswordValid(String password) {
        if (password == null || password.length() < 8) {
            return false;
        }

        boolean hasUppercase = password.matches(".*[A-Z].*");

        boolean hasLowercase = password.matches(".*[a-z].*");

        boolean hasDigit = password.matches(".*\\d.*");

        boolean hasSpecialChar = password.matches(".*[!@#$%^&*()_+\\-=\\[\\]{};':\"\\\\|,.<>\\/?].*");

        return hasUppercase && hasLowercase && hasDigit && hasSpecialChar;
    }

    public static String generateSecurePassword(int length) {
        if (length < 8) {
            length = 8;
        }

        String upperCase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        String lowerCase = "abcdefghijklmnopqrstuvwxyz";
        String digits = "0123456789";
        String specialChars = "!@#$%^&*()_+-=[]{}|;':\"\\,.<>?";
        String allChars = upperCase + lowerCase + digits + specialChars;

        SecureRandom random = new SecureRandom();
        StringBuilder password = new StringBuilder();

        password.append(upperCase.charAt(random.nextInt(upperCase.length())));
        password.append(lowerCase.charAt(random.nextInt(lowerCase.length())));
        password.append(digits.charAt(random.nextInt(digits.length())));
        password.append(specialChars.charAt(random.nextInt(specialChars.length())));

        for (int i = 4; i < length; i++) {
            password.append(allChars.charAt(random.nextInt(allChars.length())));
        }

        char[] passwordArray = password.toString().toCharArray();
        for (int i = 0; i < passwordArray.length; i++) {
            int randomIndex = random.nextInt(passwordArray.length);
            char temp = passwordArray[i];
            passwordArray[i] = passwordArray[randomIndex];
            passwordArray[randomIndex] = temp;
        }

        return new String(passwordArray);
    }
}
