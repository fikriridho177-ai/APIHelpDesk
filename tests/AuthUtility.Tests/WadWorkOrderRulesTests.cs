using AuthUtility.Api.Wad;
using AuthUtility.Domain.Entities;

namespace AuthUtility.Tests;

// State machine work order lapangan. Status hanya boleh berpindah lewat tabel
// transisi di backend; frontend tidak pernah menentukan status arbitrer.
public class WadWorkOrderRulesTests
{
    [Theory]
    [InlineData(WadWorkOrderStatus.Draft, WadWorkOrderStatus.Assigned)]
    [InlineData(WadWorkOrderStatus.Draft, WadWorkOrderStatus.Cancelled)]
    [InlineData(WadWorkOrderStatus.Assigned, WadWorkOrderStatus.InProgress)]
    [InlineData(WadWorkOrderStatus.Assigned, WadWorkOrderStatus.Cancelled)]
    [InlineData(WadWorkOrderStatus.InProgress, WadWorkOrderStatus.WaitingVerification)]
    [InlineData(WadWorkOrderStatus.InProgress, WadWorkOrderStatus.Cancelled)]
    [InlineData(WadWorkOrderStatus.WaitingVerification, WadWorkOrderStatus.Done)]
    [InlineData(WadWorkOrderStatus.WaitingVerification, WadWorkOrderStatus.NeedsRevision)]
    [InlineData(WadWorkOrderStatus.NeedsRevision, WadWorkOrderStatus.InProgress)]
    [InlineData(WadWorkOrderStatus.NeedsRevision, WadWorkOrderStatus.Cancelled)]
    public void Allows_normal_field_workflow(string current, string target)
    {
        Assert.True(WadWorkOrderRules.CanTransition(current, target));
        Assert.Contains(target, WadWorkOrderRules.AllowedTargets(current));
    }

    [Theory]
    // Petugas tidak boleh melompati verifikasi lalu menyatakan selesai sendiri.
    [InlineData(WadWorkOrderStatus.Draft, WadWorkOrderStatus.Done)]
    [InlineData(WadWorkOrderStatus.Draft, WadWorkOrderStatus.InProgress)]
    [InlineData(WadWorkOrderStatus.Draft, WadWorkOrderStatus.WaitingVerification)]
    [InlineData(WadWorkOrderStatus.Assigned, WadWorkOrderStatus.Done)]
    [InlineData(WadWorkOrderStatus.Assigned, WadWorkOrderStatus.WaitingVerification)]
    [InlineData(WadWorkOrderStatus.Assigned, WadWorkOrderStatus.NeedsRevision)]
    [InlineData(WadWorkOrderStatus.InProgress, WadWorkOrderStatus.Done)]
    [InlineData(WadWorkOrderStatus.InProgress, WadWorkOrderStatus.Assigned)]
    [InlineData(WadWorkOrderStatus.WaitingVerification, WadWorkOrderStatus.InProgress)]
    [InlineData(WadWorkOrderStatus.WaitingVerification, WadWorkOrderStatus.Cancelled)]
    [InlineData(WadWorkOrderStatus.NeedsRevision, WadWorkOrderStatus.WaitingVerification)]
    [InlineData(WadWorkOrderStatus.NeedsRevision, WadWorkOrderStatus.Done)]
    public void Rejects_skip_to_completed(string current, string target)
    {
        Assert.False(WadWorkOrderRules.CanTransition(current, target));
    }

    [Fact]
    public void Returned_work_can_be_started_again()
    {
        var order = new WadWorkOrder
        {
            Id = 1,
            Status = WadWorkOrderStatus.NeedsRevision,
            AssigneeUserId = 77,
            ReturnReason = "Foto sebelum belum terlihat jelas"
        };

        Assert.True(WadWorkOrderRules.CanTransition(order.Status, WadWorkOrderStatus.InProgress));
        Assert.True(WadWorkOrderRules.CanEditResult(order, 77, isManager: false));
        Assert.Equal("Foto sebelum belum terlihat jelas", order.ReturnReason);
    }

    [Theory]
    [InlineData(WadWorkOrderStatus.Done)]
    [InlineData(WadWorkOrderStatus.Cancelled)]
    public void Terminal_status_cannot_transition(string status)
    {
        Assert.True(WadWorkOrderRules.IsTerminal(status));
        Assert.Empty(WadWorkOrderRules.AllowedTargets(status));

        foreach (var target in WadWorkOrderStatus.All)
            Assert.False(WadWorkOrderRules.CanTransition(status, target));
    }

    [Fact]
    public void Unknown_status_is_never_a_valid_source_or_target()
    {
        Assert.Empty(WadWorkOrderRules.AllowedTargets("DONE"));
        Assert.False(WadWorkOrderRules.CanTransition(WadWorkOrderStatus.InProgress, "DONE"));
        Assert.False(WadWorkOrderRules.CanTransition(null, WadWorkOrderStatus.InProgress));
        Assert.False(WadWorkOrderRules.CanTransition(WadWorkOrderStatus.InProgress, null!));
    }

