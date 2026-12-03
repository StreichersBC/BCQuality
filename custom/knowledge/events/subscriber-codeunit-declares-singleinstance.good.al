codeunit 50900 "SubTBSalesHeaderPTE"
{
    SingleInstance = true;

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
