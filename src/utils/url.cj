package nacos_sdk.utils

import std.collection.*
import stdx.encoding.url.*

func GetUrlFormedMap(source: Map<String, String>): String {
	var form = Form()
	for ((k,v) in source) {
		form.add(k,v)
	}	
	return form.toEncodeString()
}
