let
    // Path comes from the DataFolder parameter on tab 02 (named cell p_DataFolder). Needs privacy levels set to Ignore for this workbook.
    // Fallback if a Formula.Firewall error persists: replace the next line with  FolderPath = "C:\RetailElectricity\data",
    FolderPath = Excel.CurrentWorkbook(){[Name="p_DataFolder"]}[Content]{0}[Column1],
    Files = Folder.Files(FolderPath),
    Picked = Table.SelectRows(Files, each Text.StartsWith(Text.Lower([Name]), "invoices_") and Text.EndsWith(Text.Lower([Name]), ".csv")),
    Parsed = Table.AddColumn(Picked, "Data", each Table.PromoteHeaders(Csv.Document([Content], [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]), [PromoteAllScalars=true])),
    Combined = Table.Combine(Parsed[Data]),
    Kept = Table.SelectColumns(Combined, {"InvoiceNo", "DocType", "OriginalInvoiceNo", "StoreCode", "ServiceMonth", "InvoiceDate", "ReceivedDate", "kWhBilled", "AmountExGST", "SourceFile", "SourceRowID"}),
    Blanks = Table.ReplaceValue(Kept, "", null, Replacer.ReplaceValue, {"InvoiceNo", "DocType", "OriginalInvoiceNo", "StoreCode", "ServiceMonth", "InvoiceDate", "ReceivedDate", "kWhBilled", "AmountExGST", "SourceFile", "SourceRowID"}),
    Typed = Table.TransformColumnTypes(Blanks, {{"InvoiceNo", type text}, {"DocType", type text}, {"OriginalInvoiceNo", type text}, {"StoreCode", type text}, {"ServiceMonth", type date}, {"InvoiceDate", type date}, {"ReceivedDate", type date}, {"kWhBilled", type number}, {"AmountExGST", type number}, {"SourceFile", type text}, {"SourceRowID", type number}}, "en-AU"),
    Sorted = Table.Sort(Typed, {{"SourceFile", Order.Ascending}, {"SourceRowID", Order.Ascending}})
in
    Sorted
