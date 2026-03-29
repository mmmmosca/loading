module interpreter;

import lexer;
import parser;
import std;
import std.file;
import std.string;
import std.math : pow;

enum ValueType {
    Number,
    String,
    Bool,
    Function,
    Object,
    List,
}

struct Value {
    ValueType type;
    double num;
    string str;
    bool boolean;
    FunctionValue func;
    ObjectValue obj;
    Value[] list;
}

enum ControlSignal {
    None,
    Break,
    Continue,
    Return,
}

ControlSignal controlSignal = ControlSignal.None;
int loopDepth = 0;
int functionDepth = 0;
Value returnValue;

class FunctionValue {
    string name;
    parser.Param[] parameters;
    parser.Node* body;
    Value[string][] env;
    bool[string][] mutEnv;
}

class ObjectValue {
    Value[string] fields;
    bool[string] mutFields;
}

Value makeNumber(double v) {
    Value outN;
    outN.type = ValueType.Number;
    outN.num = v;
    outN.str = "";
    outN.boolean = false;
    outN.func = null;
    outN.obj = null;
    outN.list = [];
    return outN;
}

Value makeString(string s) {
    Value outS;
    outS.type = ValueType.String;
    outS.num = 0;
    outS.str = s;
    outS.boolean = false;
    outS.func = null;
    outS.obj = null;
    outS.list = [];
    return outS;
}

Value makeBool(bool b) {
    Value outB;
    outB.type = ValueType.Bool;
    outB.num = 0;
    outB.str = "";
    outB.boolean = b;
    outB.func = null;
    outB.obj = null;
    outB.list = [];
    return outB;
}

Value makeFunctionValue(FunctionValue f) {
    Value outV;
    outV.type = ValueType.Function;
    outV.num = 0;
    outV.str = "";
    outV.boolean = false;
    outV.func = f;
    outV.obj = null;
    outV.list = [];
    return outV;
}

Value makeObjectValue(ObjectValue o) {
    Value outO;
    outO.type = ValueType.Object;
    outO.num = 0;
    outO.str = "";
    outO.boolean = false;
    outO.func = null;
    outO.obj = o;
    outO.list = [];
    return outO;
}

Value makeListValue(Value[] items) {
    Value outL;
    outL.type = ValueType.List;
    outL.num = 0;
    outL.str = "";
    outL.boolean = false;
    outL.func = null;
    outL.obj = null;
    outL.list = items;
    return outL;
}

Value copyValue(Value v) {
    if(v.type == ValueType.Object) {
        auto newObj = new ObjectValue();
        newObj.fields = (Value[string]).init;
        newObj.mutFields = (bool[string]).init;
        foreach(k, m; v.obj.mutFields) {
            newObj.mutFields[k] = m;
        }
        foreach(k, val; v.obj.fields) {
            if(val.type == ValueType.Function && val.func !is null) {
                auto nf = new FunctionValue();
                nf.name = val.func.name;
                nf.parameters = val.func.parameters;
                nf.body = val.func.body;
                nf.env = copyScopes(val.func.env);
                nf.mutEnv = copyMutScopes(val.func.mutEnv);
                if(nf.env.length > 0) {
                    nf.env[$-1] = newObj.fields;
                }
                if(nf.mutEnv.length > 0) {
                    nf.mutEnv[$-1] = newObj.mutFields;
                }
                newObj.fields[k] = makeFunctionValue(nf);
            } else {
                newObj.fields[k] = copyValue(val);
            }
        }
        return makeObjectValue(newObj);
    }
    if(v.type == ValueType.List) {
        Value[] items;
        foreach(it; v.list) {
            items ~= copyValue(it);
        }
        return makeListValue(items);
    }
    return v;
}

string valueToString(Value v) {
    if(v.type == ValueType.String) return v.str;
    if(v.type == ValueType.Bool) return v.boolean ? "true" : "false";
    if(v.type == ValueType.Function) {
        if(v.func is null || v.func.name.length == 0) return "<fun>";
        return "<fun " ~ v.func.name ~ ">";
    }
    if(v.type == ValueType.Object) {
        return "<object>";
    }
    if(v.type == ValueType.List) {
        string outList = "[";
        foreach(idx, item; v.list) {
            if(idx > 0) outList ~= ", ";
            outList ~= valueToString(item);
        }
        outList ~= "]";
        return outList;
    }
    return to!string(v.num);
}

