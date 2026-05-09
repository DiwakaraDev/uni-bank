package lk.jiat.unibank.core.exception;

public class LoginException extends Exception {

  private String errorCode;

  public LoginException(String message) {
    super(message);
  }

  public LoginException(String message, Throwable cause) {
    super(message, cause);
  }

  public LoginException(String message, String errorCode) {
    super(message);
    this.errorCode = errorCode;
  }

  public LoginException(String message, String errorCode, Throwable cause) {
    super(message, cause);
    this.errorCode = errorCode;
  }

  public String getErrorCode() {
    return errorCode;
  }

  public void setErrorCode(String errorCode) {
    this.errorCode = errorCode;
  }
}
