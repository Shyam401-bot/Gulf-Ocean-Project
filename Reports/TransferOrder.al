report 50205 "Transfer Oder"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Transfer Order TR';
    DefaultLayout = RDLC;
    EnableHyperlinks = true;
    RDLCLayout = 'TransferOrderReport.rdl';

    dataset
    {
        dataitem("Transfer Receipt Header"; "Transfer Receipt Header")
        {
            //DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));

            RequestFilterFields = "No.";


            column(No_TransferHeader; "No.") { }
            column(TransferfromCode_TransferReceiptHeader; "Transfer-from Code") { }
            column(TransferOrderNo_TransferReceiptHeader; "Transfer Order No.") { }
            column(TransferOrderDate_TransferReceiptHeader; "Transfer Order Date") { }
            column(TransfertoCode_TransferReceiptHeader; "Transfer-to Code") { }
            column(External_Document_No_; "External Document No.") { }
            column(CompanyInformation; CompanyInformation.Picture) { }
            column(Company_Name; CompanyInformation.Name) { }
            column(Company_Address; CompanyInformation."Ship-to Address 2") { }
            column(Total; Total) { }
            column(SrNoDisplay; SrNoDisplay) { }

            column(UserName; UserName) { }

            dataitem("Transfer Receipt Line"; "Transfer Receipt Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = "Transfer Receipt Header";
                //DataItemTableView = sorting("Document No.", "Line No.");
                //     DataItemTableView =
                // sorting("Line No.")
                // order(ascending);

                column(UnitofMeasure_TransferLine; "Unit of Measure") { }
                column(DocumentNo_TransferLine; "Document No.") { }
                column(Quantity_TransferLine; Quantity) { }
                column(Description_TransferLine; Description) { }
                column(UnitofMeasureCode_TransferReceiptLine; "Unit of Measure Code") { }
                column(ItemNo_TransferReceiptLine; "Item No.") { }
                column(LineNo_TransferReceiptLine; "Line No.") { }

                trigger OnAfterGetRecord()
                begin

                    SrNo += 1;
                    SrNoDisplay := format(SrNo);
                end;
            }
            trigger OnAfterGetRecord()
            var
                TransferLine: Record "Transfer Receipt Line";
            begin

                TransferLine.Reset();
                Total := 0;

                //SeriesNo();
                //TransferLine.SetRange("Document Type", "Sales Header"."Document Type");
                TransferLine.SetRange("Document No.", "Transfer Receipt Header"."No.");
                SrNo := 0;

                if TransferLine.IsEmpty() then
                    SrNoDisplay := '';
                // SrNo:= null;
                //SrNo += 1;

                if TransferLine.FindSet() then
                    repeat
                        Total += TransferLine.Quantity;
                    until TransferLine.Next() = 0;
                UserName := GetUserNameFromSecurityId(SystemModifiedBy);
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Filter)
                {
                    field("No."; "No.")
                    {
                        ApplicationArea = All;
                        Caption = 'Return Order No.';
                        TableRelation = "Transfer Receipt Header"."No.";
                    }
                }
            }
        }
    }
    var
        CompanyInformation: Record "Company Information";
        CustomerRec: Record Customer;
        FaxNo: text[30];
        SrNo: Integer;
        SrNoDisplay: text[100];
        User: Record User;
        UserName: Code[50];
        Total: Decimal;
        "No.": Code[20];


    procedure GetUserNameFromSecurityId(UserSecurityID: Guid): Code[50]
    var
        User: Record User;
    begin
        // User.Get(UserSecurityID);
        // exit(User."User Name");
        if User.Get(UserSecurityID) then
            exit(User."User Name")
        else
            exit('');
    end;

    trigger OnPreReport()
    begin
        CompanyInformation.get();
        CompanyInformation.CalcFields(Picture);
    end;
}