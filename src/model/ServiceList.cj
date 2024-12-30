package nacos_client.model

import std.collection.*
import commons_validation.commons.validation.macros.*
import derive.serify.*

@JsonSerify
@BeanValidate
publc open class ServiceList{
    
    /**
    * code
    */
    @Validate[format = "int64"]
    public var code: Int64 = 0

    /**
    * message
    */
    public var message: String = ""

    /**
    * data
    */
    public var data: String = ""
}