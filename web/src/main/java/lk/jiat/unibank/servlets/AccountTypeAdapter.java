package lk.jiat.unibank.servlets;

import com.google.gson.TypeAdapter;
import com.google.gson.stream.JsonWriter;
import com.google.gson.stream.JsonReader;
import lk.jiat.unibank.core.model.Account;
import lk.jiat.unibank.core.model.User;
import lk.jiat.unibank.core.model.Branch;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class AccountTypeAdapter extends TypeAdapter<Account> {
    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ISO_LOCAL_DATE_TIME;

    @Override
    public void write(JsonWriter out, Account account) throws IOException {
        if (account == null) {
            out.nullValue();
            return;
        }

        out.beginObject();
        
        out.name("id").value(account.getId());
        out.name("accountNumber").value(account.getAccountNumber());
        out.name("accountType").value(account.getAccountType().name());
        out.name("balance").value(account.getBalance());
        out.name("status").value(account.getStatus().name());
        out.name("initialDeposit").value(account.getInitialDeposit());
        
        LocalDateTime createdAt = account.getCreatedAt();
        if (createdAt != null) {
            out.name("createdAt").value(createdAt.format(DATE_FORMATTER));
        } else {
            out.name("createdAt").nullValue();
        }
        
        LocalDateTime updatedAt = account.getUpdatedAt();
        if (updatedAt != null) {
            out.name("updatedAt").value(updatedAt.format(DATE_FORMATTER));
        } else {
            out.name("updatedAt").nullValue();
        }
        
        User user = account.getUser();
        if (user != null) {
            out.name("user");
            out.beginObject();
            out.name("id").value(user.getId());
            out.name("firstName").value(user.getFirstName());
            out.name("lastName").value(user.getLastName());
            out.name("email").value(user.getEmail());
            out.name("phone").value(user.getPhone());
            out.name("nationalId").value(user.getNationalId());
            out.endObject();
        } else {
            out.name("user").nullValue();
        }

        Branch branch = account.getBranch();
        if (branch != null) {
            out.name("branch");
            out.beginObject();
            out.name("id").value(branch.getId());
            out.name("name").value(branch.getName());
            out.name("location").value(branch.getLocation());
            out.name("phone").value(branch.getPhone());
            out.name("email").value(branch.getEmail());
            out.endObject();
        } else {
            out.name("branch").nullValue();
        }

        out.endObject();
    }

    @Override
    public Account read(JsonReader in) throws IOException {
        return null;
    }
} 