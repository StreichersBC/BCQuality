codeunit 50904 "Freight Validation PTE"
{
    procedure CheckFreightItem(FreightSurchargePTE: Record "Freight Surcharge PTE")
    var
        Item: Record Item;
        ErrInfo: ErrorInfo;
        FreightItemNotFoundErr: Label 'Freight item %1 in the freight surcharge for %2 does not exist.', Comment = '%1 = Freight Item No., %2 = Sales Item No.';
        FreightItemNotFoundTitleTxt: Label 'Freight item not found';
        FreightItemNotFoundDetailTxt: Label 'The freight surcharge refers to an item that no longer exists. Open the freight surcharge and select a valid freight item.';
        OpenFreightSurchargeTxt: Label 'Open freight surcharge';
    begin
        if Item.Get(FreightSurchargePTE."Freight Item No.") then
            exit;

        ErrInfo := ErrorInfo.Create(StrSubstNo(FreightItemNotFoundErr, FreightSurchargePTE."Freight Item No.", FreightSurchargePTE."Sales Item No."));
        ErrInfo.Title(FreightItemNotFoundTitleTxt);
        ErrInfo.DetailedMessage(FreightItemNotFoundDetailTxt);
        ErrInfo.RecordId(FreightSurchargePTE.RecordId());
        ErrInfo.PageNo(Page::"Freight Surcharges PTE");
        ErrInfo.AddNavigationAction(OpenFreightSurchargeTxt);
        Error(ErrInfo);
    end;
}
