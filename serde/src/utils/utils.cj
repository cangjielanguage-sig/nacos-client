package derive.utils

import stdx.encoding.json.stream.*
import std.io.*

public func jsonDeserialize<T>(v: String): T where T <: JsonDeserializable<T> {
    let stream = ByteBuffer(v.size)
    stream.write(v.toArray())
    let reader = JsonReader(stream)
    return T.fromJson(reader)
}

public func jsonSerialize<T>(v: T): Array<Byte> where T <: JsonSerializable {
    let stream = ByteBuffer()
    let writer = JsonWriter(stream)
    writer.writeValue<T>(v)
    writer.flush()
    return stream.bytes()
}

public func jsonSerializeToString<T>(v: T): String where T <: JsonSerializable {
    return String.fromUtf8(jsonSerialize<T>(v))
}
