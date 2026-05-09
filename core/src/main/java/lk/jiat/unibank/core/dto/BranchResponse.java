package lk.jiat.unibank.core.dto;

import java.util.List;

public class BranchResponse extends ResponsDTO {

    private List<BranchDto> branches;
    private int totalCount;

    public BranchResponse() {
        super();
    }

    public BranchResponse(boolean success, String message) {
        super(success, message);
    }

    public BranchResponse(boolean success, String message, List<BranchDto> branches) {
        super(success, message);
        this.branches = branches;
        this.totalCount = branches != null ? branches.size() : 0;
    }

    public BranchResponse(boolean success, String message, List<BranchDto> branches, int totalCount) {
        super(success, message);
        this.branches = branches;
        this.totalCount = totalCount;
    }

    public List<BranchDto> getBranches() {
        return branches;
    }

    public void setBranches(List<BranchDto> branches) {
        this.branches = branches;
        this.totalCount = branches != null ? branches.size() : 0;
    }

    public int getTotalCount() {
        return totalCount;
    }

    public void setTotalCount(int totalCount) {
        this.totalCount = totalCount;
    }

    @Override
    public String toString() {
        return "BranchResponse{" +
                "success=" + isSuccess() +
                ", message='" + getMessage() + '\'' +
                ", branches=" + (branches != null ? branches.size() : 0) + " items" +
                ", totalCount=" + totalCount +
                '}';
    }
}
