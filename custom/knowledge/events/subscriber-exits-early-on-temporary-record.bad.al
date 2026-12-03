codeunit 50903 "SubTBSalesLinePTE"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnAfterValidateEvent, Quantity, false, false)]
    local procedure OnAfterValidateQuantityPTE(var Rec: Record "Sales Line")
    var
        SalesLineLogPTE: Record "Sales Line Log PTE";
    begin
        // No IsTemporary guard: a temporary Sales Line used by a preview writes a log entry.
        SalesLineLogPTE.Init();
        SalesLineLogPTE."Document No." := Rec."Document No.";
        SalesLineLogPTE.Insert(true);
    end;
}
