namespace AuthUtility.Domain.Entities;

// Read model for the existing HelpDesk vwUtlUser view; not used to update users.
public class RequesterUserProfile
{
    public int Id { get; set; }
    public string? Name { get; set; }
    public string? Email { get; set; }
    public string? Phone { get; set; }
    public int? CompanyId { get; set; }
    public string? DeptId { get; set; }
    public string? Department { get; set; }
    public bool Active { get; set; }
}