string interpolateString(string s) {
    string outString;
    size_t i = 0;
    while(i < s.length) {
        if(s[i] == '\\' && i + 1 < s.length && (s[i + 1] == '[' || s[i + 1] == ']')) {
            outString ~= s[i + 1];
            i += 2;
            continue;
        }
        if(s[i] == '[') {
            size_t start = i + 1;
            size_t j = start;
            int depth = 1;
            bool inStr = false;
            while(j < s.length) {
                auto c = s[j];
                if(inStr) {
                    if(c == '\\' && j + 1 < s.length) {
                        j += 2;
                        continue;
                    }
                    if(c == '"') {
                        inStr = false;
                    }
                    j++;
                    continue;
                }
                if(c == '"') {
                    inStr = true;
                    j++;
                    continue;
                }
                if(c == '[') {
                    depth++;
                } else if(c == ']') {
                    depth--;
                    if(depth == 0) break;
                }
                j++;
            }
            if(depth != 0) {
                throw new Exception("Unclosed '[' in string interpolation");
            }
            auto exprText = s[start .. j];
            auto exprTokens = lexer.tokenize(exprText);
            auto exprNode = parser.parseInlineExpression(exprTokens);
            auto v = eval(exprNode);
            outString ~= valueToString(v);
            i = j + 1;
            continue;
        }
        outString ~= s[i];
        i++;
    }
    return outString;
}

Value[string][] scopes;
bool[string][] mutScopes;

void pushScopeWith(Value[string] s) {
    scopes ~= s;
    mutScopes ~= (bool[string]).init;
}

Value[string][] copyScopes(Value[string][] src) {
    return src.dup;
}

bool[string][] copyMutScopes(bool[string][] src) {
    return src.dup;
}

Value* tryLookupPtr(string name) {
    for (size_t i = scopes.length; i-- > 0; ) {
        if (auto v = name in scopes[i]) {
            return v;
        }
    }
    return null;
}

bool isMutableVar(string name) {
    for (size_t i = mutScopes.length; i-- > 0; ) {
        if (auto p = name in mutScopes[i]) {
            return *p;
        }
    }
    return false;
}

void initScopes() {
    scopes.length = 0;
    scopes ~= (Value[string]).init;
    mutScopes.length = 0;
    mutScopes ~= (bool[string]).init;
    controlSignal = ControlSignal.None;
    loopDepth = 0;
    functionDepth = 0;
    returnValue = makeNumber(0);
}

void pushScope() {
    scopes ~= (Value[string]).init;
    mutScopes ~= (bool[string]).init;
}

void popScope() {
    if(scopes.length == 0)
        throw new Exception("Scope underflow");
    scopes.length--;
    mutScopes.length--;
}

void pushScopeWith(Value[string] s, bool[string] mutScope) {
    scopes ~= s;
    mutScopes ~= mutScope;
}

Value lookup(string name) {
    for (size_t i = scopes.length; i-- > 0; ) {
        if (auto v = name in scopes[i]) {
            return *v;
        }
    }
    throw new Exception("Undefined variable: " ~ name);
}

Value assign(string name, Value v, bool isMut, bool isShadow) {
    auto stored = copyValue(v);
    if(isShadow) {
        if (auto p = name in scopes[$-1]) {
            if (auto m = name in mutScopes[$-1]) {
                if(*m) {
                    if(isMut) {
                        stderr.writeln("warning: re-declaring mutable variable: " ~ name);
                    }
                    scopes[$-1][name] = stored;
                    return stored;
                }
                throw new Exception("Cannot assign to immutable variable: " ~ name);
            }
            throw new Exception("Cannot assign to immutable variable: " ~ name);
        }
        scopes[$-1][name] = stored;
        mutScopes[$-1][name] = isMut;
        return stored;
    }
    for (size_t i = scopes.length; i-- > 0; ) {
        if (auto p = name in scopes[i]) {
            if (auto m = name in mutScopes[i]) {
                if(*m) {
                    if(isMut && i == cast(long) scopes.length - 1) {
                        stderr.writeln("warning: re-declaring mutable variable: " ~ name);
                    }
                    scopes[i][name] = stored;
                    return stored;
                }
                throw new Exception("Cannot assign to immutable variable: " ~ name);
            }
            throw new Exception("Cannot assign to immutable variable: " ~ name);
        }
    }

    scopes[$-1][name] = stored;
    mutScopes[$-1][name] = isMut;
    return stored;
}

