package nacos_client.model

import std.collection.*
import commons_validation.commons.validation.macros.*
import derive.serify.*

@JsonSerify
@BeanValidate
publc open class InstanceData{

    /**
    * ip
    */
    public var ip: Option<String> = None
    
    /**
    * port
    */
    @Validate[min = 1, max = 65535, format = "int16"]
    public var port: Option<Int32> = None
    
    /**
    * weight
    */
    @Validate[format = "double"]
    public var healthy: Option<Float64> = None
    
    /**
    * healthy
    */
    public var healthy: Option<Bool> = None
    
    /**
    * enabled
    */
    public var enabled: Option<Bool> = None
    
    /**
    * ephemeral
    */
    public var ephemeral: Option<Bool> = None
    
    /**
    * serviceName
    */
    public var serviceName: Option<String> = None
    
    /**
    * clusterName
    */
    public var clusterName: Option<String> = None

    /**
    * metadata
    */
    public var metadata: Option<HashMap<String, String>> = None

    /**
    * instanceHeartBeatTimeOut
    */
    @Validate[format = "int64"]
    public var instanceHeartBeatTimeOut: Option<Int64> = None

    /**
    * ipDeleteTimeout
    */
    @Validate[format = "int64"]
    public var ipDeleteTimeout: Option<Int64> = None

    /**
    * instanceHeartBeatInterval
    */
    @Validate[format = "int64"]
    public var instanceHeartBeatInterval: Option<Int64> = None
}