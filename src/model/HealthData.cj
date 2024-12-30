package nacos_client.model

import std.collection.*
import commons_validation.commons.validation.macros.*
import derive.serify.*

@JsonSerify
@BeanValidate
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
    @Validate[min = 1, max = 65535, format = "int16"]
    public var port: Option<Int32> = None
    
    /**
    * healthy
    */
    public var healthy: Option<Bool> = None
    
}