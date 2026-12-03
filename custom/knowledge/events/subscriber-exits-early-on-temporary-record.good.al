codeunit 50902 "SubTBSalesLinePTE"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnAfterValidateEvent, Quantity, false, false)]
    local procedure OnAfterValidateQuantityPTE(var Rec: Record "Sales Line")
    begin
        if Rec.IsTemporary() then
            exit;

        // Logic for database records only.
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line Buffer PTE", OnAfterInsertEvent, '', false, false)]
    local procedure OnAfterInsertSalesLineBufferPTE(var Rec: Record "Sales Line Buffer PTE")
    begin
        // No IsTemporary check: Sales Line Buffer PTE is always temporary by design.
        Rec."Processed PTE" := false;
    end;
}
