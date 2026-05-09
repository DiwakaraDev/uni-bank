package lk.jiat.unibank.core.dto;

import java.time.LocalDateTime;

public class RegistrationResponse extends ResponsDTO {

    private String userId;
    private String accountNumber;
    private String username;
    private String email;
    private String redirectUrl;
    private LocalDateTime registrationTime;

    public RegistrationResponse() {
        super();
    }

    public RegistrationResponse(boolean success, String message) {
        super(success, message);
    }

    public RegistrationResponse(boolean success, String message, String userId,
                                String accountNumber, String username, String email) {
        super(success, message);
        this.userId = userId;
        this.accountNumber = accountNumber;
        this.username = username;
        this.email = email;
        this.registrationTime = LocalDateTime.now();
    }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public String getAccountNumber() { return accountNumber; }
    public void setAccountNumber(String accountNumber) { this.accountNumber = accountNumber; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getRedirectUrl() { return redirectUrl; }
    public void setRedirectUrl(String redirectUrl) { this.redirectUrl = redirectUrl; }

    public LocalDateTime getRegistrationTime() { return registrationTime; }
    public void setRegistrationTime(LocalDateTime registrationTime) { this.registrationTime = registrationTime; }
}
