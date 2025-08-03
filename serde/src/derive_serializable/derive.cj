macro package derive.derive_serializable

import std.ast.*
import std.collection.{ArrayList, HashMap, HashSet}
import derive.meta.*

struct PosKey <: Hashable & Equatable<PosKey> {
    let pos: Position
    init(pos: Position) {
        this.pos = pos
    }

    @OverflowWrapping
    public func hashCode(): Int64 {
        (Int64(pos.fileID) * 63 + Int64(pos.line)) * 63 + Int64(pos.column)
    }
    public operator func ==(rhs: PosKey): Bool {
        pos == rhs.pos
    }
    public operator func !=(rhs: PosKey): Bool {
        pos != rhs.pos
    }
}

extend Position {
    func asKey(): PosKey {
        PosKey(this)
    }
    operator func <(rhs: Position): Bool {
        match (this.compare(rhs)) {
            case LT => true
            case _ => false
        }
    }
    operator func <=(rhs: Position): Bool {
        match (this.compare(rhs)) {
            case LT | EQ => true
            case _ => false
        }
    }
    operator func >(rhs: Position): Bool {
        match (this.compare(rhs)) {
            case GT => true
            case _ => false
        }
    }
    operator func >=(rhs: Position): Bool {
        match (this.compare(rhs)) {
            case GT | EQ => true
            case _ => false
        }
    }
    func compare(rhs: Position): Ordering {
        match (fileID.compare(rhs.fileID)) {
            case LT => Ordering.LT
            case EQ => match (line.compare(rhs.line)) {
                case LT => Ordering.LT
                case EQ => column.compare(rhs.column)
                case GT => Ordering.GT
            }
            case GT => Ordering.GT
        }
    }
    func toString(): String {
        "Position(fileID=${fileID}, line=${line}, column=${column})"
    }
}

// TODO: 编译多个文件时，ATTRS变量(@SerAttr)会不会相互影响？
let ATTRS = ArrayList<(ArrayList<MetaItem>, Tokens)>()

func takeAttrs(firstPos: Position, lastPos: Position): Array<(ArrayList<MetaItem>, Tokens)> {
    var idx = 0
    while (idx < ATTRS.size) {
        let pos = ATTRS[idx][1][0].pos
        if (pos >= firstPos && pos <= lastPos) {
            break
        } else {
            idx++
        }
    }
    if (idx > 0) {
        let offset = idx
        let attr = Array<(ArrayList<MetaItem>, Tokens)>(ATTRS.size - idx) {i => ATTRS[offset + i]}
        ATTRS.clear()
        ATTRS.appendAll(attr)
        return attr
    } else {
        return ATTRS.toArray()
    }
}

public macro DeriveSerializable(input: Tokens): Tokens {
    deriveSerializable(Tokens(), input)
}

public macro DeriveSerializable(attrs: Tokens, input: Tokens): Tokens {
    deriveSerializable(attrs, input)
}

func deriveSerializable(attrs: Tokens, input: Tokens): Tokens {
    let firstToken = if (input.size > 0) {
        input[0]
    } else {
        return input
    }
    let deriveAttr = parseMetaItems(attrs)

    let fieldAttrs = takeAttrs(firstToken.pos, input[input.size - 1].pos)
    let decl = try {
        parseDecl(input)
    } catch (e: Exception) {
        eprintln("\u{001b}[31m@DeriveSerializable: `@DeriveSerializable` must be used with declarations\u{001b}[0m")
        throw e
    }
    let cntr: Container = if (decl is StructDecl) {
        let structDecl = (decl as StructDecl).getOrThrow()
        Container.fromDecl(structDecl, structDecl.body.decls, deriveAttr, fieldAttrs)
    } else if (decl is ClassDecl) {
        let classDecl = (decl as ClassDecl).getOrThrow()
        Container.fromDecl(classDecl, classDecl.body.decls, deriveAttr, fieldAttrs)
    } else if (decl is EnumDecl) {
        // TODO: support Enum
        throw Exception("@DeriveSerializable: Enum are not currently supported")
    } else {
        throw Exception("@DeriveSerializable: Unsupported declaration type")
    }

    let initTokens = cntr.genInit()
    let prefix = if (initTokens.size > 0) {
        let withoutLast = Tokens(Array<Token>(input.size - 1, {idx => input[idx]}))
        quote(
            $withoutLast $initTokens
            $(input[input.size-1])
        )
    } else {
        input
    }

    let tokens = prefix + cntr.genExtendSerializable()
    tokens
}

public macro SerAttr(attrs: Tokens, input: Tokens): Tokens {
    setItem("attr", attrs.toString())
    setItem("input", input.toString())
    if (input.size > 0) {
        let metaItems = parseMetaItems(attrs)
        ATTRS.append((metaItems, input))
    }
    input
}

public macro JsonSerialize(input: Tokens): Tokens {
    JsonSerializable(Tokens(), input)
}

public macro JsonSerialize(attrs: Tokens, input: Tokens): Tokens {
    JsonSerializable(attrs, input)
}

