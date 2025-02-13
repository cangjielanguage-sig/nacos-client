package nacos_sdk.model

import std.collection.*
import derive.serify.*

@JsonSerify
public open class HealthData{
    
    /**
    * namespaceId
    */
    public var namespaceId: Option<String> = None

    /**
    * groupName
    */
    public var groupName: Option<String> = None
    
    /**
    * serviceName
    */
    public var serviceName: Option<String> = None
    
    /**
    * clusterName
    */
    public var clusterName: Option<String> = None
    
    /**
    * ip
    */
    public var ip: Option<String> = None
    
    /**
    * port
    */
    public var port: Option<Int32> = None
    
    /**
    * healthy
    */
    public var healthy: Option<Bool> = None
    
}