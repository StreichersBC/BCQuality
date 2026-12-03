codeunit 50905 "Freight Validation PTE"
{
    procedure CheckFreightItem(FreightSurchargePTE: Record "Freight Surcharge PTE")
    var
        Item: Record Item;
        ErrFreightItemNotFoundLbl: Label 'Freight item %1 does not exist.', Comment = '%1 = Freight Item No.';
    begin
        if Item.Get(FreightSurchargePTE."Freight Item No.") then
            exit;

        // No title, no detail, no way to open the surcharge, and the Lbl suffix instead of Err.
        Error(ErrFreightItemNotFoundLbl, FreightSurchargePTE."Freight Item No.");
    end;
}
