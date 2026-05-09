package lk.jiat.unibank.core.dto;

import java.io.Serializable;
import java.time.LocalDateTime;

public class ResponsDTO implements Serializable {

    private boolean success;
    private String message;
    private LocalDateTime timestamp;
    private String errorCode;
    private String pdfReceipt;  // Base64 encoded PDF receipt

    public ResponsDTO() {
        this.timestamp = LocalDateTime.now();
    }

    public ResponsDTO(boolean success, String message) {
        this();
        this.success = success;
        this.message = message;
    }

    public ResponsDTO(boolean success, String message, String errorCode) {
        this(success, message);
        this.errorCode = errorCode;
    }

    public boolean isSuccess() {
        return success;
    }

    public void setSuccess(boolean success) {
        this.success = success;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public LocalDateTime getTimestamp() {
        return timestamp;
    }

    public void setTimestamp(LocalDateTime timestamp) {
        this.timestamp = timestamp;
    }

    public String getErrorCode() {
        return errorCode;
    }

    public void setErrorCode(String errorCode) {
        this.errorCode = errorCode;
    }

    public String getPdfReceipt() {
        return pdfReceipt;
    }

    public void setPdfReceipt(String pdfReceipt) {
        this.pdfReceipt = pdfReceipt;
    }

    @Override
    public String toString() {
        return "ResponsDTO{" +
                "success=" + success +
                ", message='" + message + '\'' +
                ", timestamp=" + timestamp +
                ", errorCode='" + errorCode + '\'' +
                '}';
    }
}
