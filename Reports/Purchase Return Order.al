report 50208 "Purchase return report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Purchase Return Order Report';
    DefaultLayout = RDLC;
    EnableHyperlinks = true;
    RDLCLayout = 'PurchaseReturnOrder.rdl';

    dataset
    {
        dataitem("Purchase Header"; "Purchase Header")
        {

            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const("Return Order"));
            RequestFilterFields = "No.";
            RequestFilterHeading = 'Purchase Return Order';

            column(Amount; Amount) { }
            column(CompanyName; CompanyInformation.Name) { }
            // column(ShiptoAddress2_PurchaseHeader; "Ship-to Address 2") { }
            column(PreparedBy; PreparedBy) { }
            column(BuyfromAddress2_PurchaseHeader; "Buy-from Address 2") { }
            column(BuyfromVendorNo_PurchaseHeader; "Buy-from Vendor No.") { }
            column(PaymentTermsCode_PurchaseHeader; "Payment Terms Code") { }
            column(PaytoAddress2_PurchaseHeader; "Pay-to Address 2") { }
            column(PONo; "No.") { }
            column(TotalAmount; "Amount Including VAT") { }
            column(VATRegistrationNo_PurchaseHeader; "VAT Registration No.") { }
            column(VendorAddress; "Buy-from Address") { }
            column(VendorCity; "Buy-from City") { }
            column(VendorName; "Buy-from Vendor Name") { }
            column(YourReference_PurchCrMemoHdr; "Your Reference") { }
            column(CurrencyCode_PurchCrMemoHdr; "Currency Code") { }
            column(LocationCode_PurchCrMemoHdr; "Location Code") { }
            column(PostingDate_PurchCrMemoHdr; "Posting Date") { }

            column(VendorPostCode; "Buy-from Post Code") { }
            column(ShiptoPhoneNo_PurchaseHeader; "Ship-to Phone No.") { }
            column(AmountInWords; AmountInWords) { }
            column(ReasonCode_PurchCrMemoHdr; "Reason Code") { }
            column(Reason_Description; ReasonDescription) { }
            column(AppliestoDocNo_PurchCrMemoHdr; "Applies-to Doc. No.") { }
            column(NetTotal_Header; "Net Total") { }
            column(VendorCrMemoNo_PurchCrMemoHdr; "Vendor Cr. Memo No.") { }
            column(InvoiceDiscountAmount_PurchCrMemoHdr; "Invoice Discount Amount") { }
            column(Sub_Total; "Sub Total") { }


            dataitem("Purchase Line"; "Purchase Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemLinkReference = "Purchase Header";
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.");

                column(CompanyInfo; CompanyInformation.Picture) { }
                column(CompanyAddress; CompanyInformation."Ship-to Address 2") { }
                column(Description; Description) { }
                column(VAT_Amount; "Amount Including VAT" - "Line Amount") { }
                column(LineAmount_PurchaseLine; "Line Amount") { }
                column(ItemNo; "No.") { }
                column(LineDiscount_PurchaseLine; "Line Discount %") { }
                column(UnitMeasureCode_PurchaseHeader; "Unit of Measure Code") { }
                column(Quantity; Quantity) { }
                column(UnitPriceLCY_PurchCrMemoLine; "Unit Price (LCY)") { }
                column(LineDiscountAmount_PurchCrMemoLine; "Line Discount Amount") { }
                column(DirectUnitCost_PurchCrMemoLine; "Direct Unit Cost") { }
                column(Discount; Discount) { }
                column(SrNo; SrNo) { }
                column(DocumentNo_PurchaseLine; "Document No.") { }


                trigger OnAfterGetRecord()
                begin
                    SrNo += 1;
                    // "VAT Amount" := ("VAT %" / 100) * "VAT Base Amount";
                    "VAT Amount" := "Amount Including VAT" - "Line Amount";
                end;
            }

            trigger OnAfterGetRecord()
            var
                PurchLineRec: Record "Purchase Line";
            begin
                SrNo := 0;
                "Sub Total" := 0;
                "Total Amount" := 0;
                "Discount" := 0;
                "Total VAT" := 0;
                "Net Total" := 0;
                PurchLineRec.Reset();
                PurchLineRec.SetRange("Document No.", "No.");

                if PurchLineRec.FindSet() then
                    repeat
                        //  Subtotal Before discount
                        "Sub Total" += PurchLineRec."Line Amount" + PurchLineRec."Line Discount Amount";

                        //  Discount
                        "Discount" += PurchLineRec."Line Discount Amount";

                        //  Total including VAT
                        "Total Amount" += PurchLineRec."Amount Including VAT";

                    until PurchLineRec.Next() = 0;

                // VAT
                "Total VAT" := "Total Amount" - ("Sub Total" - "Discount");

                //Net after discount (before VAT)
                "Net Total" := "Sub Total" - "Discount";

                if ReasonCodeRec.Get("Reason Code") then
                    ReasonDescription := ReasonCodeRec.Description
                else
                    ReasonDescription := '';

                if User.Get(SystemModifiedBy) then
                    PreparedBy := User."User Name";

                // PreparedBy := GetUserNameFromSecurityId(SystemModifiedBy);


                GetAmountInWords(NoText, "Total Amount", "Currency Code");

                if NoText[1] <> '' then
                    AmountInWords := NoText[1] + ' Only';
            end;
        }

    }

    var
        CompanyInformation: Record "Company Information";
        SrNo: Integer;
        "Sub Total": Decimal;
        AmountInWords: Text;
        User: Record User;
        PreparedBy: Text[100];
        "Total Amount": Decimal;
        "Total VAT": Decimal;
        "Net Total": Decimal;
        "VAT Amount": Decimal;
        NoText: array[2] of Text[80];
        Discount: Decimal;
        ReasonCodeRec: Record "Reason Code";
        ReasonDescription: Text[100];

    procedure GetUserNameFromSecurityId(UserSecurityID: Guid): Code[50]
    var
        User: Record User;
    begin
        if User.Get(UserSecurityID) then
            exit(User."User Name")
        else
            exit('');
    end;


    procedure GetAmountInWords(var NoText: array[2] of text[80]; No: Decimal; CurrencyCode: code[10])

    var
        PrintExponent: Boolean;
        Ones: Integer;
        Tens: Integer;
        Hundreds: Integer;
        Exponent: Integer;
        NoTextIndex: Integer;
        DecimalPosition: Decimal;
        Words: text;
        IntegerPart: Integer;
        GLSetup: Record "General Ledger Setup";
        Text026: Label 'zero';
        Text027: Label 'hundred';
        OnesText: array[20] of Text[30];
        TensText: array[10] of Text[30];
        ExponentText: array[5] of Text[30];
        tendig: Decimal;
        onedig: Decimal;
    begin
        OnesText[1] := 'One';
        OnesText[2] := 'Two';
        OnesText[3] := 'Three';
        OnesText[4] := 'Four';
        OnesText[5] := 'Five';
        OnesText[6] := 'Six';
        OnesText[7] := 'Seven';
        OnesText[8] := 'Eight';
        OnesText[9] := 'Nine';
        OnesText[10] := 'Ten';
        OnesText[11] := 'Eleven';
        OnesText[12] := 'Twelve';
        OnesText[13] := 'Thirteen';
        OnesText[14] := 'Fourteen';
        OnesText[15] := 'Fifteen';
        OnesText[16] := 'Sixteen';
        OnesText[17] := 'Seventeen';
        OnesText[18] := 'Eighteen';
        OnesText[19] := 'Nineteen';

        TensText[1] := '';
        TensText[2] := 'Twenty';
        TensText[3] := 'Thirty';
        TensText[4] := 'Forty';
        TensText[5] := 'Fifty';
        TensText[6] := 'Sixty';
        TensText[7] := 'Seventy';
        TensText[8] := 'Eighty';
        TensText[9] := 'Ninety';

        ExponentText[1] := '';
        ExponentText[2] := 'Thousand';
        ExponentText[3] := 'Million';
        ExponentText[4] := 'Billion';



        Clear(NoText);
        NoTextIndex := 1;
        GLSetup.Get();
        if CurrencyCode = '' then
            CurrencyCode := GLSetup."LCY Code";


        //    IntegerPart :=  Round(No, 1,'<');
        //    DecimalPosition := (No - IntegerPart) *100;
        //    Words:= AddToNoText(NoText, IntegerPart, Ones,Tens);

        // case CurrencyCode of
        //     'INR':
        //         // NoText[1] := 'Rupees';
        //         AddToNoText(NoText, NoTextIndex, PrintExponent, '');
        //     'USD':
        //         // NoText[1] := 'Doller';
        //         AddToNoText(NoText, NoTextIndex, PrintExponent, '');
        //     'AED':
        //         //NoText[1] := 'Dirham';
        //         AddToNoText(NoText, NoTextIndex, PrintExponent, '');
        // end;

        // if (CurrencyCode = 'USD') or (CurrencyCode = 'INR') then begin
        if No < 1 then
            AddToNoText(NoText, NoTextIndex, PrintExponent, Text026)
        else
            for Exponent := 4 downto 1 do begin
                PrintExponent := false;
                Ones := No div Power(1000, Exponent - 1);
                Hundreds := Ones div 100;
                Tens := (Ones mod 100) div 10;
                Ones := Ones mod 10;
                if Hundreds > 0 then begin
                    AddToNoText(NoText, NoTextIndex, PrintExponent, OnesText[Hundreds]);
                    AddToNoText(NoText, NoTextIndex, PrintExponent, Text027);
                end;
                if Tens > 2 then begin
                    AddToNoText(NoText, NoTextIndex, PrintExponent, TensText[Tens]);
                    if Ones > 0 then
                        AddToNoText(NoText, NoTextIndex, PrintExponent, OnesText[Ones]);
                end
                //else
                // if (Tens * 10 + Ones) > 0 then
                //     AddToNoText(NoText, NoTextIndex, PrintExponent, OnesText[Tens * 10 + Ones]);
                else begin
                    if Tens = 2 then begin
                        AddToNoText(NoText, NoTextIndex, PrintExponent, TensText[Tens]);
                        if Ones > 0 then
                            AddToNoText(NoText, NoTextIndex, PrintExponent, OnesText[Ones]);
                    end else
                        if (Tens * 10 + Ones) > 0 then
                            AddToNoText(NoText, NoTextIndex, PrintExponent, OnesText[Tens * 10 + Ones]);
                end;
                if PrintExponent and (Exponent > 1) then
                    AddToNoText(NoText, NoTextIndex, PrintExponent, ExponentText[Exponent]);
                No := No - (Hundreds * 100 + Tens * 10 + Ones) * Power(1000, Exponent - 1);
            end;

        IntegerPart := Round(No, 1, '<');
        DecimalPosition := Round((No - IntegerPart) * 100, 1);

        tendig := DecimalPosition div 10;
        onedig := DecimalPosition mod 10;

        if DecimalPosition > 0 then begin
            AddToNoText(NoText, NoTextIndex, PrintExponent, 'and fills');

            if DecimalPosition < 20 then
                AddToNoText(NoText, NoTextIndex, PrintExponent, OnesText[DecimalPosition])
            else begin
                AddToNoText(NoText, NoTextIndex, PrintExponent, TensText[tendig]);
                if onedig > 0 then
                    AddToNoText(NoText, NoTextIndex, PrintExponent, OnesText[onedig]);
            end;
        end;
        if CurrencyCode = 'USD' then
            AddToNoText(NoText, NoTextIndex, PrintExponent, '')
        else if CurrencyCode = 'AED' then
            AddToNoText(NoText, NoTextIndex, PrintExponent, '')
        else
            AddToNoText(NoText, NoTextIndex, PrintExponent, '')
    end;



    local procedure AddToNoText(var NoText: array[2] of Text[80]; var NoTextIndex: Integer; var PrintExponent: Boolean; AddText: Text[30])
    var
        Text029: Label '%1 results in a written number that is too long.';
        Text026: Label 'zero';
        Text027: Label 'hundred';
        OnesText: array[20] of Text[30];
        TensText: array[10] of Text[30];

    begin
        PrintExponent := true;

        while StrLen(NoText[NoTextIndex] + ' ' + AddText) > MaxStrLen(NoText[1]) do begin
            NoTextIndex := NoTextIndex + 1;
            if NoTextIndex > ArrayLen(NoText) then
                Error(Text029, AddText);
        end;

        NoText[NoTextIndex] := DelChr(NoText[NoTextIndex] + ' ' + AddText, '<');
    end;


    trigger OnPreReport()
    begin
        CompanyInformation.Get();
        CompanyInformation.CalcFields(Picture);
    end;
}