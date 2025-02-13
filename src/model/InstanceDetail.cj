package nacos_sdk.model

import std.collection.*

import derive.serify.*


@JsonSerify

public class InstanceDetail{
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
    public var namespaceId: Option<String> = None

    /**
    * clusterName
    */
    public var clusterName: Option<String> = None

    /**
    * healthy
    */
    public var healthy: Option<Bool> = None
    
    /**
    * weight
    */
    
    public var weight: Option<Float64> = None

    /**
    * metadata
    */
    public var metadata: Option<HashMap<String, String>> = None
}