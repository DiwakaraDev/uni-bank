package lk.jiat.unibank.core.service;

import lk.jiat.unibank.core.dto.RegistrationRequest;
import lk.jiat.unibank.core.dto.RegistrationResponse;
import lk.jiat.unibank.core.exception.RegistrationException;
import lk.jiat.unibank.core.exception.ValidationException;
import lk.jiat.unibank.core.model.User;
import lk.jiat.unibank.core.enums.UserStatus;

import jakarta.ejb.Local;
import java.util.List;

@Local
public interface UserService {

    RegistrationResponse registerUser(RegistrationRequest request) throws RegistrationException;

    boolean validate(String email, String password);

    User getUserByEmail(String email) throws ValidationException;

    User getUserByUsername(String username) throws ValidationException;

    boolean emailExists(String email);

    boolean usernameExists(String username);

    boolean nationalIdExists(String nationalId);

    List<User> getUsersByStatus(String status, String searchTerm) throws ValidationException;

    boolean updateUserStatus(String userId, UserStatus newStatus, String reason);

    User getUserById(String userId) throws ValidationException;
}
