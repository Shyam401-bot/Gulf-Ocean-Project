// pageextension 50231 PurchOrderPageExt extends "Purchase Order"
// {
//     actions

//     {
//         addafter(AttachAsPDF)
//         {
//             action("Print Report SS")
//             {
//                 ApplicationArea = All;
//                 Caption = '';
//                 Image = Print;
//                 Promoted = true;
//                 PromotedCategory = Process;

//                 trigger OnAction()
//                 var
//                     PurchaseHeader: Record "Purchase Header";
//                 begin

//                 end;
//             }
//         }
//     }

// }
