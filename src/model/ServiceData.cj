package nacos_client.model

import std.collection.*
import commons_validation.commons.validation.macros.*
import derive.serify.*

@JsonSerify
@BeanValidate
publc open class ServiceData{

    /**
    * name
    */
    public var name: Option<String> = None

    /**
    * groupName
    */
    public var groupName: Option<String> = None
    
    /**
    * clusters
    */
    public var clusters: Option<String> = None

    /**
    * cacheMillis
    */
    @Validate[min = 1,  format = "int64"]
    public var cacheMillis: Option<Int64> = None

    /**
    * hosts
    */
    public var hosts: Array<InstanceData> = []

    /**
    * lastRefTime
    */
    public var lastRefTime: Option<Int32> = None

    /**
    * checksum
    */
    public var checksum: Option<Int32> = None

    /**
    * allIPs
    */
    public var allIPs: Option<Bool> = None

    /**
    * reachProtectionThreshold
    */
    public var reachProtectionThreshold: Option<Bool> = None

    /**
    * valid
    */
    public var valid: Option<Bool> = None
}