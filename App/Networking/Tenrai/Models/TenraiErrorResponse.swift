struct TenraiErrorResponse: Decodable {
    let status: Int?
    let type: String?
    let message: String?
    let error: String?
    let reportUrl: String?
}

enum TenraiAPIError: Error {
    case badStatusCode(statusCode: Int, response: TenraiErrorResponse?)
}
