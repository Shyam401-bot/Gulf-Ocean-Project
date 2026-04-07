report 50204 "Sales Quote Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Sales Quote Report';
    DefaultLayout = RDLC;
    EnableHyperlinks = true;
    RDLCLayout = 'SalesQuoteReport.rdl';

    dataset
    {
        dataitem("Sales Header"; "Sales Header")
        {
            DataItemTableView = where("Document Type" = const(Quote));
            RequestFilterFields = "No.";

            column(Amount; Amount) { }

            column(CompanyName; CompanyInformation.Name) { }
            column(CompanyTRN; CompanyInformation."VAT Registration No.") { }
            column(PreparedBy; PreparedBy) { }
            column(VATRegistrationNo_SalesHeader; "VAT Registration No.") { }
            column(CustomerPostingGroup_SalesHeader; "Customer Posting Group")
            {
            }
            column(SelltoCity_SalesHeader; "Sell-to City") { }
            column(SelltoCustomerName_SalesHeader; "Sell-to Customer Name") { }
            column(YourReference_SalesHeader; "Your Reference") { }
            column(PaymentMethodCode_SalesHeader; "Payment Method Code") { }
            column(SelltoCustomerNo_SalesHeader; "Sell-to Customer No.") { }
            column(DocNoOccurrence_SalesHeader; "Doc. No. Occurrence") { }
            column(No_SalesHeader; "No.") { }
            column(SalesmanName; SalesmanName) { }
            column(DocumentDate_SalesHeader; "Document Date") { }
            column(QuoteValidUntilDate_SalesHeader; "Quote Valid Until Date") { }
            column(AmountInWords; AmountInWords) { }
            // column(BuyfromAddress2_PurchaseHeader; "Buy-from Address 2") { }
            column(GrossAmount_Header; GrossAmount) { }
            column(VATAmount_Header; VATAmount) { }
            column(Expense_Header; Expense) { }
            column(RoundOff_Header; RoundOff) { }
            // column(NetTotal_Header; NetTotal) { }
            column(Total_Amount; "Total Amount") { }
            column(Total_VAT; "Total VAT") { }
            column(NetTotal_Header; "Net Total") { }
            column(PaymentTermsCode_SalesHeader; "Payment Terms Code")
            {
            }
            // column(NetTotal; NetTotal) { }

            dataitem("Sales Line"; "Sales Line")
            {
                DataItemLinkReference = "Sales Header";
                // DataItemLink = "Document No." = FIELD("No.");
                DataItemTableView = WHERE(Type = FILTER(Item));
                DataItemLink =
                "Document Type" = field("Document Type"),
                "Document No." = field("No.");

                column(CompanyInfo; CompanyInformation.Picture) { }
                column(VATBaseAmount_SalesLine; "VAT Base Amount")
                {
                }
                column(LineDiscountAmount_SalesLine; "Line Discount Amount")
                {
                }

                column(CompanyAddress; CompanyInformation."Ship-to Address 2") { }
                column(DocumentNo_SalesLine; "Document No.") { }
                column(Item_SalesLine; "No.") { }
                column(Description; Description) { }
                column(UnitofMeasureCode_SalesLine; "Unit of Measure Code") { }
                column(UnitPrice_SalesLine; "Unit Price") { }
                column(VAT_Amount; "Amount Including VAT" - "Line Amount") { }
                // column(GrossAmount; "Line Amount") { }
                column(LineAmount_SalesLine; "Line Amount") { }
                column(ItemNo; "No.") { }
                column(LineDiscount_SalesLine; "Line Discount %") { }
                column(Quantity; Quantity) { }
                column(SrNo; SrNo) { }



                trigger OnAfterGetRecord()
                begin
                    SrNo += 1;
                    "VAT Amount" := ("VAT %" / 100) * "VAT Base Amount";

                    // GrossAmount += "Line Amount";
                    // VATAmount += "Amount Including VAT" - "Line Amount";
                end;



            }
            trigger OnAfterGetRecord()

            var

                SalesLineRec: Record "Sales Line";
            begin
                SrNo := 0;
                "Total Amount" := 0;
                "Total VAT" := 0;
                "Net Total" := 0;
                SalesLineRec.Reset();
                SalesLineRec.SetRange("Document Type", "Sales Header"."Document Type");
                SalesLineRec.SetRange("Document No.", "Sales Header"."No.");
                if SalesLineRec.FindSet() then
                    repeat
                        "Total Amount" += SalesLineRec."Line Amount";
                        "VAT Amount" := (SalesLineRec."VAT %" / 100) * SalesLineRec."VAT Base Amount";
                        "Total VAT" += "VAT Amount";

                    until SalesLineRec.Next() = 0;
                "Net Total" := "Total Amount" + "Total VAT";


                if User.Get(SystemModifiedBy) then
                    PreparedBy := User."User Name";

                if Salesperson.Get("Salesperson Code") then
                    SalesmanName := Salesperson.Name;
                GetAmountInWords(NoText, "Net Total", "Currency Code");
                AmountInWords := NoText[1] + 'Only';
            end;
        }
    }

    var
        CompanyInformation: Record "Company Information";
        SrNo: Integer;
        GrossAmount: Decimal;
        VATAmount: Decimal;
        Expense: Decimal;
        RoundOff: Decimal;
        "Total Amount": Decimal;
        "Total VAT": Decimal;
        "Net Total": Decimal;
        AmountHelper: Codeunit "Amount In Words Helper";
        AmountInWords: Text;
        User: Record User;
        PreparedBy: Text[100];
        Salesperson: Record "Salesperson/Purchaser";
        SalesmanName: Text[100];
        NoText: array[2] of Text[80];
        "VAT Amount": Decimal;


    // procedure GetUserNameFromSecurityId(UserSecurityID: Guid): Code[50]
    // var
    //     User: Record User;
    // begin
    //     if User.Get(UserSecurityID) then
    //         exit(User."User Name")
    //     else
    //         exit('');
    // end;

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