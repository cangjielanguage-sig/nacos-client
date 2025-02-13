package nacos_sdk.client

import std.collection.*
import std.time.Duration
import std.io.{StringReader, InputStream}
import encoding.url.Form
import encoding.json.*
import net.http.*
import derive.utils.*
import nacos_sdk.model.*
import nacos_sdk.utils.*
import nacos_sdk.config.*

public class NamingService {
    private var _client: Client
    private var _config: NacosConfig
    var scheme: String

    public init(client: Client, config: NacosConfig) {
        _client = client
        _config = config
        if (client.getTlsConfig().isSome()) {
            scheme = "HTTPS"
        } else {
            scheme = "HTTP"
        }
    }

    public func clostClient() {
        _client.close()
    }

    /**
     * Logs user into the system
     */
    public func getInstance(namespaceId: Option<String>, groupName: Option<String>, serviceName: String,
        clusterName: Option<String>, ip: String, port: Option<Int32>): InstanceDetail {
        var url = "${scheme}://${_config.host}:${_config.port}/nacos/v2/ns/instance"

        var form = Form()
        match (namespaceId) {
            case Some(v) => form.set("namespaceId", v.toString())
            case None => ()
        }
        match (groupName) {
            case Some(v) => form.set("groupName", v.toString())
            case None => ()
        }
        form.set("serviceName", serviceName.toString())
        match (clusterName) {
            case Some(v) => form.set("clusterName", v.toString())
            case None => ()
        }
        form.set("ip", ip.toString())
        match (port) {
            case Some(v) => form.set("port", v.toString())
            case None => ()
        }
        url = url + "?" + form.toEncodeString()

        var requestBuilder = HttpRequestBuilder().method("GET").url(url)

        let rsp = _client.send(requestBuilder.build())
        if (rsp.status == HttpStatusCode.STATUS_OK) {
            return jsonDeserialize<InstanceDetail>(StringReader(rsp.body).readToEnd())
        } else {
            let msg = "Failed to call " + url + ", http status code: " + rsp.status.toString()
            throw HttpClientException(msg, rsp.status, StringReader(rsp.body).readToEnd())
        }
    }

    /**
     * 注册一个实例
     */
    public func registerInstance(requestBody: InstanceParam): ReturnResult {
        var url = "${scheme}://${_config.host}:${_config.port}/nacos/v2/ns/instance"

        var requestBuilder = HttpRequestBuilder().method("POST").header("Content-Type",
            "application/x-www-form-urlencoded;charset=utf-8").header("Request-Module", "Naming").url(url)
        let body = requestBody.toFormUrlEncoded()
        requestBuilder.body(body)

        let rsp = _client.send(requestBuilder.build())
        if (rsp.status == HttpStatusCode.STATUS_OK) {
            return jsonDeserialize<ReturnResult>(StringReader(rsp.body).readToEnd())
        } else {
            let msg = "Failed to call " + url + ", http status code: " + rsp.status.toString()
            throw HttpClientException(msg, rsp.status, StringReader(rsp.body).readToEnd())
        }
    }

    /**
     * 注销一个实例
     */
    public func deregisterInstance(requestBody: InstanceParam): ReturnResult {
        var url = "${scheme}://${_config.host}:${_config.port}/nacos/v2/ns/instance"

        var requestBuilder = HttpRequestBuilder().method("DELETE").url(url)

        requestBuilder.body(jsonSerializeToString<InstanceParam>(requestBody))

        let rsp = _client.send(requestBuilder.build())
        if (rsp.status == HttpStatusCode.STATUS_OK) {
            return jsonDeserialize<ReturnResult>(StringReader(rsp.body).readToEnd())
        } else {
            let msg = "Failed to call " + url + ", http status code: " + rsp.status.toString()
            throw HttpClientException(msg, rsp.status, StringReader(rsp.body).readToEnd())
        }
    }

    /**
     * 更新一个实例
     */
    public func updateInstance(requestBody: InstanceParam): ReturnResult {
        var url = "${scheme}://${_config.host}:${_config.port}/nacos/v2/ns/instance"

        var requestBuilder = HttpRequestBuilder().method("PUT").url(url)

        requestBuilder.body(jsonSerializeToString<InstanceParam>(requestBody))

        let rsp = _client.send(requestBuilder.build())
        if (rsp.status == HttpStatusCode.STATUS_OK) {
            return jsonDeserialize<ReturnResult>(StringReader(rsp.body).readToEnd())
        } else {
            let msg = "Failed to call " + url + ", http status code: " + rsp.status.toString()
            throw HttpClientException(msg, rsp.status, StringReader(rsp.body).readToEnd())
        }
    }

    /**
     * Logs out current logged in user session
     */
    public func logoutUser(user_Agent: Option<String>, client_Version: Option<String>, namespaceId: Option<String>,
        groupName: Option<String>, serviceName: String, clusterName: Option<String>, ip: Option<String>,
        port: Option<Int32>, healthyOnly: Option<Bool>, app: Option<Int32>): ServiceList {
        var url = "${scheme}://${_config.host}:${_config.port}/nacos/v2/ns/instance/list"

        var form = Form()
        match (namespaceId) {
            case Some(v) => form.set("namespaceId", v.toString())
            case None => ()
        }
        match (groupName) {
            case Some(v) => form.set("groupName", v.toString())
            case None => ()
        }
        form.set("serviceName", serviceName.toString())
        match (clusterName) {
            case Some(v) => form.set("clusterName", v.toString())
            case None => ()
        }
        match (ip) {
            case Some(v) => form.set("ip", v.toString())
            case None => ()
        }
        match (port) {
            case Some(v) => form.set("port", v.toString())
            case None => ()
        }
        match (healthyOnly) {
            case Some(v) => form.set("healthyOnly", v.toString())
            case None => ()
        }
        match (app) {
            case Some(v) => form.set("app", v.toString())
            case None => ()
        }
        url = url + "?" + form.toEncodeString()

        var requestBuilder = HttpRequestBuilder().method("GET").url(url)

        var headers = HttpHeaders()
        match (user_Agent) {
            case Some(v) => form.set("User_Agent", v.toString())
            case None => ()
        }
        match (client_Version) {
            case Some(v) => form.set("Client_Version", v.toString())
            case None => ()
        }
        requestBuilder.addHeaders(headers)

        let rsp = _client.send(requestBuilder.build())
        if (rsp.status == HttpStatusCode.STATUS_OK) {
            return jsonDeserialize<ServiceList>(StringReader(rsp.body).readToEnd())
        } else {
            let msg = "Failed to call " + url + ", http status code: " + rsp.status.toString()
            throw HttpClientException(msg, rsp.status, StringReader(rsp.body).readToEnd())
        }
    }

    /**
     * 更新实例健康状态
     */
    public func updateInstanceHealth(requestBody: HealthData): ReturnResult {
        var url = "${scheme}://${_config.host}:${_config.port}/nacos/v2/health/instance"

        var requestBuilder = HttpRequestBuilder().method("PUT").url(url)

        requestBuilder.body(jsonSerializeToString<HealthData>(requestBody))

        let rsp = _client.send(requestBuilder.build())
        if (rsp.status == HttpStatusCode.STATUS_OK) {
            return jsonDeserialize<ReturnResult>(StringReader(rsp.body).readToEnd())
        } else {
            let msg = "Failed to call " + url + ", http status code: " + rsp.status.toString()
            throw HttpClientException(msg, rsp.status, StringReader(rsp.body).readToEnd())
        }
    }
}
