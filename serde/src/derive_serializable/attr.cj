macro package derive.derive_serializable

import std.ast.*
import std.collection.*
import derive.meta.*

func nameValuesFromMetaItems(metaItems: Collection<MetaItem>): HashMap<String, String> {
    let result = HashMap<String, String>()
    for (item in metaItems) {
        match (item) {
            case NameValue(name, StrLit(val)) => result.add(name, val)
            case _ => Exception("@SerAttr: unknown attribute or unsupported format: `${item}`")
        }
    }
    result
}

class ContainerAttr {
    let genInit: Bool
    public let skipOption: Bool
    init(genInit: Bool, skipOption: Bool) {
        this.genInit = genInit
        this.skipOption = skipOption
    }

    static func fromMetaItems(items: ?ArrayList<MetaItem>): ContainerAttr {
        var genInit = true
        var skipOption = false

        for (item in items ?? ArrayList<MetaItem>([])) {
            match (item) {
                case NameValue("gen_init", BoolLit(val)) => genInit = val
                case Word("skip_none_serialize") => skipOption = true
                case _ => throw Exception("@DeriveSerializable: unknown attribute or unsupported format: `${item}`")
            }
        }

        ContainerAttr(genInit, skipOption)
    }
}

class FieldAttr {
    let default: ?String
    let serName: ?String
    let desName: ?String
    let serPropName: ?String
    let desPropName: ?String
    let skipSer: Bool
    let skipDes: Bool
    let typ: ?Tokens

    init(default: ?String, serName: ?String, desName: ?String, serPropName: ?String, desPropName: ?String, skipSer: Bool, skipDes: Bool, typ: ?Tokens) {
        this.default = default
        this.serName = serName
        this.desName = desName
        this.serPropName = serPropName
        this.desPropName = desPropName
        this.skipSer = skipSer
        this.skipDes = skipDes
        this.typ = typ
    }

    static func fromMetaItems(items: ?ArrayList<MetaItem>): FieldAttr {
        var default: ?String = None
        var serName: ?String = None
        var desName: ?String = None
        var serPropName: ?String = None
        var desPropName: ?String = None
        var skipSer = false
        var skipDes = false
        var typ: ?Tokens = None

        for (item in items ?? ArrayList<MetaItem>([])) {
            match (item) {
                case NameValue("default", StrLit(value)) => default = value

                case NameValue("rename", StrLit(name)) =>
                    serName = name
                    desName = name
                case NameValue("prop_name", StrLit(name)) =>
                    serName = name
                    desName = name
                case List("rename", list) => (serName, desName) = parseListValues("rename", list)
                case List("prop_name", list) => (serName, desName) = parseListValues("rename", list)
                case Word("skip") =>
                    skipSer = true
                    skipDes = true
                case Word("skip_serialize") => skipSer = true
                case Word("skip_deserialize") => skipDes = true

                // TODO: parse type tokens from string
                // case NameValue("type_name", StrLit(value)) =>
                //     typ = value
                case _ => throw Exception("@SerAttr: unknown attribute or unsupported format: `${item}`")
            }
        }

        FieldAttr(default, serName, desName, serPropName, desPropName, skipSer, skipDes, typ)
    }

    static func parseListValues(attrName: String, list: Collection<MetaItem>): (?String, ?String) {
        var serName: ?String = None
        var desName: ?String = None
        let nameValues = nameValuesFromMetaItems(list)
        var count = 0
        match (nameValues.get("serialize")) {
            case Some(val) =>
                count++
                serName = val

            case None => ()
        }
        match (nameValues.get("deserialize")) {
            case Some(val) =>
                count++
                desName = val

            case None => ()
        }
        if (count != nameValues.size) {
            throw Exception("@SerAttr: `rename` attribute contains unknown names: ${nameValues.keys().toArray()}")
        }
        return (serName, desName)
    }
}
// class EnumCtorAttr {}
