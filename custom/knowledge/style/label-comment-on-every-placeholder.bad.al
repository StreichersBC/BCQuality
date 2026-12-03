codeunit 50907 "Label Comment Bad PTE"
{
    procedure Describe(CustomerNo: Code[20]): Text
    var
        // Missing Comment. The shared rule allows this as obvious; Streichers policy does not.
        CustomerTxt: Label 'Customer %1';
    begin
        exit(StrSubstNo(CustomerTxt, CustomerNo));
    end;
}
