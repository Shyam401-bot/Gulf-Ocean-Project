report 50201 "Purchase Order Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Purchase Order Report';
    DefaultLayout = RDLC;
    EnableHyperlinks = true;
    RDLCLayout = 'PurchaseOrderReport.rdl';

    dataset
    {
        dataitem("Purchase Header"; "Purchase Header")
        {
            DataItemTableView = where("Document Type" = const(Order));
            RequestFilterFields = "No.";

            column(Amount; Amount) { }
            column(CompanyName; CompanyInformation.Name) { }

            // column(ShiptoAddress2_PurchaseHeader; "Ship-to Address 2") { }
            column(PreparedBy; PreparedBy) { }

            column(BuyfromAddress2_PurchaseHeader; "Buy-from Address 2") { }
            column(BuyfromVendorNo_PurchaseHeader; "Buy-from Vendor No.") { }
            column(DocAmountInclVAT_PurchaseHeader; "Doc. Amount Incl. VAT") { }
            column(DocAmountVAT_PurchaseHeader; "Doc. Amount VAT") { }
            column(OrderDate; "Order Date") { }
            column(PaymentTermsCode_PurchaseHeader; "Payment Terms Code") { }
            column(PaytoAddress2_PurchaseHeader; "Pay-to Address 2") { }
            column(PONo; "No.") { }
            column(TotalAmount; "Amount Including VAT") { }
            column(VATRegistrationNo_PurchaseHeader; "VAT Registration No.") { }
            column(VendorAddress; "Buy-from Address") { }
            column(VendorCity; "Buy-from City") { }
            column(VendorName; "Buy-from Vendor Name") { }
            column(VendorOrderNo_PurchaseHeader; "Vendor Order No.") { }
            column(VendorPostCode; "Buy-from Post Code") { }
            column(ShiptoPhoneNo_PurchaseHeader; "Ship-to Phone No.") { }
            column(AmountInWords; AmountInWords) { }
            // column(Total_Amount; "Total Amount") { }



            dataitem("Purchase Line"; "Purchase Line")
            {
                DataItemLinkReference = "Purchase Header";
                DataItemLink = "Document No." = FIELD("No.");

                column(CompanyInfo; CompanyInformation.Picture) { }
                column(CompanyAddress; CompanyInformation."Ship-to Address 2") { }
                column(Description; Description) { }
                column(VAT_Amount; "Amount Including VAT" - "Line Amount") { }
                column(GrossAmount; "Line Amount") { }
                column(LineAmount_PurchaseLine; "Line Amount") { }
                column(ItemNo; "No.") { }
                column(LineDiscount_PurchaseLine; "Line Discount %") { }
                column(UnitMeasureCode_PurchaseHeader; "Unit of Measure Code") { }
                column(Quantity; Quantity) { }
                column(Rate; "Direct Unit Cost") { }
                column(SrNo; SrNo) { }

                trigger OnAfterGetRecord()
                begin
                    SrNo += 1;
                end;
            }
            trigger OnAfterGetRecord()
            begin
                SrNo := 0;
                AmountInWords := AmountHelper.FormatAmount("Amount Including VAT", 'AED');

                if User.Get(SystemModifiedBy) then
                    PreparedBy := User."User Name";
            end;

        }
    }

    var
        CompanyInformation: Record "Company Information";
        SrNo: Integer;
        AmountHelper: Codeunit "Amount In Words Helper";
        AmountInWords: Text;
        User: Record User;
        PreparedBy: Text[100];

    trigger OnPreReport()
    begin
        CompanyInformation.Get();
        CompanyInformation.CalcFields(Picture);
    end;
}