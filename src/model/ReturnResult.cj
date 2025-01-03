package nacos_sdk.model

import std.collection.*

import serde.*


@JsonSerialize

public class ReturnResult{
    /**
    * code
    */
    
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