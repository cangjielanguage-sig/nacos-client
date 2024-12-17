package nacos_client.utils

import std.collection.*
import encoding.url.*

func GetUrlFormedMap(source: Map<String, String>): String {
	var form = Form()
	for ((k,v) in source) {
		form.add(k,v)
	}	
	return form.toEncodeString()
}