long toIndex(Value v) {
    if(v.type != ValueType.Number) {
        throw new Exception("Index must be a number");
    }
    if(v.num != cast(long)v.num) {
        throw new Exception("Index must be an integer");
    }
    return cast(long)v.num;
}

Value eval(Node* n) {
    switch (n.type) {
        case parser.NodeType.Number:
            return makeNumber(n.number.value);
        case parser.NodeType.String:
            return makeString(interpolateString(n.str.value));
        case parser.NodeType.Boolean:
            return makeBool(n.boolean.value);
        case parser.NodeType.Parenthesis:
            return eval(n.parenthesis.expr);
        case parser.NodeType.Block:
            pushScope();
            scope(exit) popScope();
            Value last;
            foreach(item; n.block.items) {
                last = eval(item);
                if(controlSignal != ControlSignal.None) {
                    break;
                }
            }
            return last;
        case parser.NodeType.Object:
            if(n.objectLit.block.type != parser.NodeType.Block) {
                throw new Exception("Object literal requires a block");
            }
            auto obj = new ObjectValue();
            obj.fields = (Value[string]).init;
            obj.mutFields = (bool[string]).init;
            pushScopeWith(obj.fields, obj.mutFields);
            Value lastObj;
            foreach(item; n.objectLit.block.block.items) {
                lastObj = eval(item);
                if(controlSignal != ControlSignal.None) {
                    break;
                }
            }
            obj.fields = scopes[$-1];
            obj.mutFields = mutScopes[$-1];
            popScope();
            if(controlSignal != ControlSignal.None) {
                controlSignal = ControlSignal.None;
                throw new Exception("Control statement not allowed in object literal");
            }
            return makeObjectValue(obj);
        case parser.NodeType.List:
            Value[] items;
            foreach(it; n.list.items) {
                items ~= eval(it);
            }
            return makeListValue(items);
        case parser.NodeType.BinOp:
            auto lhs = eval(n.binop.lhs);
            auto rhs = eval(n.binop.rhs);
            if(n.binop.op == lexer.TokenType.PLUS) {
                if(lhs.type == ValueType.String && rhs.type == ValueType.String) {
                    return makeString(lhs.str ~ rhs.str);
                }
                if(lhs.type == ValueType.String || rhs.type == ValueType.String) {
                    return makeString(valueToString(lhs) ~ valueToString(rhs));
                }
            }
            if(lhs.type != ValueType.Number || rhs.type != ValueType.Number) {
                throw new Exception("Binary operations require numbers");
            }
            switch(n.binop.op) {
                case lexer.TokenType.PLUS: return makeNumber(lhs.num + rhs.num);
                case lexer.TokenType.MINUS: return makeNumber(lhs.num - rhs.num);
                case lexer.TokenType.STAR: return makeNumber(lhs.num * rhs.num);
                case lexer.TokenType.FSLASH: return makeNumber(lhs.num / rhs.num);
                case lexer.TokenType.POWER: return makeNumber(pow(lhs.num, rhs.num));
                default: throw new Exception("Invalid operation");
            }
        case parser.NodeType.Compare:
            auto cl = eval(n.compare.lhs);
            auto cr = eval(n.compare.rhs);
            if(cl.type == ValueType.Number && cr.type == ValueType.Number) {
                switch(n.compare.op) {
                    case lexer.TokenType.GT: return makeBool(cl.num > cr.num);
                    case lexer.TokenType.GTE: return makeBool(cl.num >= cr.num);
                    case lexer.TokenType.LT: return makeBool(cl.num < cr.num);
                    case lexer.TokenType.LTE: return makeBool(cl.num <= cr.num);
                    case lexer.TokenType.EQ: return makeBool(cl.num == cr.num);
                    case lexer.TokenType.NEQ: return makeBool(cl.num != cr.num);
                    default: throw new Exception("Invalid comparison");
                }
            }
            if(cl.type == ValueType.String && cr.type == ValueType.String) {
                switch(n.compare.op) {
                    case lexer.TokenType.EQ: return makeBool(cl.str == cr.str);
                    case lexer.TokenType.NEQ: return makeBool(cl.str != cr.str);
                    default: throw new Exception("Only == and != supported for strings");
                }
            }
            if(cl.type == ValueType.Bool && cr.type == ValueType.Bool) {
                switch(n.compare.op) {
                    case lexer.TokenType.EQ: return makeBool(cl.boolean == cr.boolean);
                    case lexer.TokenType.NEQ: return makeBool(cl.boolean != cr.boolean);
                    default: throw new Exception("Only == and != supported for booleans");
                }
            }
            throw new Exception("Comparisons require matching types");
        case parser.NodeType.Ternary:
            auto cond = eval(n.ternary.condition);
            if (cond.type != ValueType.Bool) {
                throw new Exception("Ternary condition must be boolean");
            }
            auto thenExpr = n.ternary.thenExpr;
            auto elseExpr = n.ternary.elseExpr;
            if(cond.boolean) {
                return eval(thenExpr);
            } else {
                return eval(elseExpr);
            }
        case parser.NodeType.If:
            auto cond = eval(n.ifstmt.condition);
            if (cond.type != ValueType.Bool) {
                throw new Exception("If statement condition must be boolean");
            }
            auto thenExpr = n.ifstmt.thenExpr;
            auto elseExpr = n.ifstmt.elseExpr;
            if(cond.boolean) {
                return eval(thenExpr);
            } else {
                if(elseExpr is null) {
                    return makeNumber(0);
                }
                return eval(elseExpr);
            }
        case parser.NodeType.While:
            auto block = n.whileLoop.block;
            Value last = makeNumber(0);
            loopDepth++;
            scope(exit) loopDepth--;
            while(true) {
                auto cond = eval(n.whileLoop.condition);
                if(cond.type != ValueType.Bool) {
                    throw new Exception("While loop condition must be boolean");
                }
                if(!cond.boolean) {
                    break;
                }
                last = eval(block);
                if(controlSignal == ControlSignal.Continue) {
                    controlSignal = ControlSignal.None;
                    continue;
                }
                if(controlSignal == ControlSignal.Break) {
                    controlSignal = ControlSignal.None;
                    break;
                }
                if(controlSignal == ControlSignal.Return) {
                    break;
                }
            }
            return last;
        case parser.NodeType.UnOp:
            auto v = eval(n.unop.rhs);
            if(n.unop.op == lexer.TokenType.MINUS) {
                if(v.type != ValueType.Number) {
                    throw new Exception("Unary '-' requires a number");
                }
                return makeNumber(-v.num);
            }
            if (n.unop.op == lexer.TokenType.NOT) {
                if (v.type != ValueType.Bool) {
                    throw new Exception("Unary 'not' requires a boolean");
                }
                return makeBool(!v.boolean);
            }
            throw new Exception("Unknown unary operator");
        case parser.NodeType.BoolOp:
            auto bl = eval(n.boolop.lhs);
            auto br = eval(n.boolop.rhs);
            if(bl.type != ValueType.Bool || br.type != ValueType.Bool) {
                throw new Exception("Boolean operations require booleans");
            }
            switch(n.boolop.op) {
                case lexer.TokenType.AND: return makeBool(bl.boolean && br.boolean);
                case lexer.TokenType.OR: return makeBool(bl.boolean || br.boolean);
                default: throw new Exception("Invalid boolean operation");
            }
        case parser.NodeType.Assign:
            auto id = n.assign.id;
            auto v = eval(n.assign.expr);
            return assign(id, v, n.assign.isMut, n.assign.isShadow);
        case parser.NodeType.AssignMember:
            auto objVal = eval(n.assignMember.object);
            if(objVal.type != ValueType.Object || objVal.obj is null) {
                throw new Exception("Left side is not an object");
            }
            if(auto pm = n.assignMember.name in objVal.obj.mutFields) {
                if(!*pm) {
                    throw new Exception("Cannot assign to immutable member: " ~ n.assignMember.name);
                }
            } else {
                throw new Exception("Cannot assign to immutable member: " ~ n.assignMember.name);
            }
            auto mv = copyValue(eval(n.assignMember.expr));
            objVal.obj.fields[n.assignMember.name] = mv;
            return mv;
        case parser.NodeType.AssignIndex:
            auto target = eval(n.assignIndex.object);
            auto idxVal = eval(n.assignIndex.index);
            auto idx = toIndex(idxVal);
            auto rhsVal = copyValue(eval(n.assignIndex.expr));
            if(target.type == ValueType.List) {
                if(n.assignIndex.object.type == parser.NodeType.Variable) {
                    if(!isMutableVar(n.assignIndex.object.variable.id)) {
                        throw new Exception("Cannot assign to immutable variable: " ~ n.assignIndex.object.variable.id);
                    }
                } else if(n.assignIndex.object.type == parser.NodeType.Member) {
                    auto baseObj = eval(n.assignIndex.object.member.object);
                    if(baseObj.type != ValueType.Object || baseObj.obj is null) {
                        throw new Exception("Left side is not an object");
                    }
                    if(auto pm = n.assignIndex.object.member.name in baseObj.obj.mutFields) {
                        if(!*pm) {
                            throw new Exception(
                                "Cannot assign to immutable member: " 
                                ~ n.assignIndex.object.member.name
                            );
                        }
                    } else {
                        throw new Exception("Cannot assign to immutable member: " ~ n.assignIndex.object.member.name);
                    }
                }
                if(idx < 0 || idx >= cast(long)target.list.length) {
                    throw new Exception("Index out of range");
                }
                target.list[idx] = rhsVal;
                return rhsVal;
            }
            if(target.type == ValueType.String) {
                throw new Exception("Strings are immutable");
            }
            throw new Exception("Index assignment on non-list");
        case parser.NodeType.Variable:
            return lookup(n.variable.id);
        case parser.NodeType.Member:
            auto mobj = eval(n.member.object);
            if(mobj.type != ValueType.Object || mobj.obj is null) {
                throw new Exception("Member access on non-object");
            }
            if(auto pv = n.member.name in mobj.obj.fields) {
                return *pv;
            }
            throw new Exception("Unknown member: " ~ n.member.name);
        case parser.NodeType.Index:
            auto objv = eval(n.index.object);
            auto idxV = eval(n.index.index);
            auto i = toIndex(idxV);
            if(objv.type == ValueType.List) {
                if(i < 0 || i >= cast(long)objv.list.length) {
                    throw new Exception("Index out of range");
                }
                return objv.list[i];
            }
            if(objv.type == ValueType.String) {
                if(i < 0 || i >= cast(long)objv.str.length) {
                    throw new Exception("Index out of range");
                }
                return makeString(objv.str[i .. i+1]);
            }
            throw new Exception("Index access on non-list");
        case parser.NodeType.Print:
            auto v = eval(n.print.expr);
            auto outS = valueToString(v);
            if(n.print.nobrk) {
                write(outS);
            } else {
                writeln(outS);
            }
            return v;
        case parser.NodeType.Input:
            auto prompt = eval(n.input.prompt);
            if(prompt.type != ValueType.String) {
                throw new Exception("Input prompt must be a string");
            }
            write(prompt.str);
            auto line = readln();
            if(line is null) {
                return makeString("");
            }
            return makeString(line.strip());
        case parser.NodeType.Function:
            auto func = new FunctionValue();
            func.name = n.fun.id;
            func.parameters = n.fun.parameters;
            func.body = n.fun.expr;
            auto funcVal = makeFunctionValue(func);
            if(func.name.length > 0) {
                scopes[$-1][func.name] = funcVal;
                mutScopes[$-1][func.name] = false;
            }
            func.env = copyScopes(scopes);
            func.mutEnv = copyMutScopes(mutScopes);
            return funcVal;
        case parser.NodeType.Call:
            Value calleeVal;
            Value recvObj;
            bool hasReceiver = false;
            if(n.call.callee.type == parser.NodeType.Member) {
                recvObj = eval(n.call.callee.member.object);
                if(recvObj.type != ValueType.Object || recvObj.obj is null) {
                    throw new Exception("Member access on non-object");
                }
                if(auto pv = n.call.callee.member.name in recvObj.obj.fields) {
                    calleeVal = *pv;
                } else {
                    throw new Exception("Unknown member: " ~ n.call.callee.member.name);
                }
                hasReceiver = true;
            } else {
                calleeVal = eval(n.call.callee);
            }

            if(calleeVal.type != ValueType.Function || calleeVal.func is null) {
                throw new Exception("Call target is not a function");
            }
            auto target = calleeVal.func;
            if(n.call.args.length > target.parameters.length) {
                throw new Exception(
                    "Function '" 
                    ~ target.name
                    ~ "' expects " 
                    ~ to!string(target.parameters.length) 
                    ~ " arguments"
                );
            }
            Value[] args;
            foreach(arg; n.call.args) {
                args ~= eval(arg);
            }

            auto savedScopes = scopes;
            auto savedMutScopes = mutScopes;
            auto savedControl = controlSignal;
            auto savedLoopDepth = loopDepth;
            auto savedFunctionDepth = functionDepth;
            auto savedReturnValue = returnValue;
            scope(exit) {
                scopes = savedScopes;
                mutScopes = savedMutScopes;
                controlSignal = savedControl;
                loopDepth = savedLoopDepth;
                functionDepth = savedFunctionDepth;
                returnValue = savedReturnValue;
            }

            auto baseScopes = copyScopes(target.env);
            auto baseMutScopes = copyMutScopes(target.mutEnv);
            if(hasReceiver) {
                if(baseScopes.length == 0) {
                    baseScopes ~= recvObj.obj.fields;
                } else {
                    baseScopes[$-1] = recvObj.obj.fields;
                }
                if(baseMutScopes.length == 0) {
                    baseMutScopes ~= recvObj.obj.mutFields;
                } else {
                    baseMutScopes[$-1] = recvObj.obj.mutFields;
                }
            }
            scopes = baseScopes;
            mutScopes = baseMutScopes;
            controlSignal = ControlSignal.None;
            loopDepth = 0;
            functionDepth++;
            pushScope();

            foreach(idx, param; target.parameters) {
                if(idx < args.length) {
                    scopes[$-1][param.name] = args[idx];
                } else {
                    if(param.defaultExpr is null) {
                        throw new Exception("Missing argument for parameter '" ~ param.name ~ "'");
                    }
                    scopes[$-1][param.name] = eval(param.defaultExpr);
                }
                mutScopes[$-1][param.name] = param.isMut;
            }

            auto result = eval(target.body);
            Value rv = result;
            if(controlSignal == ControlSignal.Return) {
                rv = returnValue;
            } else if(controlSignal == ControlSignal.Break || controlSignal == ControlSignal.Continue) {
                throw new Exception("break/continue used outside of a loop");
            }

            return rv;
        case parser.NodeType.Return:
            if(functionDepth == 0) {
                throw new Exception("return used outside of a function");
            }
            
            if(n.returnstmt.expr is null) {
                returnValue = makeNumber(0);
            } else {
                returnValue = eval(n.returnstmt.expr);
            }
            controlSignal = ControlSignal.Return;
            return returnValue;
        case parser.NodeType.Break:
            if(loopDepth == 0) {
                throw new Exception("break used outside of a loop");
            }
            controlSignal = ControlSignal.Break;
            return makeNumber(0);
        case parser.NodeType.Continue:
            if(loopDepth == 0) {
                throw new Exception("continue used outside of a loop");
            }
            controlSignal = ControlSignal.Continue;
            return makeNumber(0);
        default: throw new Exception("Invalid token was found");
    }
}

void main(string[] args) {
    initScopes();
    auto source = readText(args[1]);
    auto tokens = lexer.tokenize(source);
    auto ast = parser.parse(tokens);
    eval(ast);
}