func JsonSerializable(attrs: Tokens, input: Tokens): Tokens {
    if (input.size <= 0) {
        eprintln(input.toString())
        return input
    }

    let deriveAttr = parseMetaItems(attrs)

    let fieldAttrs = ATTRS.toArray()
    let (decl, index) = try {
        parseDeclFragment(input)
    } catch (e: Exception) {
        eprintln("\u{001b}[31m@JsonSerialize: `@JsonSerialize` must be used with declarations\u{001b}[0m")
        throw e
    }

    let classModifiers: Tokens = decl.modifiers.toTokens()
    let classKeyword: Token = decl.keyword
    let classIdentifier = decl.identifier
    var classIdentifierTokens: Tokens
    let classSuperTypes: ArrayList<TypeNode>
    let bodyDecls: ArrayList<Decl>
    let superTypeTokens: Tokens

    try {
        let classGenericTokens = decl.genericParam.parameters
        var genericParamsTokens = Tokens()
        var startFlag = true
        for (param in classGenericTokens) {
            if (!startFlag) {
                genericParamsTokens.append(Token(COMMA))
            }
            genericParamsTokens.append(param)
            startFlag = false
        }
        classIdentifierTokens = quote($classIdentifier<$genericParamsTokens>)
    } catch (e: Exception) {
        classIdentifierTokens = quote($classIdentifier)
    }

    if (decl is StructDecl) {
        let structDecl = (decl as StructDecl).getOrThrow()
        classSuperTypes = structDecl.superTypes
        bodyDecls = structDecl.body.decls
    } else if (decl is ClassDecl) {
        let classDecl = (decl as ClassDecl).getOrThrow()
        classSuperTypes = classDecl.superTypes
        bodyDecls = classDecl.body.decls
    } else if (decl is EnumDecl) {
        // TODO: support Enum
        throw Exception("@JsonSerialize: Enum are not currently supported")
    } else {
        throw Exception("@JsonSerialize: Unsupported declaration type")
    }

    bodyDecls |> parseMembers |> filterOutStaticVariable

    let cntr: Container = Container.fromDecl(decl, bodyDecls, deriveAttr, fieldAttrs)

    superTypeTokens = match {
        case classSuperTypes.size != 0 => quote(<:) + classSuperTypes.toTokens() + quote(
            & JsonDeserializable<$classIdentifierTokens> & JsonSerializable)
        case _ => quote(<: JsonDeserializable<$classIdentifierTokens> & JsonSerializable)
    }

    var genericTokens = Tokens()
    if (let Some(generics) <- cntr.typParams) {
        genericTokens = genericTokens.append(quote(where)).append(
            cntr.getGenericToken(generics, cntr.constraints.getOrDefault {ArrayList<GenericConstraint>()}))
    }

    checkBeforeInit(cntr, bodyDecls)

    let initTokens = cntr.genInit(isExistNoneParamsInitFunc(bodyDecls))
    
    let initTokens2 = cntr.genInit()
    
    let prefix = quote(
        $classModifiers $classKeyword $classIdentifierTokens $superTypeTokens $genericTokens {
        $initTokens
        $initTokens2
        $bodyDecls
    )

    let tokens = prefix + cntr.genJsonSerializable(classSuperTypes, classModifiers)
    if (index < input.size - 1) {
        let (declOtherPart, _) = parseDeclFragment(input, startFrom: index)
        tokens.append(declOtherPart)
    }
    ATTRS.clear()
    tokens
}

func checkBeforeInit(cntr: Container, bodyDecls: ArrayList<Decl>) {
    match (cntr.body) {
        case Fields(fields) => for (field in fields) {
            if (!field.hasInitializer) {
                throw Exception("@JsonSerify: member var must be assigned default value. => ${cntr.identifier}")
            }
            if (field.isPrivateAttr) {
                if (let Some(serPropName) <- field.attr.serPropName) {
                    checkTargetPropAttr(bodyDecls, serPropName)
                } else {
                    throw Exception(
                        "@JsonSerify: The prop attr must be set when private member var is serialized. => ${cntr.identifier}"
                    )
                }

                if (let Some(desPropName) <- field.attr.desPropName) {
                    checkTargetPropAttr(bodyDecls, desPropName)
                } else {
                    throw Exception(
                        "@JsonSerify: The prop attr must be set when private member var is deserialized. => ${cntr.identifier}"
                    )
                }
            }
        }
    }
}

func checkTargetPropAttr(bodyDecls: ArrayList<Decl>, propName: String): Unit {
    for (bodyDecl in bodyDecls) {
        if (let Some(propDecl) <- (bodyDecl as PropDecl)) {
            if (propDecl.modifiers.toTokens().toString().contains("private")) {
                throw Exception("@JsonSerify: The keyword of prop connot be private. => ${propName}")
            }
            return
        }
    }
    throw Exception("@JsonSerify: The prop attr var does not exist. Please check => ${propName}")
}

func isExistNoneParamsInitFunc(bodyDecls: ArrayList<Decl>): Bool {
    for (bodyDecl in bodyDecls) {
        if (let Some(funcDecl) <- (bodyDecl as FuncDecl)) {
            if (isNoneParamsInitFunc(funcDecl)) {
                true
            }
        }
    }
    false
}

func isNoneParamsInitFunc(funcDecl: FuncDecl): Bool {
    if (funcDecl.identifier.toTokens().toString() != "init") {
        false
    }
    if (funcDecl.funcParams.size == 0) {
        true
    }
    for (funcParam in funcDecl.funcParams) {
        if (funcParam.assign.kind != TokenKind.ASSIGN) {
            false
        }
    }
    return true
}

func parseMembers(classBody: ArrayList<Decl>): ArrayList<VarDecl> {
    var members = ArrayList<VarDecl>()
    for (decl in classBody) {
        if (decl is VarDecl) {
            members.append((decl as VarDecl).getOrThrow())
        }
    }
    return members
}

func filterOutStaticVariable(members: ArrayList<VarDecl>): ArrayList<VarDecl> {
    let noneStaticMembers = ArrayList<VarDecl>()
    for (member in members) {
        if (!checkFieldIsStatic(member)) {
            noneStaticMembers.append(member)
        }
    }
    return noneStaticMembers
}

func checkFieldIsStatic(valDecl: VarDecl): Bool {
    for (modifier in valDecl.modifiers.toTokens()) {
        if (modifier.kind == TokenKind.STATIC) {
            return true
        }
    }
    return false
}
