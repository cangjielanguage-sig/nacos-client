# nacos 仓颉SDK

nacos的仓颉SDK，当前处于开发中，已经实现服务注册，注销、查询、更新这几个功能，其他待完善。

## 使用样例
```cangjie
package nacos_sdk

import stdx.net.http.*
import std.collection.*
import nacos_sdk.client.*
import nacos_sdk.model.*
import nacos_sdk.config.*

main() {
    var config = ServerConfig()
    config.host = "127.0.0.1"
    config.port = 8848
    let client = ClientBuilder().build()
    let nc = NacosConfig()
    let ns = NamingService(client, nc)
    var instParam = InstanceParam()
    instParam.serviceName = "ms1"
    instParam.ip = "127.0.0.1"
    instParam.port = 8088
    instParam.namespaceId = "public"
    instParam.groupName = "DEFAULT_GROUP"
    instParam.clusterName = "DEFAULT"
    instParam.healthy = true
    instParam.weight = 1.0
    instParam.enabled = true
    instParam.ephemeral = false
    instParam.metadata = HashMap<String, String>([("c1", "foo")])
    ns.registerInstance(instParam)

    // 1. 构建 Server 实例
    let server = ServerBuilder().addr("127.0.0.1").port(8080).build()
    // 2. 注册 HttpRequestHandler
    server.distributor.register(
        "/index",
        {
            httpContext => httpContext.responseBuilder.body("Hello 仓颉!")
        }
    )
    // 3. 启动服务
    server.serve()
}

```