package nacos_client.model

import std.collection.*
import commons_validation.commons.validation.macros.*
import derive.serify.*
import derive.serialization.*

@JsonSerify
@BeanValidate
publc open class InstanceParam{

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
    * groupName
    */
    public var groupName: Option<String> = None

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
    * enabled
    */
    public var enabled: Option<Bool> = None

    /**
    * ephemeral
    */
    public var ephemeral: Option<Bool> = None


    /**
    * metadata
    */
    public var metadata: Option<HashMap<String, String>> = None

    public func toFormUrlEncoded(): String{
        var form = Form()
        form.add("serviceName",serviceName)
        form.add("ip",ip)
        form.add("port",port.toString())
        if (let Some(namespaceId) <- namespaceId){
            form.add("namespaceId",namespaceId)
        }
        if (let Some(groupName) <- groupName){
            form.add("groupName",groupName)
        }
        if (let Some(clusterName) <- clusterName){
            form.add("clusterName",clusterName)
        }
        if (let Some(healthy) <- healthy){
            form.add("healthy",healthy.toString())
        }
        if (let Some(weight) <- weight){
            form.add("weight",weight.toString())
        }
        if (let Some(enabled) <- enabled){
            form.add("enabled",enabled.toString())
        }
        if (let Some(ephemeral) <- ephemeral){
            form.add("ephemeral",ephemeral.toString())
        }
        if (let Some(metadata) <- metadata){
            form.add("metadata",jsonSerializeToString<HashMap<String,String>>(metadata))
        }
        return form.toEncodeString()
    }
}