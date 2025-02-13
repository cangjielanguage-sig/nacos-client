package nacos_sdk.model

import std.collection.*
import derive.serify.*

@JsonSerify
public class ServiceList {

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
