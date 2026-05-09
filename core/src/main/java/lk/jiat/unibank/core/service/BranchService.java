package lk.jiat.unibank.core.service;

import jakarta.ejb.Remote;
import lk.jiat.unibank.core.dto.BranchDto;
import lk.jiat.unibank.core.exception.ValidationException;

import java.util.List;

@Remote
public interface BranchService {

    List<BranchDto> getAllActiveBranches() throws ValidationException;

    BranchDto getBranchById(Long id) throws ValidationException;

    List<BranchDto> getBranchesByLocation(String location) throws ValidationException;

    long getActiveBranchCount() throws ValidationException;

    boolean isBranchActive(Long id) throws ValidationException;
}
