package nacos_client

import net.http.*
import std.collection.*
import nacos_client.client.*
import nacos_client.model.*

main() {
    let client = ClientBuilder().build()
    let ns = NS(client,host:"rnd-ng-repo1.huawei.com:8848")
    let insParam = InstanceParam()
    instParam.serviceName = "ms1"
    instParam.ip = ""
    instParam.port = 8088
    instParam.namespaceId = "public"
    instParam.groupName = "DEFAULT_GROUP"
    instParam.clusterName = "DEFAULT"
    instParam.healthy = true
    instParam.weight = 1.0
    instParam.enabled = true
    instParam.ephemeral = false
    instParam.metadata = HashMap<String,String>([("c1","foo")])
    ns.registerInstance(instParam)


    // 1. 构建 Server 实例
    let server = ServerBuilder()
                        .addr("127.0.0.1")
                        .port(8080)
                        .build()
    // 2. 注册 HttpRequestHandler
    server.distributor.register("/index", {httpContext =>
        httpContext.responseBuilder.body("Hello 仓颉!")
    })
    // 3. 启动服务
    server.serve()
}