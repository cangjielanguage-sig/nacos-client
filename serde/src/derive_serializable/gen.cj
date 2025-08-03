macro package derive.derive_serializable

public import stdx.encoding.json.stream.*
import std.ast.*
import std.collection.*
import derive.meta.*

extend Container {
    func genInit(): Tokens {
        if (!attr.genInit) {
            return Tokens()
        }

        let fields = match (this.body) {
            case Fields(val) => val
        }

        var tokens = quote(init$(Token(LPAREN)))

        var isFirstParam = true
        for (fil in fields) {
            if (fil.attr.skipDes) {
                continue
            }

            let ident = Token(IDENTIFIER, fil.identifier)
            let typ = fil.attr.typ ?? fil.typ.getOrThrow()

            let comma = if (!isFirstParam) {
                quote(,)
            } else {
                Tokens()
            }
            match (fil.needDes) {
                case MUST_DES =>
                    isFirstParam = false
                    tokens = tokens + quote($comma$ident!: $typ)
                case OPTION_DES =>
                    isFirstParam = false
                    tokens = tokens + quote($comma$ident!: ?$typ)
                case CANNOT_DES => ()
            }
        }
        if (isFirstParam) {
            return Tokens()
        }

        tokens = tokens + quote(
            $(Token(RPAREN))$(Token(LCURL))
        )

        for (fil in fields) {
            if (fil.attr.skipDes) {
                continue
            }

            let ident = Token(IDENTIFIER, fil.identifier)

            match (fil.needDes) {
                case MUST_DES => tokens = tokens + quote(
                        this.$ident = $ident
                    )
                case OPTION_DES => tokens = tokens + quote(
                        match($ident) {
                            case Some(val) => this.$ident = val
                            case _ => ()
                        }
                    )
                case CANNOT_DES => ()
            }
        }
        tokens + Token(RCURL)
    }
    func genInit(isExistNoneParamsInitFunc: Bool): Tokens {
        var tokens = Tokens()
        if (!isExistNoneParamsInitFunc) {
            tokens += quote(public init () {})
        }
        tokens
    }
    func genExtendSerializable(): Tokens {
        let ident = Token(IDENTIFIER, identifier)
        quote(
            $(Token(NL))
            extend $ident <: serialization.Serializable<$ident> {
                $(genSerialize())
                $(genDeserialize())
            }
        )
    }

    func genSerialize(): Tokens {
        var tokens = quote(
            public func serialize(): serialization.DataModel $(Token(LCURL))
                let dms = serialization.DataModelStruct()
        )

        match (body) {
            case Fields(fields) => for (fil in fields) {
                if (fil.attr.skipSer) {
                    continue
                }
                let serName = fil.attr.serName ?? fil.identifier
                let ident = Token(IDENTIFIER, fil.identifier)
                tokens = tokens + quote(
                        dms.add(serialization.field($serName, $ident))
                    )
            }
        }

        tokens + quote(
            dms
        $(Token(RCURL)))
    }

    func genDeserialize(): Tokens {
        let cntrIdent = Token(IDENTIFIER, identifier)
        var tokens = quote(
            public static func deserialize(dm: serialization.DataModel): $cntrIdent $(Token(LCURL))
                let dms: serialization.DataModelStruct = match (dm as serialization.DataModelStruct) {
                    case std.core.Option.Some(val) => val
                    case _ => (serialization.DataModelStruct.fromJson(dm.toJson()) as serialization.DataModelStruct).getOrThrow()
                }

                $cntrIdent$(Token(LPAREN)))

        match (body) {
            case Fields(fields) =>
                var isFirstParam = true
                for (fil in fields) {
                    if (fil.attr.skipDes) {
                        continue
                    }
                    let desName = fil.attr.desName ?? fil.identifier
                    let ident = Token(IDENTIFIER, fil.identifier)
                    let typ = fil.attr.typ ?? fil.typ.getOrThrow()
                    let comma = if (!isFirstParam) {
                        quote(,)
                    } else {
                        Tokens()
                    }

                    match (fil.needDes) {
                        case MUST_DES =>
                            isFirstParam = false
                            tokens = tokens + quote(
                                $comma$ident: $typ.deserialize(dms.get($desName))
                            )
                        case OPTION_DES =>
                            isFirstParam = false
                            let optionType = quote(std.core.Option<$typ>)
                            tokens = tokens + quote($comma$ident: $optionType.deserialize(dms.get($desName)))
                        case CANNOT_DES => ()
                    }
                }
        }

        tokens = tokens + quote($(Token(RPAREN))$(Token(RCURL)))

        tokens
    }
    func genJsonSerializable(classSuperTypes: ArrayList<TypeNode>, classModifiers: Tokens) {
        quote(
                $(genJsonSerialize(classSuperTypes, classModifiers))
                $(genJsonDeserialize(classSuperTypes))
            }
        )
    }
    func genJsonSerialize(classSuperTypes: ArrayList<TypeNode>, classModifiers: Tokens): Tokens {
        var tokens = quote(
            $classModifiers func toJson(w: JsonWriter): Unit $(Token(LCURL))
                w.startObject()
                toJsonWriter(w)
                w.endObject()
            $(Token(RCURL))
        )
        tokens.append(
            quote(
            $classModifiers func toJsonWriter(w: JsonWriter): Unit  $(Token(LCURL))
        ))
        match (body) {
            case Fields(fields) => for (field in fields) {
                if (field.attr.skipSer) {
                    continue
                }
                let serName = field.attr.serName ?? field.attr.serPropName ?? field.identifier
                let ident = Token(IDENTIFIER, field.attr.serPropName ?? field.identifier)
                if (attr.skipOption && !field.typ.isNone() && field.typ.getOrThrow().toString().startsWith("Option") ||
                    field.typ.getOrThrow().toString().startsWith("std . core . Option")) {
                    tokens.append(
                        quote(
                            if (!$ident.isNone()) {
                                w.writeName($serName).writeValue($ident)
                            }
                        )
                    )
                } else {
                    tokens.append(
                        quote(
                        w.writeName($serName).writeValue($ident)
                    ))
                }
            }
        }
        if (hasInheriParentClass(classSuperTypes)) {
            tokens.append(quote(
                super.toJsonWriter(w)
            ))
        }
        tokens + quote($(Token(RCURL)))
    }

    func genJsonDeserialize(classSuperTypes: ArrayList<TypeNode>): Tokens {
        let curIdent = Token(IDENTIFIER, identifier)
        let classGenerics = getClassGenerics()
        var tokens: Tokens = quote(
            public static func fromJson(r: JsonReader): $curIdent$classGenerics $(Token(LCURL))
        )

        tokens.append(
            quote(
                var obj: $curIdent$classGenerics = $curIdent$classGenerics()
                while (let Some(v) <- r.peek()) {
                    match (v) {
                        case JsonToken.BeginObject =>
                            r.startObject()
                            while (r.peek() != JsonToken.EndObject) {
                                let n = r.readName()
                                if (!$curIdent$classGenerics.fromJsonReader(r, obj, n)) {
                                    r.skip()
                                }
                            }
                            r.endObject()
                            break
                        case _ => throw Exception("Invalid stream, not start by object or array.")
                    }
                }
                obj
            $(Token(RCURL))
        ))

        tokens.append(
            quote(
            public static func fromJsonReader(r: JsonReader, obj: $curIdent$classGenerics, n: String): Bool {
        ))

        match (body) {
            case Fields(fields) => for (field in fields) {
                if (field.attr.skipDes) {
                    continue
                }

                let ident = Token(IDENTIFIER, field.attr.desPropName ?? field.identifier)
                let typ = field.attr.typ ?? field.typ.getOrThrow()

                var identValue = Token(IDENTIFIER, "unsafe{ zeroValue() }")
                if (typ.toString().contains("Option")) {
                    identValue = Token(IDENTIFIER, "None")
                }
                match (field.needDes) {
                    case MUST_DES => throw Exception("@JsonSerialize: member var must be assigned default values. => ${ident.toTokens()}")
                    case OPTION_DES => tokens += quote(
                        var $ident: ?$typ = None
                    )
                    case CANNOT_DES => ()
                }
            }
        }

        tokens.append(quote(match(n) {))
        match (body) {
            case Fields(fields) => for (field in fields) {
                if (field.attr.skipDes) {
                    continue
                }
                let desName = field.attr.desName ?? field.attr.desPropName ?? field.identifier
                let desNameStr = Token(STRING_LITERAL, desName)
                let ident = Token(IDENTIFIER, field.attr.desPropName ?? field.identifier)
                let typ = field.attr.typ ?? field.typ.getOrThrow()

                match (field.needDes) {
                    case MUST_DES => throw Exception(
                        "@JsonSerialize: member var must be assigned default values. => ${ident.toTokens()}")
                    case OPTION_DES => tokens += quote(
                        case $desNameStr => $ident = r.readValue<$typ>(); obj.$ident = $ident.getOrThrow()
                    )
                    case CANNOT_DES => ()
                }
            }
        }

        if (hasInheriParentClass(classSuperTypes)) {
            let superClassTokens: Tokens = classSuperTypes[0].toTokens()
            tokens.append(
                quote(
                case _ => return $superClassTokens.fromJsonReader(r, obj, n)
            ))
        } else {
            tokens += quote(
                case _ => return false
            )
        }

        tokens.append(quote(}))

        tokens.append(quote(
                true
            $(Token(RCURL))
        ))
        return tokens
    }

    func getOriginGenericConstraintTokens(constraints: ArrayList<GenericConstraint>, generic: Token): Tokens {
        var genericTokens = Tokens()
        for (constraint in constraints) {
            if (constraint.typeArgument.toTokens().toString() == generic.toTokens().toString()) {
                for (upperBound in constraint.upperBounds) {
                    genericTokens.append(quote(& $upperBound))
                }
            }
        }
        genericTokens
    }

    func getGenericToken(generics: Tokens, constraints: ArrayList<GenericConstraint>): Tokens {
        var genericTokens = Tokens()
        var generic: Token
        for (i in 0..(generics.size - 1)) {
            generic = generics[i]
            genericTokens = genericTokens.append(quote($generic <: JsonDeserializable<$generic> & JsonSerializable)).
                append(getOriginGenericConstraintTokens(constraints, generic)).append(quote(,))
        }
        generic = generics[generics.size - 1]
        genericTokens.append(quote($generic <: JsonDeserializable<$generic> & JsonSerializable)).append(
            getOriginGenericConstraintTokens(constraints, generic)).append(quote(,))
    }

    func getClassGenerics(): Tokens {
        var tokens = Tokens()
        if (let Some(generics) <- typParams) {
            var genericTokens = Tokens()
            var startFlag = true
            for (param in generics) {
                if (!startFlag) {
                    genericTokens.append(Token(COMMA))
                }
                genericTokens.append(param)
                startFlag = false
            }
            tokens.append(quote(<)).append(genericTokens).append(quote(>))
        }
        tokens
    }

    func hasInheriParentClass(classSuperTypes: ArrayList<TypeNode>): Bool {
        if (classSuperTypes.size == 0) {
            return false
        }
        let curIdent = Token(IDENTIFIER, identifier)
        let classGenerics = getClassGenerics()
        let classIdentifierTokens = quote($curIdent$classGenerics)
        if (classSuperTypes[0].toTokens().toString().replace(" ", "") ==
            "IBeanValidate<${classIdentifierTokens}>".replace(" ", "")) {
            return false
        }
        return true
    }
}
