package lk.jiat.unibank.transaction.bean;

import jakarta.annotation.security.PermitAll;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import lk.jiat.unibank.core.dto.BranchDto;
import lk.jiat.unibank.core.exception.ValidationException;
import lk.jiat.unibank.core.model.Branch;
import lk.jiat.unibank.core.service.BranchService;

import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.stream.Collectors;

@Stateless
public class BranchServiceBean implements BranchService {

    private static final Logger LOGGER = Logger.getLogger(BranchServiceBean.class.getName());

    @PersistenceContext
    private EntityManager entityManager;

    @Override
    @PermitAll
    public List<BranchDto> getAllActiveBranches() throws ValidationException {
        try {
            TypedQuery<Branch> query = entityManager.createNamedQuery("Branch.findAllActive", Branch.class);
            List<Branch> branches = query.getResultList();

            return branches.stream()
                    .map(this::convertToDto)
                    .collect(Collectors.toList());

        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Failed to retrieve active branches", e);
            throw new ValidationException("Failed to retrieve branches: " + e.getMessage());
        }
    }

    @Override
    @RolesAllowed({"ADMIN", "USER"})
    public BranchDto getBranchById(Long id) throws ValidationException {
        try {
            Branch branch = entityManager.find(Branch.class, id);
            if (branch == null || !branch.isActive()) {
                throw new ValidationException("Branch not found or inactive");
            }
            return convertToDto(branch);
        } catch (Exception e) {
            throw new ValidationException("Failed to retrieve branch: " + e.getMessage());
        }
    }

    @Override
    @PermitAll
    public List<BranchDto> getBranchesByLocation(String location) throws ValidationException {
        try {
            TypedQuery<Branch> query = entityManager.createNamedQuery("Branch.findByLocation", Branch.class);
            query.setParameter("location", "%" + location + "%");

            List<Branch> branches = query.getResultList();
            return branches.stream()
                    .map(this::convertToDto)
                    .collect(Collectors.toList());

        } catch (Exception e) {
            throw new ValidationException("Failed to retrieve branches by location: " + e.getMessage());
        }
    }

    @Override
    @RolesAllowed("ADMIN")
    public long getActiveBranchCount() throws ValidationException {
        try {
            TypedQuery<Long> query = entityManager.createNamedQuery("Branch.countActive", Long.class);
            return query.getSingleResult();
        } catch (Exception e) {
            throw new ValidationException("Failed to retrieve branch count: " + e.getMessage());
        }
    }

    @Override
    @PermitAll
    public boolean isBranchActive(Long id) throws ValidationException {
        try {
            getBranchById(id);
            return true;
        } catch (ValidationException e) {
            return false;
        }
    }

    public Branch getBranchEntityById(Long id) throws ValidationException {
        try {
            Branch branch = entityManager.find(Branch.class, id);
            if (branch == null || !branch.isActive()) {
                throw new ValidationException("Branch not found or inactive");
            }
            return branch;
        } catch (Exception e) {
            throw new ValidationException("Failed to retrieve branch: " + e.getMessage());
        }
    }

    private BranchDto convertToDto(Branch branch) {
        if (branch == null) {
            return null;
        }

        BranchDto dto = new BranchDto();
        dto.setId(branch.getId());
        dto.setName(branch.getName());
        dto.setLocation(branch.getLocation());
        dto.setAddress(branch.getAddress());
        dto.setPhone(branch.getPhone());
        dto.setEmail(branch.getEmail());
        dto.setActive(branch.isActive());
        dto.setCreatedAt(branch.getCreatedAt());
        dto.setUpdatedAt(branch.getUpdatedAt());

        return dto;
    }
}
