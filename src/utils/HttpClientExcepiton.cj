package nacos_sdk.utils

public class HttpClientException <: Exception {
    private var status: UInt16
    private var body: String
    public init(msg: String) {
        super(msg)
        status = 500
        body = ""
    }
    public init(msg: String, responseStatus: UInt16, responseBody: String) {
        super(msg)
        status = responseStatus
        body = responseBody
    }

    protected override func getClassName(): String {
        return "HttpClientException"
    }

    public prop httpStatusCode: UInt16 {
        get() {
            return status
        }
    }

    public prop response: String {
        get() {
            return body
        }
    }
}
