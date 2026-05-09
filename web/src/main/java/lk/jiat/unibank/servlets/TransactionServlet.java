package lk.jiat.unibank.servlets;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import jakarta.ejb.EJB;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lk.jiat.unibank.core.dto.ResponsDTO;
import lk.jiat.unibank.core.model.Account;
import lk.jiat.unibank.core.service.TransactionService;
import lk.jiat.unibank.core.model.Transaction;
import lk.jiat.unibank.core.util.PDFReceiptGenerator;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.stream.Collectors;
import java.util.Base64;

@WebServlet("/api/transactions/*")
public class TransactionServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(TransactionServlet.class.getName());
    
    @EJB
    private TransactionService transactionService;
    
    @PersistenceContext(unitName = "UniBankPU")
    private EntityManager entityManager;
    
    private final Gson gson = new GsonBuilder()
        .registerTypeAdapter(LocalDateTime.class, new LocalDateTimeAdapter())
        .create();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo();
        
        if ("/transfer".equals(pathInfo)) {
            handleTransfer(request, response);
        } else if ("/cancel".equals(pathInfo)) {
            handleCancelTransfer(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    private void handleTransfer(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            String body = request.getReader().lines().collect(Collectors.joining());
            TransferRequest transferRequest = gson.fromJson(body, TransferRequest.class);
            
            if (!isValidTransferRequest(transferRequest)) {
                sendJsonResponse(response, new ResponsDTO(false, "Invalid transfer request", "INVALID_REQUEST"));
                return;
            }
            
            Account fromAccount = findAccountByNumber(transferRequest.getFromAccountId());
            Account toAccount = findAccountByNumber(transferRequest.getToAccountId());
            
            if (fromAccount == null) {
                sendJsonResponse(response, new ResponsDTO(false, "Source account not found", "INVALID_ACCOUNT"));
                return;
            }
            
            if (toAccount == null) {
                sendJsonResponse(response, new ResponsDTO(false, "Destination account not found", "INVALID_ACCOUNT"));
                return;
            }
            
            ResponsDTO result;
            if ("scheduled".equals(transferRequest.getTransferType())) {
                // Handle scheduled transfer
                LocalDateTime scheduledTime = LocalDateTime.parse(
                    transferRequest.getScheduledTime(), 
                    DateTimeFormatter.ISO_LOCAL_DATE_TIME
                );
                
                result = transactionService.scheduleTransfer(
                    fromAccount.getId(),
                    toAccount.getId(),
                    transferRequest.getAmount(),
                    transferRequest.getDescription(),
                    scheduledTime
                );
            } else {
                result = transactionService.processImmediateTransfer(
                    fromAccount.getId(),
                    toAccount.getId(),
                    transferRequest.getAmount(),
                    transferRequest.getDescription()
                );
                
                if (result.isSuccess() && "immediate".equals(transferRequest.getTransferType())) {
                    TypedQuery<Transaction> debitQuery = entityManager.createQuery(
                        "SELECT t FROM Transaction t WHERE t.account = :account AND t.type = 'DEBIT' " +
                        "ORDER BY t.timestamp DESC", Transaction.class);
                    debitQuery.setParameter("account", fromAccount);
                    debitQuery.setMaxResults(1);
                    Transaction debitTx = debitQuery.getSingleResult();

                    TypedQuery<Transaction> creditQuery = entityManager.createQuery(
                        "SELECT t FROM Transaction t WHERE t.account = :account AND t.type = 'CREDIT' " +
                        "ORDER BY t.timestamp DESC", Transaction.class);
                    creditQuery.setParameter("account", toAccount);
                    creditQuery.setMaxResults(1);
                    Transaction creditTx = creditQuery.getSingleResult();

                    byte[] pdfBytes = PDFReceiptGenerator.generateTransferReceipt(debitTx, creditTx, fromAccount, toAccount);
                    
                    result.setPdfReceipt(Base64.getEncoder().encodeToString(pdfBytes));
                }
            }
            
            sendJsonResponse(response, result);
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error processing transfer", e);
            sendJsonResponse(response, new ResponsDTO(false, "Transfer failed: " + e.getMessage(), "SYSTEM_ERROR"));
        }
    }
    
    private Account findAccountByNumber(String accountNumber) {
        try {
            TypedQuery<Account> query = entityManager.createNamedQuery(
                "Account.findByAccountNumber", Account.class);
            query.setParameter("accountNumber", accountNumber);
            return query.getSingleResult();
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Failed to find account: " + accountNumber, e);
            return null;
        }
    }
    
    private void handleCancelTransfer(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            String body = request.getReader().lines().collect(Collectors.joining());
            CancelRequest cancelRequest = gson.fromJson(body, CancelRequest.class);
            
            ResponsDTO result = transactionService.cancelScheduledTransfer(cancelRequest.getTransactionId());
            sendJsonResponse(response, result);
            
        } catch (Exception e) {
            sendJsonResponse(response, new ResponsDTO(false, "Failed to cancel transfer: " + e.getMessage(), "SYSTEM_ERROR"));
        }
    }
    
    private boolean isValidTransferRequest(TransferRequest request) {
        return request != null &&
               request.getFromAccountId() != null &&
               request.getToAccountId() != null &&
               request.getAmount() != null &&
               request.getAmount().compareTo(BigDecimal.ZERO) > 0 &&
               request.getTransferType() != null &&
               ("immediate".equals(request.getTransferType()) || 
                ("scheduled".equals(request.getTransferType()) && request.getScheduledTime() != null));
    }
    
    private void sendJsonResponse(HttpServletResponse response, Object data) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(gson.toJson(data));
    }
    
    private static class TransferRequest {
        private String fromAccountId;
        private String toAccountId;
        private BigDecimal amount;
        private String description;
        private String transferType;
        private String scheduledTime;
        
        // Getters and setters
        public String getFromAccountId() { return fromAccountId; }
        public void setFromAccountId(String fromAccountId) { this.fromAccountId = fromAccountId; }
        
        public String getToAccountId() { return toAccountId; }
        public void setToAccountId(String toAccountId) { this.toAccountId = toAccountId; }
        
        public BigDecimal getAmount() { return amount; }
        public void setAmount(BigDecimal amount) { this.amount = amount; }
        
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
        
        public String getTransferType() { return transferType; }
        public void setTransferType(String transferType) { this.transferType = transferType; }
        
        public String getScheduledTime() { return scheduledTime; }
        public void setScheduledTime(String scheduledTime) { this.scheduledTime = scheduledTime; }
    }
    
    private static class CancelRequest {
        private Long transactionId;
        
        public Long getTransactionId() { return transactionId; }
        public void setTransactionId(Long transactionId) { this.transactionId = transactionId; }
    }
}
