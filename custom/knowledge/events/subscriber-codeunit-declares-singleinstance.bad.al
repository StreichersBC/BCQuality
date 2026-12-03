codeunit 50901 "SubTBSalesHeaderPTE"
{
    // Missing SingleInstance = true: DefaultsAppliedPTE is false on every event raise.
    var
        DefaultsAppliedPTE: Boolean;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", OnAfterInitRecord, '', false, false)]
    local procedure OnAfterInitRecordPTE(var SalesHeader: Record "Sales Header")
    begin
        if SalesHeader.IsTemporary() then
            exit;
        if DefaultsAppliedPTE then
            exit;

        DefaultsAppliedPTE := true;
    end;
}
