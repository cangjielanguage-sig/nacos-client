package nacos_client.schema

import std.collection.*

public struct Instance {
    var serviceName: String = ""
    var ip = ""
    var port = 0

    var namespaceId = "public"
    var groupName = "DEFAULT_GROUP"

    var clusterName = "DEFAULT"
    var healthy = true
    var weight = 1.0
    var enabled = true
    var metadata: Map<String, String> = HashMap<String, String>() // json schema string
    var ephemeral = false
}

public struct Result {
    var code = 0
    var message: String = ""
    var data = false
}
