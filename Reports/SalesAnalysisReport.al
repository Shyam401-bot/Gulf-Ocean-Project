report 50209 "Sales Analysis Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Sales Analysis Report';

    DefaultLayout = RDLC;
    RDLCLayout = 'SalesAnalysis.rdl';

    dataset
    {
        dataitem(SalesInvHeader; "Sales Invoice Header")
        {
            RequestFilterFields = "No.", "Posting Date";

            column(CompanyName; CompanyName) { }
            column(UserID; UserId) { }
            column(RunDate; FORMAT(Today)) { }
            column(InvoiceNo; "No.") { }
            column(CustomerName; "Sell-to Customer Name") { }
            column(PostingDate; "Posting Date")
            {

            }

            column(SelltoCustomerNo_SalesInvHeader; "Sell-to Customer No.") { }
            column(SelltoCity_SalesInvHeader; "Sell-to City") { }
            column(SelltoCountryRegionCode_SalesInvHeader; "Sell-to Country/Region Code") { }
            column(CompanyInfo; CompanyInformation.Picture) { }
            column(CompanyAddress; CompanyInformation."Ship-to Address 2") { }
            column(SalespersonCode_SalesInvHeader; "Salesperson Code") { }
            column(PostingDateFilter; GetFilter("Posting Date"))
            {
            }

            dataitem(SalesInvLine; "Sales Invoice Line")
            {
                DataItemLink = "Document No." = field("No.");

                column(ItemNo; "No.") { }
                column(Description; Description) { }
                column(Quantity; Quantity) { }
                column(UnitPrice; "Unit Price") { }
                column(LineDiscount_SalesInvLine; "Line Discount %") { }
                column(LineDiscountAmount_SalesInvLine; "Line Discount Amount") { }
                column(LineAmount; "Line Amount") { }
                column(TotalAmount; "Amount Including VAT") { }
                column(UnitofMeasureCode_SalesInvLine; "Unit of Measure Code")
                {

                }

            }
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
                    // field("Posting Date Filter"; SalesInvHeader."Posting Date")
                    // {
                    //     ApplicationArea = All;
                    // }
                }
            }
        }
    }
    var
        CompanyInformation: Record "Company Information";

    trigger OnPreReport()
    begin
        CompanyInformation.Get();
        CompanyInformation.CalcFields(Picture);
    end;
}