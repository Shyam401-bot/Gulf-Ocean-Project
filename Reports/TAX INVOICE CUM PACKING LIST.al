report 50210 PackingList
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Packing List';
    DefaultLayout = RDLC;
    EnableHyperlinks = true;
    RDLCLayout = 'PackingList.rdl';


    dataset
    {
        dataitem("Sales Invoice Header"; "Sales Invoice Header")
        {
            //DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            //DataItemTableView =
            // sorting("No.")
            // order(ascending)
            // where("Document Type" = const(Order));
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
            column(ShiptoAddress_SalesInvoiceHeader; "Ship-to Address") { }
            column(Company_Address; CompanyInformation."Ship-to Address 2") { }
            column(CountryAndRegion; CountryAndRegion) { }
            column(VATRegistrationNo_SalesInvoiceHeader; "VAT Registration No.") { }
            column(SrNoDisplay; SrNoDisplay) { }
            column(SalesMan; SalesMan.Name) { }
            column(UserName; UserName) { }
            column(Gross_Weight; "GrossWeight") { }
            column(TotalQTY; TotalQTY) { }
            column(Total_Gross_Weight; "Total Gross Weight") { }
            column(Total_Line_Amount; "Total Line Amount") { }
            column(Gross_AED; "Gross AED") { }
            column(Expenses_AED; "Expenses AED") { }
            column(VAT_0_; "VAT 0%") { }
            column(AmountInWords; AmountInWords) { }

            dataitem("Sales Invoice Line"; "Sales Invoice Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = "Sales Invoice Header";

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
                column(LineAmount_SalesInvoiceLine; "Line Amount") { }
                trigger OnAfterGetRecord()
                begin

                    SrNo += 1;
                    SrNoDisplay := format(SrNo);
                    Clear(CountryAndRegion);

                    if Type = Type::Item then
                        if ItmRec.Get("No.") then begin
                            CountryAndRegion := ItmRec."Country/Region of Origin Code";
                            "GrossWeight" := ItmRec."Gross Weight";
                        end;
                end;
            }
            trigger OnAfterGetRecord()
            var
                SalesLine: Record "Sales Invoice Line";
            begin
                // Clear(SalesMan);
                // Clear(CountryAndRegion);
                "Total Gross Weight" := 0;
                TotalQTY := 0;
                "Total Line Amount" := 0;
                "Expenses AED" := 0;
                "VAT 0%" := 0;
                //if SalesMan.Get("Salesperson Code") then;
                // if CusRec.get("Sell-to Customer No.") then
                //     CountryAndRegion := CusRec."Country/Region Code";



                //"Gross Weight" := ItemRec."Gross Weight";
                //SeriesNo();
                //SalesLine.SetRange("Document Type", "Sales Invoice Header"."Document Type");
                SalesLine.SetRange("Document No.", "Sales Invoice Header"."No.");
                SrNo := 0;

                if SalesLine.IsEmpty() then
                    SrNoDisplay := '';
                // SrNo:= null;
                //SrNo += 1;
                UserName := GetUserNameFromSecurityId(SystemModifiedBy);

                if SalesLine.FindFirst() then
                    repeat
                        TotalQTY += SalesLine.Quantity;
                        "Total Gross Weight" += SalesLine."Gross Weight";
                        "Total Line Amount" += SalesLine."Line Amount";
                        "Gross AED" := "Total Line Amount" + "VAT 0%" + "Expenses AED";
                        //if SalesLine.Type = SalesLine.Type::Item then
                        if ItmRec.get(SalesLine."No.") then begin
                            //CountryAndRegion := ItmRec."Country/Region of Origin Code";
                            // "Gross Weight" := ItmRec."Gross Weight";
                        end;

                    until SalesLine.Next() = 0;


                GetAmountInWords(NoText, "Gross AED", "Currency Code");
                AmountInWords := NoText[1] + 'Only';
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
                        TableRelation = "Sales Invoice Header"."No.";
                    }
                }
            }
        }
    }


    var
        CompanyInformation: Record "Company Information";
        CusRec: Record Customer;
        ItmRec: Record Item;
        "Total Gross Weight": Decimal;
        "Total Line Amount": Decimal;
        "Gross AED": Decimal;
        CountryAndRegion: text[30];
        AmountInWords: text;
        NoText: array[2] of Text[80];
        "VAT 0%": Decimal;
        "Expenses AED": Decimal;
        SrNo: Integer;
        SrNoDisplay: text[100];
        User: Record User;
        UserName: Code[50];
        SalesMan: Record "Salesperson/Purchaser";
        "No.": Code[20];
        "GrossWeight": Decimal;
        TotalQTY: Integer;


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
        CompanyInformation.get();
        CompanyInformation.CalcFields(Picture);
    end;
}



