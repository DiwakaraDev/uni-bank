package lk.jiat.unibank.core.exception;
import jakarta.ejb.ApplicationException;
import java.util.ArrayList;
import java.util.List;


@ApplicationException(rollback = true)
public class RegistrationException extends Exception {

  private static final long serialVersionUID = 1L;

  private String errorCode;
  private List<String> registrationErrors;

  public RegistrationException() {
    super();
    this.registrationErrors = new ArrayList<>();
  }

  public RegistrationException(String message) {
    super(message);
    this.registrationErrors = new ArrayList<>();
  }

  public RegistrationException(String message, Throwable cause) {
    super(message, cause);
    this.registrationErrors = new ArrayList<>();
  }

  public RegistrationException(String message, String errorCode) {
    super(message);
    this.errorCode = errorCode;
    this.registrationErrors = new ArrayList<>();
  }

  public RegistrationException(String message, String errorCode, Throwable cause) {
    super(message, cause);
    this.errorCode = errorCode;
    this.registrationErrors = new ArrayList<>();
  }

  public RegistrationException(String message, List<String> registrationErrors) {
    super(message);
    this.registrationErrors = registrationErrors != null ? registrationErrors : new ArrayList<>();
  }

  public RegistrationException(String message, String errorCode, List<String> registrationErrors, Throwable cause) {
    super(message, cause);
    this.errorCode = errorCode;
    this.registrationErrors = registrationErrors != null ? registrationErrors : new ArrayList<>();
  }

  public String getErrorCode() {
    return errorCode;
  }

  public void setErrorCode(String errorCode) {
    this.errorCode = errorCode;
  }

  public List<String> getRegistrationErrors() {
    return registrationErrors;
  }

  public void setRegistrationErrors(List<String> registrationErrors) {
    this.registrationErrors = registrationErrors != null ? registrationErrors : new ArrayList<>();
  }

  public void addRegistrationError(String error) {
    if (this.registrationErrors == null) {
      this.registrationErrors = new ArrayList<>();
    }
    this.registrationErrors.add(error);
  }

  public boolean hasRegistrationErrors() {
    return registrationErrors != null && !registrationErrors.isEmpty();
  }

  public int getRegistrationErrorCount() {
    return registrationErrors != null ? registrationErrors.size() : 0;
  }

  @Override
  public String toString() {
    StringBuilder sb = new StringBuilder();
    sb.append("RegistrationException{");
    sb.append("message='").append(getMessage()).append('\'');
    if (errorCode != null) {
      sb.append(", errorCode='").append(errorCode).append('\'');
    }
    if (hasRegistrationErrors()) {
      sb.append(", registrationErrors=").append(registrationErrors);
    }
    sb.append('}');
    return sb.toString();
  }
}
