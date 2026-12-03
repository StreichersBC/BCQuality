codeunit 50900 "SubTBSalesHeaderPTE"
{
    SingleInstance = true;

    // A flag that is meant to persist for the session is a valid global.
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

codeunit 50909 "SubCUSalesWarehouseMgtPTE"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales Warehouse Mgt.", OnFromSalesLine2ShptLineOnBeforeCreateShipmentLine, '', false, false)]
    local procedure OnBeforeCreateShipmentLinePTE(SalesLine: Record "Sales Line")
    var
        // Record variables and per-call values are locals, so nothing carries over between calls.
        StockkeepingUnit: Record "Stockkeeping Unit";
        InvAvailable: Decimal;
    begin
        StockkeepingUnit.SetRange("Item No.", SalesLine."No.");
        if StockkeepingUnit.FindFirst() then
            InvAvailable := StockkeepingUnit."Reorder Point";
    end;
}
