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

    [EventSubscriber(ObjectType::Table, Database::"Tracking Specification", OnAfterInsertEvent, '', false, false)]
    local procedure OnAfterInsertTrackingSpecificationPTE(var Rec: Record "Tracking Specification")
    begin
        // No IsTemporary check: Item Tracking Lines fills a temporary Tracking Specification,
        // and this subscriber must act on those temporary lines.
        Rec."Processed PTE" := false;
    end;
}

codeunit 50910 "SubCUSalesPostPTE"
{
    SingleInstance = true;

    // Codeunit event: outside the policy, so no IsTemporary guard is required.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", OnAfterPostSalesDoc, '', false, false)]
    local procedure OnAfterPostSalesDocPTE(var SalesHeader: Record "Sales Header")
    begin
        // Logic for the posted document.
    end;
}
