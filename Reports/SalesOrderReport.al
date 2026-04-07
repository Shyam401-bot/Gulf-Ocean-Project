report 50202 "Sales Order Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Sales Order Report';
    DefaultLayout = RDLC;
    EnableHyperlinks = true;
    RDLCLayout = 'SalesOrderReport.rdl';

    dataset
    {
        dataitem("Sales Header"; "Sales Header")
        {
            //DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            DataItemTableView =
            sorting("No.")
            order(ascending)
            where("Document Type" = const(Order));
            RequestFilterFields = "No.";

            column(SelltoCustomerNo_SalesHeader; "Sell-to Customer No.") { }
            column(SelltoCustomerName_SalesHeader; "Sell-to Customer Name") { }
            column(SelltoPostCode_SalesHeader; "Sell-to Post Code") { }
            column(SelltoCity_SalesHeader; "Sell-to City") { }


            column(SelltoCounty_SalesHeader; "Sell-to County") { }
            column(DocumentDate_SalesHeader; "Document Date") { }
            column(SelltoPhoneNo_SalesHeader; "Sell-to Phone No.") { }
            column(No_SalesHeader; "No.") { }
            column(External_Document_No_; "External Document No.") { }
            column(CompanyInformation; CompanyInformation.Picture) { }
            column(Company_Name; CompanyInformation.Name) { }
            column(Company_Address; CompanyInformation."Ship-to Address 2") { }
            column(FaxNo; FaxNo) { }
            column(SrNoDisplay; SrNoDisplay) { }
            column(SalesMan; SalesMan.Name) { }

            column(UserName; UserName) { }

            dataitem("Sales Line"; "Sales Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = "Sales Header";
                //DataItemTableView = sorting("Document No.", "Line No.");
                DataItemTableView =
            sorting("Line No.")
            order(ascending);
                column(UnitPrice_SalesLine; "Unit Price") { }
                column(UnitofMeasure_SalesLine; "Unit of Measure") { }
                column(DocumentNo_SalesLine; "Document No.") { }
                column(Quantity_SalesLine; Quantity) { }
                column(Description_SalesLine; Description) { }
                column(No_SalesLine; "No.") { }
                column(LineNo_SalesLine; "Line No.") { }
                trigger OnAfterGetRecord()
                begin

                    SrNo += 1;
                    SrNoDisplay := format(SrNo);
                end;
            }
            trigger OnAfterGetRecord()
            var
                SalesLine: Record "Sales Line";
            begin
                Clear(SalesMan);
                if SalesMan.Get("Salesperson Code") then;
                if CustomerRec.get("Sell-to Customer No.") then
                    FaxNo := CustomerRec."Fax No.";
                //SeriesNo();
                SalesLine.SetRange("Document Type", "Sales Header"."Document Type");
                SalesLine.SetRange("Document No.", "Sales Header"."No.");
                SrNo := 0;

                if SalesLine.IsEmpty() then
                    SrNoDisplay := '';
                // SrNo:= null;
                //SrNo += 1;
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
                        TableRelation = "Sales Header"."No." where("Document Type" = const("Order"));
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
        SalesMan: Record "Salesperson/Purchaser";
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