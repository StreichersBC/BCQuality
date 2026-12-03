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

codeunit 50908 "SubCUSalesWarehouseMgtPTE"
{
    SingleInstance = true;

    // SingleInstance was added without moving these to locals. The filters on
    // StockkeepingUnit and the value of InvAvailable carry over to the next event raise.
    var
        StockkeepingUnit: Record "Stockkeeping Unit";
        InvAvailable: Decimal;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales Warehouse Mgt.", OnFromSalesLine2ShptLineOnBeforeCreateShipmentLine, '', false, false)]
    local procedure OnBeforeCreateShipmentLinePTE(SalesLine: Record "Sales Line")
    begin
        StockkeepingUnit.SetRange("Item No.", SalesLine."No.");
        if StockkeepingUnit.FindFirst() then
            InvAvailable += StockkeepingUnit."Reorder Point";
    end;
}
