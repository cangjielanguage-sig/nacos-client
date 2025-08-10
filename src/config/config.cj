package nacos_sdk.config

import stdx.net.tls.*

public class ServerConfig {
    public var host: String = "127.0.0.1"
    public var port: UInt16 = 8848
    public func toString(): String {
        return "${host}:${port}"
    }
}

public class NacosConfig {
    public var serverCfg = Array<ServerConfig>()
    public var username: String = ""
    public var password: String = ""
    public init(sc: Array<ServerConfig>) {
        this.serverCfg = sc
    }
}
