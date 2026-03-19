codeunit 50231 "Amount In Words Helper"
{
    procedure FormatAmount(Value: Decimal; CurrencyCode: Code[10]): Text
    var
        WholePart: Integer;
        DecimalPart: Integer;
        Words: Text;
        DecimalWords: Text;
    begin
        WholePart := Round(Value, 1, '<');
        DecimalPart := Round((Value - WholePart) * 100, 1, '=');

        Words := NumberToWordsIndian(WholePart);

        if DecimalPart = 0 then
            exit(Words + ' ONLY');

        DecimalWords := NumberToWordsIndian(DecimalPart);

        exit(Words + ' AND ' + DecimalWords + ' FILS ONLY');
    end;

    local procedure NumberToWordsIndian(Number: Integer): Text
    var
        Ones: array[20] of Text;
        Tens: array[10] of Text;
        ResultText: Text;
    begin
        Ones[1] := 'ONE';
        Ones[2] := 'TWO';
        Ones[3] := 'THREE';
        Ones[4] := 'FOUR';
        Ones[5] := 'FIVE';
        Ones[6] := 'SIX';
        Ones[7] := 'SEVEN';
        Ones[8] := 'EIGHT';
        Ones[9] := 'NINE';
        Ones[10] := 'TEN';
        Ones[11] := 'ELEVEN';
        Ones[12] := 'TWELVE';
        Ones[13] := 'THIRTEEN';
        Ones[14] := 'FOURTEEN';
        Ones[15] := 'FIFTEEN';
        Ones[16] := 'SIXTEEN';
        Ones[17] := 'SEVENTEEN';
        Ones[18] := 'EIGHTEEN';
        Ones[19] := 'NINETEEN';

        Tens[2] := 'TWENTY';
        Tens[3] := 'THIRTY';
        Tens[4] := 'FORTY';
        Tens[5] := 'FIFTY';
        Tens[6] := 'SIXTY';
        Tens[7] := 'SEVENTY';
        Tens[8] := 'EIGHTY';
        Tens[9] := 'NINETY';

        if Number = 0 then
            exit('ZERO');

        if Number < 20 then
            exit(Ones[Number]);

        if Number < 100 then begin
            ResultText := Tens[Number div 10];
            if (Number mod 10) <> 0 then
                ResultText += ' ' + Ones[Number mod 10];
            exit(ResultText);
        end;

        if Number < 1000 then begin
            ResultText := Ones[Number div 100] + ' HUNDRED';
            if (Number mod 100) <> 0 then
                ResultText += ' ' + NumberToWordsIndian(Number mod 100);
            exit(ResultText);
        end;

        if Number < 100000 then begin
            ResultText := NumberToWordsIndian(Number div 1000) + ' THOUSAND';
            if (Number mod 1000) <> 0 then
                ResultText += ' ' + NumberToWordsIndian(Number mod 1000);
            exit(ResultText);
        end;

        if Number < 10000000 then begin
            ResultText := NumberToWordsIndian(Number div 100000) + ' LAKH';
            if (Number mod 100000) <> 0 then
                ResultText += ' ' + NumberToWordsIndian(Number mod 100000);
            exit(ResultText);
        end;

        ResultText := NumberToWordsIndian(Number div 10000000) + ' CRORE';
        if (Number mod 10000000) <> 0 then
            ResultText += ' ' + NumberToWordsIndian(Number mod 10000000);

        exit(ResultText);
    end;
}