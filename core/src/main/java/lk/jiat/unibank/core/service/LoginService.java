package lk.jiat.unibank.core.service;

import lk.jiat.unibank.core.dto.LoginRequest;
import lk.jiat.unibank.core.dto.LoginResponse;
import lk.jiat.unibank.core.exception.LoginException;
import lk.jiat.unibank.core.model.User;

import jakarta.ejb.Local;

@Local
public interface LoginService {

    LoginResponse authenticateUser(LoginRequest request) throws LoginException;

    User authenticateByEmail(String email, String password) throws LoginException;

    User authenticateByUsername(String username, String password) throws LoginException;

    boolean validateUserStatus(User user) throws LoginException;

    boolean validateAccountStatus(User user) throws LoginException;

    boolean validateUserAndAccountStatus(User user) throws LoginException;

    String determineRedirectUrl(User user);
}