    [Fact]
    public void Verifier_only_decides_on_submitted_work()
    {
        Assert.True(WadWorkOrderRules.CanVerify(WadWorkOrderStatus.WaitingVerification));
        Assert.False(WadWorkOrderRules.CanVerify(WadWorkOrderStatus.InProgress));
        Assert.False(WadWorkOrderRules.CanVerify(WadWorkOrderStatus.Done));
    }

    [Fact]
    public void Only_assignee_edits_unless_manager()
    {
        var order = new WadWorkOrder
        {
            Id = 2,
            Status = WadWorkOrderStatus.InProgress,
            AssigneeUserId = 77
        };

        Assert.True(WadWorkOrderRules.CanEditResult(order, 77, isManager: false));
        Assert.False(WadWorkOrderRules.CanEditResult(order, 91, isManager: false));
        Assert.True(WadWorkOrderRules.CanEditResult(order, 91, isManager: true));

        // Submitted work is frozen for its own assignee until verified.
        order.Status = WadWorkOrderStatus.WaitingVerification;
        Assert.False(WadWorkOrderRules.CanEditResult(order, 77, isManager: false));
    }

    [Fact]
    public void Overdue_uses_operational_date_only()
    {
        var due = new DateOnly(2026, 12, 14);

        Assert.False(WadWorkOrderRules.IsPastDue(null, due));
        Assert.False(WadWorkOrderRules.IsPastDue(due, due));
        Assert.True(WadWorkOrderRules.IsPastDue(due.AddDays(-1), due));
        Assert.False(WadWorkOrderRules.IsPastDue(due.AddDays(1), due));
        Assert.True(WadWorkOrderRules.IsDueSoon(new WadWorkOrder
        {
            DueDate = due,
            Status = WadWorkOrderStatus.Assigned
        }, due));

        // Only open work counts; finished work is never "late" on the dashboard.
        Assert.False(WadWorkOrderRules.IsOverdue(
            new WadWorkOrder
            {
                DueDate = new DateOnly(2026, 12, 1),
                Status = WadWorkOrderStatus.Done
            },
            due));
        Assert.True(WadWorkOrderRules.IsOverdue(
            new WadWorkOrder
            {
                DueDate = new DateOnly(2026, 12, 1),
                Status = WadWorkOrderStatus.Assigned
            },
            due));
    }

    [Fact]
    public void Priority_rank_orders_kritis_first()
    {
        Assert.True(WadWorkOrderRules.PriorityRank(WadWorkOrderPriority.Critical)
            > WadWorkOrderRules.PriorityRank(WadWorkOrderPriority.High));
        Assert.True(WadWorkOrderRules.PriorityRank(WadWorkOrderPriority.High)
            > WadWorkOrderRules.PriorityRank(WadWorkOrderPriority.Normal));
        Assert.True(WadWorkOrderRules.PriorityRank(WadWorkOrderPriority.Normal)
            > WadWorkOrderRules.PriorityRank(WadWorkOrderPriority.Low));

        // Nilai asing tidak boleh membuat dashboard melempar exception.
        Assert.Equal(0, WadWorkOrderRules.PriorityRank("SEDANG"));
        Assert.Equal(0, WadWorkOrderRules.PriorityRank(null));
    }

    [Fact]
    public void Status_and_priority_catalogues_are_closed_sets()
    {
        Assert.Equal(7, WadWorkOrderStatus.All.Length);
        Assert.Equal(WadWorkOrderStatus.All.Length, WadWorkOrderStatus.All.Distinct().Count());
        Assert.All(WadWorkOrderStatus.All, s => Assert.True(WadWorkOrderRules.IsValidStatus(s)));
        Assert.False(WadWorkOrderRules.IsValidStatus("SELESAI "));

        Assert.Equal(4, WadWorkOrderPriority.All.Length);
        Assert.All(WadWorkOrderPriority.All, p => Assert.True(WadWorkOrderRules.IsValidPriority(p)));

        Assert.NotEmpty(WadWorkOrderType.All);
        Assert.All(WadWorkOrderType.All, t => Assert.True(WadWorkOrderRules.IsValidType(t)));
    }

    [Fact]
    public void Doer_role_is_checked_apart_from_status_legality()
    {
        var assigned = new WadWorkOrder
        {
            Id = 9, Status = WadWorkOrderStatus.Assigned, AssigneeUserId = 17,
            WorkType = WadWorkOrderType.Other, Priority = WadWorkOrderPriority.Normal, CreatedByUserId = 1
        };

        // Peran: hanya pemegang penugasan, admin boleh menolong.
        Assert.True(WadWorkOrderRules.IsDoer(assigned, 17, false));
        Assert.False(WadWorkOrderRules.IsDoer(assigned, 45, false));
        Assert.True(WadWorkOrderRules.IsDoer(assigned, 45, true));
        Assert.False(WadWorkOrderRules.IsDoer(null, 17, true));

        // Status: pertanyaan terpisah, supaya 403 tidak menyamarkan 409.
        Assert.False(WadWorkOrderRules.CanTransition(WadWorkOrderStatus.Draft, WadWorkOrderStatus.WaitingVerification));
        Assert.True(WadWorkOrderRules.CanTransition(WadWorkOrderStatus.Assigned, WadWorkOrderStatus.InProgress));
    }
}
