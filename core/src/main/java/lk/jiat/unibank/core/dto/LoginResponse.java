package lk.jiat.unibank.core.dto;

import java.time.LocalDateTime;
import java.util.Map;

public class LoginResponse extends ResponsDTO {

    private String userId;
    private String username;
    private String email;
    private String firstName;
    private String lastName;
    private String userRole;
    private String userStatus;
    private String accountId;
    private String redirectUrl;
    private LocalDateTime loginTime;
    private Map<String, String> errors;

    public LoginResponse() {
        super();
    }

    public LoginResponse(boolean success, String message) {
        super(success, message);
    }

    public LoginResponse(boolean success, String message, String userId, String username,
                         String email, String firstName, String lastName, String userRole) {
        super(success, message);
        this.userId = userId;
        this.username = username;
        this.email = email;
        this.firstName = firstName;
        this.lastName = lastName;
        this.userRole = userRole;
        this.loginTime = LocalDateTime.now();
    }

    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getFirstName() {
        return firstName;
    }

    public void setFirstName(String firstName) {
        this.firstName = firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public void setLastName(String lastName) {
        this.lastName = lastName;
    }

    public String getUserRole() {
        return userRole;
    }

    public void setUserRole(String userRole) {
        this.userRole = userRole;
    }

    public String getUserStatus() {
        return userStatus;
    }

    public void setUserStatus(String userStatus) {
        this.userStatus = userStatus;
    }

    public String getAccountId() {
        return accountId;
    }

    public void setAccountId(String accountId) {
        this.accountId = accountId;
    }

    public String getRedirectUrl() {
        return redirectUrl;
    }

    public void setRedirectUrl(String redirectUrl) {
        this.redirectUrl = redirectUrl;
    }

    public LocalDateTime getLoginTime() {
        return loginTime;
    }

    public void setLoginTime(LocalDateTime loginTime) {
        this.loginTime = loginTime;
    }

    public Map<String, String> getErrors() {
        return errors;
    }

    public void setErrors(Map<String, String> errors) {
        this.errors = errors;
    }

    @Override
    public String toString() {
        return "LoginResponse{" +
                "success=" + isSuccess() +
                ", message='" + getMessage() + '\'' +
                ", userId='" + userId + '\'' +
                ", username='" + username + '\'' +
                ", email='" + email + '\'' +
                ", userRole='" + userRole + '\'' +
                ", accountId='" + accountId + '\'' +
                ", loginTime=" + loginTime +
                '}';
    }
}
