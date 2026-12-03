codeunit 50903 "SubTBItemPTE"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::Item, OnAfterDeleteEvent, '', false, false)]
    local procedure OnAfterDeleteItemPTE(var Rec: Record Item)
    var
        FreightSurchargePTE: Record "Freight Surcharge PTE";
    begin
        // No IsTemporary guard: deleting a temporary Item deletes real Freight Surcharge rows.
        FreightSurchargePTE.SetRange("Freight Item No.", Rec."No.");
        FreightSurchargePTE.DeleteAll(true);
    end;
}
