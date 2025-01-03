package nacos_sdk.service

import std.io.*
import net.http.*
import nacos_sdk.model.*
import serde.utils.*
import nacos_sdk.utils.*

public class NamingService {
    var _client: Client
    var _host: String
    public init(client: Client, host: String) {
        _client = client
        _host = host
    }
    public func registerInstance(requestBody: InstanceParam): ReturnResult {
        var url = "http://" + _host + "/nacos/v2/ns/instance"

        var requestBuilder = HttpRequestBuilder().method("POST").header("Content-Type",
            "application/x-www-form-urlencoded;charset=utf-8").header("Request-Module", "Naming").url(url)
        let body = requestBody.toFormUrlEncoded()
        println(body)
        requestBuilder.body(body)

        let rsp = _client.send(requestBuilder.build())
        if (rsp.status == HttpStatusCode.STATUS_OK) {
            return jsonDeserialize<ReturnResult>(StringReader(rsp.body).readToEnd())
        } else {
            let msg = "Failed to call " + url + ", http status code: " + rsp.status.toString()
            throw HttpClientException(msg, rsp.status, StringReader(rsp.body).readToEnd())
        }
    }
}
