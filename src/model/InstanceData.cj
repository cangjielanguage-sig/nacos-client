package nacos_sdk.model

import std.collection.*

import derive.serify.*


@JsonSerify

public class InstanceData{

    /**
    * ip
    */
    public var ip: Option<String> = None
    
    /**
    * port
    */
    
    public var port: Option<Int32> = None
    
    /**
    * weight
    */
    
    public var weight: Option<Float64> = None
    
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
    
    public var instanceHeartBeatTimeOut: Option<Int64> = None

    /**
    * ipDeleteTimeout
    */
    
    public var ipDeleteTimeout: Option<Int64> = None

    /**
    * instanceHeartBeatInterval
    */
    
    public var instanceHeartBeatInterval: Option<Int64> = None
}