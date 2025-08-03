package nacos_sdk.model

import std.collection.*
import stdx.encoding.url.*
import derive.serify.*
import derive.utils.*

@JsonSerify
public class InstanceParam {

    /**
     * serviceName
     */
    public var serviceName: String = ""

    /**
     * ip
     */
    public var ip: String = ""

    /**
     * port
     */
    public var port: Int32 = 0

    /**
     * namespaceId
     */
    public var namespaceId: Option<String> = "public"

    /**
     * groupName
     */
    public var groupName: Option<String> = "DEFAULT_GROUP"

    /**
     * clusterName
     */
    public var clusterName: Option<String> = "DEFAULT"

    /**
     * healthy
     */
    public var healthy: Option<Bool> = true

    /**
     * weight
     */
    public var weight: Option<Float64> = 1.0

    /**
     * enabled
     */
    public var enabled: Option<Bool> = true

    /**
     * ephemeral
     */
    public var ephemeral: Option<Bool> = false

    /**
     * metadata
     */
    public var metadata: Option<HashMap<String, String>> = None

    public func toFormUrlEncoded(): String {
        var form = Form()
        form.add("serviceName", serviceName)
        form.add("ip", ip)
        form.add("port", port.toString())
        if (let Some(namespaceId) <- namespaceId) {
            form.add("namespaceId", namespaceId)
        }
        if (let Some(groupName) <- groupName) {
            form.add("groupName", groupName)
        }
        if (let Some(clusterName) <- clusterName) {
            form.add("clusterName", clusterName)
        }
        if (let Some(healthy) <- healthy) {
            form.add("healthy", healthy.toString())
        }
        if (let Some(weight) <- weight) {
            form.add("weight", weight.toString())
        }
        if (let Some(enabled) <- enabled) {
            form.add("enabled", enabled.toString())
        }
        if (let Some(ephemeral) <- ephemeral) {
            form.add("ephemeral", ephemeral.toString())
        }
        if (let Some(metadata) <- metadata) {
            form.add("metadata", jsonSerializeToString<HashMap<String, String>>(metadata))
        }
        return form.toEncodeString()
    }
}
