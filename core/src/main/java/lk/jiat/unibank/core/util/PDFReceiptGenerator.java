package lk.jiat.unibank.core.util;

import com.itextpdf.kernel.colors.ColorConstants;
import com.itextpdf.kernel.colors.DeviceRgb;
import com.itextpdf.kernel.font.PdfFont;
import com.itextpdf.kernel.font.PdfFontFactory;
import com.itextpdf.kernel.geom.PageSize;
import com.itextpdf.kernel.pdf.PdfDocument;
import com.itextpdf.kernel.pdf.PdfWriter;
import com.itextpdf.layout.Document;
import com.itextpdf.layout.borders.SolidBorder;
import com.itextpdf.layout.element.*;
import com.itextpdf.layout.properties.TextAlignment;
import com.itextpdf.layout.properties.UnitValue;
import lk.jiat.unibank.core.model.Account;
import lk.jiat.unibank.core.model.Transaction;
import lk.jiat.unibank.core.util.TransactionUtil;

import java.io.ByteArrayOutputStream;
import java.time.format.DateTimeFormatter;
import java.util.Locale;
import java.util.logging.Logger;
import java.util.logging.Level;

public class PDFReceiptGenerator {
    
    private static final Logger LOGGER = Logger.getLogger(PDFReceiptGenerator.class.getName());
    private static final DeviceRgb PRIMARY_COLOR = new DeviceRgb(0, 123, 255);
    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("dd MMM yyyy HH:mm:ss", Locale.ENGLISH);
    
    public static byte[] generateTransferReceipt(Transaction debitTx, Transaction creditTx, Account fromAccount, Account toAccount) {
        try {
            if (debitTx == null || fromAccount == null || toAccount == null) {
                LOGGER.severe("Cannot generate receipt: One or more required parameters are null");
                throw new IllegalArgumentException("Required transaction or account data is missing");
            }

            ByteArrayOutputStream baos = new ByteArrayOutputStream();
            PdfWriter writer = new PdfWriter(baos);
            PdfDocument pdf = new PdfDocument(writer);
            Document document = new Document(pdf, PageSize.A4);
            
            PdfFont font = PdfFontFactory.createFont();
            document.setFont(font);
            
            addHeader(document);
            
            Paragraph title = new Paragraph("Transfer Receipt")
                .setFontSize(24)
                .setFontColor(PRIMARY_COLOR)
                .setTextAlignment(TextAlignment.CENTER)
                .setMarginTop(20)
                .setMarginBottom(30);
            document.add(title);
            
            Table table = new Table(new float[]{1, 1})
                .setWidth(UnitValue.createPercentValue(100))
                .setMarginBottom(20);
            
            table.addCell(createCell("Transaction Details", 2, true));
            
            table.addCell(createCell("Reference Number:"));
            table.addCell(createCell(getStringValue(debitTx.getReferenceNumber(), "N/A")));
            
            table.addCell(createCell("Date & Time:"));
            table.addCell(createCell(debitTx.getTimestamp() != null ? 
                debitTx.getTimestamp().format(DATE_FORMATTER) : "N/A"));
            
            table.addCell(createCell("From Account:"));
            table.addCell(createCell(TransactionUtil.maskAccountNumber(fromAccount.getAccountNumber())));
            
            table.addCell(createCell("To Account:"));
            table.addCell(createCell(TransactionUtil.maskAccountNumber(toAccount.getAccountNumber())));
            
            table.addCell(createCell("Amount:"));
            table.addCell(createCell(debitTx.getAmount() != null ? 
                String.format("LKR %.2f", debitTx.getAmount()) : "N/A"));
            
            table.addCell(createCell("Description:"));
            table.addCell(createCell(getStringValue(debitTx.getDescription(), "N/A")));
            
            table.addCell(createCell("Status:"));
            table.addCell(createCell("COMPLETED")
                .setFontColor(ColorConstants.GREEN));
            
            document.add(table);
            
            addFooter(document);
            
            document.close();
            return baos.toByteArray();
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Failed to generate transfer receipt", e);
            throw new RuntimeException("Failed to generate transfer receipt", e);
        }
    }
    
    private static void addHeader(Document document) {
        try {
            Paragraph header = new Paragraph("UniBank")
                .setFontSize(28)
                .setFontColor(PRIMARY_COLOR)
                .setTextAlignment(TextAlignment.CENTER)
                .setMarginTop(20)
                .setMarginBottom(10);
            
            Paragraph subHeader = new Paragraph("Electronic Transfer Receipt")
                .setFontSize(14)
                .setFontColor(ColorConstants.GRAY)
                .setTextAlignment(TextAlignment.CENTER)
                .setMarginBottom(20);
            
            document.add(header);
            document.add(subHeader);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error adding header to PDF", e);
            throw e;
        }
    }
    
    private static void addFooter(Document document) {
        try {
            Paragraph footer = new Paragraph(
                "This is an electronically generated receipt and does not require a signature. " +
                "Please retain this receipt for your records. For any queries, please contact our customer support."
            )
                .setFontSize(10)
                .setFontColor(ColorConstants.GRAY)
                .setTextAlignment(TextAlignment.CENTER)
                .setMarginTop(30);
            
            document.add(footer);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error adding footer to PDF", e);
            throw e;
        }
    }
    
    private static Cell createCell(String text) {
        try {
            return new Cell()
                .add(new Paragraph(getStringValue(text, "")))
                .setPadding(8)
                .setBorder(new SolidBorder(ColorConstants.LIGHT_GRAY, 1));
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error creating cell with text: " + text, e);
            throw e;
        }
    }
    
    private static Cell createCell(String text, int colspan, boolean isHeader) {
        try {
            Cell cell = new Cell(1, colspan)
                .add(new Paragraph(getStringValue(text, "")))
                .setPadding(10);
            
            if (isHeader) {
                cell.setBackgroundColor(PRIMARY_COLOR)
                    .setFontColor(ColorConstants.WHITE)
                    .setBold();
            } else {
                cell.setBorder(new SolidBorder(ColorConstants.LIGHT_GRAY, 1));
            }
            
            return cell;
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error creating cell with text: " + text + ", colspan: " + colspan, e);
            throw e;
        }
    }

    private static String getStringValue(String value, String defaultValue) {
        return value != null && !value.trim().isEmpty() ? value.trim() : defaultValue;
    }
} 