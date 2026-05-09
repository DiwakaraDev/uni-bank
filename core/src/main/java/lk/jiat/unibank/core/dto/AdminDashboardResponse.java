package lk.jiat.unibank.core.dto;

import java.io.Serializable;

public class AdminDashboardResponse implements Serializable {
    private int totalUsers;
    private int totalAccounts;
    private double totalBalance;
    private int totalTransactions;
    private int pendingUsers;
    private int pendingAccounts;

    public AdminDashboardResponse() {
    }

    public AdminDashboardResponse(int totalUsers, int totalAccounts, double totalBalance, int totalTransactions, int pendingUsers, int pendingAccounts) {
        this.totalUsers = totalUsers;
        this.totalAccounts = totalAccounts;
        this.totalBalance = totalBalance;
        this.totalTransactions = totalTransactions;
        this.pendingUsers = pendingUsers;
        this.pendingAccounts = pendingAccounts;
    }

    public int getTotalUsers() {
        return totalUsers;
    }

    public void setTotalUsers(int totalUsers) {
        this.totalUsers = totalUsers;
    }

    public int getTotalAccounts() {
        return totalAccounts;
    }

    public void setTotalAccounts(int totalAccounts) {
        this.totalAccounts = totalAccounts;
    }

    public double getTotalBalance() {
        return totalBalance;
    }

    public void setTotalBalance(double totalBalance) {
        this.totalBalance = totalBalance;
    }

    public int getTotalTransactions() {
        return totalTransactions;
    }

    public void setTotalTransactions(int totalTransactions) {
        this.totalTransactions = totalTransactions;
    }

    public int getPendingUsers() {
        return pendingUsers;
    }

    public void setPendingUsers(int pendingUsers) {
        this.pendingUsers = pendingUsers;
    }

    public int getPendingAccounts() {
        return pendingAccounts;
    }

    public void setPendingAccounts(int pendingAccounts) {
        this.pendingAccounts = pendingAccounts;
    }
}
