macro package derive.derive_serializable

import std.ast.*
import std.collection.*
import derive.meta.*

// ┌───────────────────────┬─────────────┐
// │ var decl              │ deserialize │
// ├───────────────────────┼─────────────┤
// │ let xxx: Int64        │ MUST_DES    │
// │ let xxx: ?Int64       │ MUST_DES    │
// ├───────────────────────┼─────────────┤
// │ let xxx: Int64 = 111  │ CANNOT_DES  │
// │ let xxx: ?Int64 = 111 │ CANNOT_DES  │
// ├───────────────────────┼─────────────┤
// │ var xxx: Int64        │ MUST_DES    │
// │ var xxx: ?Int64       │ MUST_DES    │
// │ var xxx: Int64 = 111  │ OPTION_DES  │
// │ var xxx: ?Int64 = 111 │ OPTION_DES  │
// └───────────────────────┴─────────────┘
enum NeedDes {
    MUST_DES | CANNOT_DES | OPTION_DES
}

class Field {
    let identifier: String
    let typ: ?Tokens
    let attr: FieldAttr
    let isVar: Bool
    let hasInitializer: Bool
    let isPrivateAttr: Bool
    init(identifier: String, typ: ?Tokens, attr: FieldAttr, isVar: Bool, hasInitializer: Bool, isPrivateAttr: Bool) {
        this.identifier = identifier
        this.typ = typ
        this.attr = attr
        this.isVar = isVar
        this.hasInitializer = hasInitializer
        this.isPrivateAttr = isPrivateAttr
    }
    func check(): Unit {
        // TODO: other check?
        match (needDes) {
            case MUST_DES | OPTION_DES =>
                attr.typ ?? match (this.typ) {
                    case Some(val) => val
                    case None => throw Exception(
                        "The type of the `${identifier}` field cannot be inferred, please provide the field type using @SerAttr[type_name=\"...\"] or type annotation"
                    )
                }
                ()
            case CANNOT_DES => ()
        }

        if (attr.skipDes) {
            match (needDes) {
                case MUST_DES => throw Exception("Field `${identifier}` cannot be skipped")
                case _ => ()
            }
        }
    }
    prop needDes: NeedDes {
        get() {
            if (!hasInitializer) {
                MUST_DES
            } else {
                if (isVar) {
                    OPTION_DES
                } else {
                    CANNOT_DES
                }
            }
        }
    }
}

// class EnumCtor {
//     let identifier: String
//     let types: Array<String>
//     let attr: EnumCtorAttr
//     init(identifier: String, types: Array<String>, attr: EnumCtorAttr) {
//         this.identifier = identifier
//         this.types = types
//         this.attr = attr
//     }
// }
enum Body {
    Fields(Array<Field>)
    // | Ctors(Array<EnumCtor>)
}

class Container {
    let identifier: String
    let attr: ContainerAttr

    var typParams: ?Tokens
    var constraints: ?ArrayList<GenericConstraint>
    let body: Body
    init(identifier: String, attr: ContainerAttr, body: Body, typeParams!: ?Tokens = None,
        constraints!: ?ArrayList<GenericConstraint> = None) {
        this.identifier = identifier
        this.attr = attr
        this.body = body
        this.typParams = typeParams
        this.constraints = constraints
        check()
    }

    static func fromDecl(
        decl: Decl,
        bodyDecls: ArrayList<Decl>,
        deriveAttr: ArrayList<MetaItem>,
        fieldAttrs: Array<(ArrayList<MetaItem>, Tokens)>
    ): Container {
        let identifier = decl.identifier.value
        let typParams: Tokens
        let attr = ContainerAttr.fromMetaItems(deriveAttr)
        let varDecls = ArrayList<VarDecl>()

        for (bodyDecl in bodyDecls) {
            if (bodyDecl is VarDecl) {
                varDecls.append((bodyDecl as VarDecl).getOrThrow())
            }
        }
        if (decl.isGenericDecl) {
            typParams = try {
                decl.genericParam.parameters
            } catch (e: Exception) {
                Tokens()
            }
            if (decl.genericConstraint.size == 0) {
                return Container(identifier, attr, Body.fromVarDecls(varDecls, fieldAttrs), typeParams: typParams)
            }
            return Container(identifier, attr, Body.fromVarDecls(varDecls, fieldAttrs), typeParams: typParams,
                constraints: decl.genericConstraint)
        }

        return Container(identifier, attr, Body.fromVarDecls(varDecls, fieldAttrs))
    }

    func check(): Unit {
        match (body) {
            case Fields(fields) => for (fil in fields) {
                fil.check()
            }
        }
    }
}

extend Body {
    static func fromVarDecls(decls: Iterable<VarDecl>, attrs: Array<(ArrayList<MetaItem>, Tokens)>): Body {
        let attrMap = HashMap<String, ArrayList<MetaItem>>()
        for ((metaItems, input) in attrs) {
            let varDecl = try {
                (parseDecl(input) as VarDecl).getOrThrow()
            } catch (e: Exception) {
                continue
            }
            let ident = varDecl.identifier.value
            attrMap[ident] = metaItems
        }
        let fields = ArrayList<Field>()
        for (decl in decls) {
            let ident = decl.identifier.value
            let attr = FieldAttr.fromMetaItems(attrMap.get(ident))
            let typ = typeFromVarDecl(decl)
            let isVar = decl.keyword.kind == TokenKind.VAR
            let hasInitializer = try {
                decl.expr
                true
            } catch (e: Exception) {
                false
            }
            let isPrivateAttr = decl.modifiers.toTokens().toString().contains("private")
            fields.append(Field(ident, typ, attr, isVar, hasInitializer, isPrivateAttr))
        }

        Fields(fields.toArray())
    }
}

func typeFromVarDecl(decl: VarDecl): ?Tokens {
    try {
        var val = decl.declType
        var unwrap = val
        while (unwrap is ParenType) {
            unwrap = (unwrap as ParenType).getOrThrow().parenthesizedType
        }
        if (unwrap is PrefixType) {
            let optionType = (unwrap as PrefixType).getOrThrow()
            let quest = Tokens(Array(Int64(optionType.prefixOps.size) - 1, item: Token(QUEST)))
            quote(std.core.Option<$(quest)$(optionType.baseType.toTokens())>)
        } else {
            unwrap.toTokens()
        }
    } catch (e: Exception) {
        None
    }
}
