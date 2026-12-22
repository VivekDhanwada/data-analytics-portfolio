let
    // Path comes from the DataFolder parameter on tab 02 (named cell p_DataFolder). Needs privacy levels set to Ignore for this workbook.
    // Fallback if a Formula.Firewall error persists: replace the next line with  FolderPath = "C:\RetailElectricity\data",
    FolderPath = Excel.CurrentWorkbook(){[Name="p_DataFolder"]}[Content]{0}[Column1],
    Files = Folder.Files(FolderPath),
    Picked = Table.SelectRows(Files, each Text.StartsWith(Text.Lower([Name]), "consumption_") and Text.EndsWith(Text.Lower([Name]), ".csv")),
    Parsed = Table.AddColumn(Picked, "Data", each Table.PromoteHeaders(Csv.Document([Content], [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]), [PromoteAllScalars=true])),
    Combined = Table.Combine(Parsed[Data]),
    Kept = Table.SelectColumns(Combined, {"StoreCode", "ServiceMonth", "kWh", "kWhSource", "ConsumptionAvailableDate", "SourceFile", "SourceRowID"}),
    Blanks = Table.ReplaceValue(Kept, "", null, Replacer.ReplaceValue, {"StoreCode", "ServiceMonth", "kWh", "kWhSource", "ConsumptionAvailableDate", "SourceFile", "SourceRowID"}),
    Typed = Table.TransformColumnTypes(Blanks, {{"StoreCode", type text}, {"ServiceMonth", type date}, {"kWh", type number}, {"kWhSource", type text}, {"ConsumptionAvailableDate", type date}, {"SourceFile", type text}, {"SourceRowID", type number}}, "en-AU"),
    Sorted = Table.Sort(Typed, {{"SourceFile", Order.Ascending}, {"SourceRowID", Order.Ascending}})
in
    Sorted
