import CoreTransferable
import Foundation
import UniformTypeIdentifiers

/// Fichier CSV partageable avec `ShareLink`. Il n'est créé qu'au moment du partage.
struct MonthCSVFile: Transferable, Sendable {
    let name: String
    let contents: String

    init(report: MonthReport) {
        name = report.csvFileName
        contents = report.csv
    }

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .commaSeparatedText) { file in
            SentTransferredFile(try file.write())
        }
    }

    /// Le marqueur BOM en tête de fichier permet à Excel de reconnaître les accents.
    func write(to directory: URL = .temporaryDirectory) throws -> URL {
        let url = directory.appending(path: name)
        try Data(("\u{FEFF}" + contents).utf8).write(to: url, options: .atomic)
        return url
    }
}
