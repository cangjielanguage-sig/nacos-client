package nacos_client.model

import std.collection.*
import commons_validation.commons.validation.macros.*
import derive.serify.*

@JsonSerify
@BeanValidate
publc open class InstanceDetail{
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
    @Validate[min = 1, max = 65535, format = "int16"]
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
    @Validate[format = "double"]
    public var weight: Option<Float64> = None

    /**
    * metadata
    */
    public var metadata: Option<HashMap<String, String>> = None
}