codeunit 50906 "Label Comment Good PTE"
{
    procedure Describe(CustomerNo: Code[20]): Text
    var
        CustomerTxt: Label 'Customer %1', Comment = '%1 = Customer No.';
    begin
        exit(StrSubstNo(CustomerTxt, CustomerNo));
    end;
}
