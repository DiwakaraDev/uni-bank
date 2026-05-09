package lk.jiat.unibank.core.exception;

import jakarta.ejb.ApplicationException;
import java.util.ArrayList;
import java.util.List;

@ApplicationException(rollback = true)
public class ValidationException extends Exception {

    private static final long serialVersionUID = 1L;

    private String errorCode;
    private List<String> validationErrors;

    public ValidationException() {
        super();
        this.validationErrors = new ArrayList<>();
    }

    public ValidationException(String message) {
        super(message);
        this.validationErrors = new ArrayList<>();
    }

    public ValidationException(String message, Throwable cause) {
        super(message, cause);
        this.validationErrors = new ArrayList<>();
    }

    public ValidationException(String message, String errorCode) {
        super(message);
        this.errorCode = errorCode;
        this.validationErrors = new ArrayList<>();
    }

    public ValidationException(String message, String errorCode, Throwable cause) {
        super(message, cause);
        this.errorCode = errorCode;
        this.validationErrors = new ArrayList<>();
    }

    public ValidationException(String message, List<String> validationErrors) {
        super(message);
        this.validationErrors = validationErrors != null ? validationErrors : new ArrayList<>();
    }

    public ValidationException(String message, String errorCode, List<String> validationErrors, Throwable cause) {
        super(message, cause);
        this.errorCode = errorCode;
        this.validationErrors = validationErrors != null ? validationErrors : new ArrayList<>();
    }

    public String getErrorCode() {
        return errorCode;
    }

    public void setErrorCode(String errorCode) {
        this.errorCode = errorCode;
    }

    public List<String> getValidationErrors() {
        return validationErrors;
    }

    public void setValidationErrors(List<String> validationErrors) {
        this.validationErrors = validationErrors != null ? validationErrors : new ArrayList<>();
    }

    public void addValidationError(String error) {
        if (this.validationErrors == null) {
            this.validationErrors = new ArrayList<>();
        }
        this.validationErrors.add(error);
    }

    public boolean hasValidationErrors() {
        return validationErrors != null && !validationErrors.isEmpty();
    }

    public int getValidationErrorCount() {
        return validationErrors != null ? validationErrors.size() : 0;
    }

    @Override
    public String toString() {
        StringBuilder sb = new StringBuilder();
        sb.append("ValidationException{");
        sb.append("message='").append(getMessage()).append('\'');
        if (errorCode != null) {
            sb.append(", errorCode='").append(errorCode).append('\'');
        }
        if (hasValidationErrors()) {
            sb.append(", validationErrors=").append(validationErrors);
        }
        sb.append('}');
        return sb.toString();
    }
}
