package derive.meta

import std.collection.ArrayList
import std.convert.Parsable
import std.ast.*

public enum Lit <: ToString & Equatable<Lit> {
    | IntLit(Int64)
    | FloatLit(Float64)
    | RuneLit(Rune)
    | StrLit(String)
    | BoolLit(Bool)

    public func toString(): String {
        match (this) {
            case IntLit(val) => "IntLit(${val})"
            case FloatLit(val) => "FloatLit(${val})"
            case RuneLit(val) => "RuneLit(r'${val}')"
            case StrLit(val) => "StrLit(\"${val}\")"
            case BoolLit(val) => "BoolLit(${val})"
        }
    }
    public operator func ==(rhs: Lit): Bool {
        match ((this, rhs)) {
            case (IntLit(l), IntLit(r)) where l == r => true
            case (FloatLit(l), FloatLit(r)) where l == r => true
            case (RuneLit(l), RuneLit(r)) where l == r => true
            case (StrLit(l), StrLit(r)) where l == r => true
            case (BoolLit(l), BoolLit(r)) where l == r => true
            case _ => false
        }
    }
    public operator func !=(rhs: Lit): Bool {
        match ((this, rhs)) {
            case (IntLit(l), IntLit(r)) where l == r => false
            case (FloatLit(l), FloatLit(r)) where l == r => false
            case (RuneLit(l), RuneLit(r)) where l == r => false
            case (StrLit(l), StrLit(r)) where l == r => false
            case (BoolLit(l), BoolLit(r)) where l == r => false
            case _ => true
        }
    }
}

public enum MetaItem <: Equatable<MetaItem> & ToString {
    | Word(String)
    | Literal(Lit)
    | NameValue(String, Lit)
    | List(String, ArrayList<MetaItem>)

    public operator func ==(rhs: MetaItem): Bool {
        match ((this, rhs)) {
            case (Word(l), Word(r)) where l == r => true
            case (Literal(l), Literal(r)) where l == r => true
            case (NameValue(nl, l), NameValue(nr, r)) where nl == nr && l == r => true
            case (List(nl, l), List(nr, r)) where nl == nr && l == r => true
            case _ => false
        }
    }
    public operator func !=(rhs: MetaItem): Bool {
        match ((this, rhs)) {
            case (Word(l), Word(r)) where l == r => false
            case (Literal(l), Literal(r)) where l == r => false
            case (NameValue(nl, l), NameValue(nr, r)) where nl == nr && l == r => false
            case (List(nl, l), List(nr, r)) where nl == nr && l == r => false
            case _ => true
        }
    }

    public func toString(): String {
        match (this) {
            case Word(val) => "Word(${val})"
            case Literal(lit) => "Literal(${lit})"
            case NameValue(name, lit) => "NameValue(${name}, ${lit})"
            case List(name, list) => "List(${name}, ${list})"
        }
    }
}

func parseLiteral(token: Token): ?Lit {
    match (token.kind) {
        case INTEGER_LITERAL =>
            let lit = 
                Int64.tryParse(token.value).getOrThrow {throw Exception("`Int64.tryParse(\"${token.value}\")` FAIL")}
            IntLit(lit)
        case FLOAT_LITERAL =>
            let lit = 
                Float64.tryParse(token.value).getOrThrow {throw Exception("`Float64.tryParse(\"${token.value}\")` FAIL")}
            FloatLit(lit)
        case RUNE_LITERAL =>
            let runes = token.value.toRuneArray()
            let lit = if (runes.size == 1) {
                runes[0]
            } else {
                throw Exception("RUNE_LITERAL: runes.size must be equal to 1, got ${runes.size}.")
            }
            RuneLit(lit)
        case STRING_LITERAL | MULTILINE_RAW_STRING =>
            let lit = token.value
            StrLit(lit)
        case BOOL_LITERAL =>
            let lit = 
                Bool.tryParse(token.value).getOrThrow {throw Exception("`Bool.tryParse(\"${token.value}\")` FAIL")}
            BoolLit(lit)
        case _ => None
    }
}

public func parseMetaItems(tokens: Tokens): ArrayList<MetaItem> {
    var list = ArrayList<MetaItem>()
    let stack = ArrayList([list])

    let size = tokens.size
    var idx = 0
    while (idx < size) {
        let token = tokens[idx]
        match (parseLiteral(token)) {
            case Some(lit) =>
                list.append(Literal(lit))
                idx++
                continue
            case None => ()
        }
        match (token.kind) {
            case COMMA | NL => ()
            case RPAREN =>
                if (stack.size <= 1) {
                    throw Exception("Error: unbalanced RPAREN")
                }
                stack.remove(stack.size - 1)
                list = stack[stack.size - 1]
            case IDENTIFIER where idx + 1 < size =>
                let nextToken = tokens[idx + 1]
                match (nextToken.kind) {
                    case ASSIGN =>
                        let lit: ?Lit = if (idx + 2 < size) {
                            parseLiteral(tokens[idx + 2])
                        } else {
                            None
                        }
                        match (lit) {
                            case Some(val) =>
                                list.append(NameValue(token.value, val))
                                idx += 2
                            case None => throw Exception("expect an Lit token after ASSIGN token")
                        }
                    case LPAREN =>
                        let newList = ArrayList<MetaItem>()
                        list.append(List(token.value, newList))
                        stack.append(newList)
                        list = newList
                        idx++

                    case _ => list.append(Word(token.value))
                }
            case IDENTIFIER => list.append(Word(token.value))
            case _ => throw Exception("expect COMMA|IDENTIFIER token, got ${token.kind} token")
        }

        idx++
    }

    if (stack.size != 1) {
        throw Exception("Error: unbalanced RPAREN")
    }

    stack[0]
}
