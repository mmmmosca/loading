module parser;

import lexer;
import std;

enum NodeType {
    Number,
    String,
    Boolean,
    BinOp,
    UnOp,
    BoolOp,
    Compare,
    Ternary,
    Parenthesis,
    Block,
    Variable,
    Assign,
    Print,
    Input,
    If,
    While,
    Break,
    Continue,
    Function,
    Call,
    Return,
    Member,
    AssignMember,
    Object,
    List,
    Index,
    AssignIndex,
}

struct Number { double value; }
struct String { string value; }
struct Boolean { bool value; }
struct BinOp { lexer.TokenType op; Node* lhs; Node* rhs; }
struct UnOp { lexer.TokenType op; Node* rhs; }
struct BoolOp { lexer.TokenType op; Node* lhs; Node* rhs; }
struct Compare { lexer.TokenType op; Node* lhs; Node* rhs; }
struct Ternary { lexer.TokenType op; Node* condition; Node* thenExpr; Node* elseExpr; }
struct Parenthesis { Node* expr; }
struct Block { lexer.TokenType op; Node*[] items; }
struct Variable { string id; }
struct Assign { string id; Node* expr; bool isMut; bool isShadow; }
struct Print { Node* expr; bool nobrk; }
struct Input { Node* prompt; }
struct If { lexer.TokenType op; Node* condition; Node* thenExpr; Node* elseExpr; }
struct While { lexer.TokenType op; Node* condition; Node* block; }
struct Break { lexer.TokenType op; }
struct Continue { lexer.TokenType op; }
struct Param { string name; Node* defaultExpr; bool isMut; }
struct Function { lexer.TokenType op; string id; Param[] parameters; Node* expr; }
struct Call { lexer.TokenType op; Node* callee; Node*[] args; }
struct Return { Node* expr; }
struct Member { Node* object; string name; }
struct AssignMember { Node* object; string name; Node* expr; }
struct Object { Node* block; }
struct List { Node*[] items; }
struct Index { Node* object; Node* index; }
struct AssignIndex { Node* object; Node* index; Node* expr; }

struct Node {
    NodeType type;
    lexer.Token token;
    union {
        Number number;
        String str;
        Boolean boolean;
        BinOp binop;
        UnOp unop;
        BoolOp boolop;
        Compare compare;
        Ternary ternary;
        Parenthesis parenthesis;
        Block block;
        Variable variable;
        Assign assign;
        Print print;
        Input input;
        If ifstmt;
        While whileLoop;
        Break breakstmt;
        Continue continuestmt;
        Function fun;
        Call call;
        Return returnstmt;
        Member member;
        AssignMember assignMember;
        Object objectLit;
        List list;
        Index index;
        AssignIndex assignIndex;
    }
}

Node* parseTerm(lexer.Token[] tokens, ref size_t i);
Node* parsePower(lexer.Token[] tokens, ref size_t i);
Node* parseUnary(lexer.Token[] tokens, ref size_t i);
Node* parseExpression(lexer.Token[] tokens, ref size_t i);
Node* parseFactor(lexer.Token[] tokens, ref size_t i);
Node* parseStatement(lexer.Token[] tokens, ref size_t i);
Node* parseIfStmt(lexer.Token[] tokens, ref size_t i);
Node* parseWhileLoop(lexer.Token[] tokens, ref size_t i);
Node* parseBoolExpr(lexer.Token[] tokens, ref size_t i);
Node* parseFunction(lexer.Token[] tokens, ref size_t i);
Node* parseInlineExpression(lexer.Token[] tokens);


Node* makeNumber(lexer.Token tok) {
    Node* node = new Node;
    node.type = NodeType.Number;
    node.token = tok;
    node.number = Number(tok.num);
    return node;
}

Node* makeString(lexer.Token tok) {
    Node* node = new Node;
    node.type = NodeType.String;
    node.token = tok;
    node.str = String(tok.str);
    return node;
}

Node* makeBoolean(lexer.Token tok) {
    Node* node = new Node;
    node.type = NodeType.Boolean;
    node.token = tok;
    node.boolean = Boolean(tok.boolean);
    return node;
}

Node* makeBinOp(lexer.Token opTok, Node* lhs, Node* rhs) {
    Node* node = new Node;
    node.type = NodeType.BinOp;
    node.token = opTok;
    node.binop = BinOp(opTok.type, lhs, rhs);
    return node;
}

Node* makeUnOp(lexer.Token opTok, Node* rhs) {
    Node* node = new Node;
    node.type = NodeType.UnOp;
    node.token = opTok;
    node.unop = UnOp(opTok.type, rhs);
    return node;
}

Node* makeBoolOp(lexer.Token opTok, Node* lhs, Node* rhs) {
    Node* node = new Node;
    node.type = NodeType.BoolOp;
    node.token = opTok;
    node.boolop = BoolOp(opTok.type, lhs, rhs);
    return node;
}

Node* makeCompare(lexer.Token opTok, Node* lhs, Node* rhs) {
    Node* node = new Node;
    node.type = NodeType.Compare;
    node.token = opTok;
    node.compare = Compare(opTok.type, lhs, rhs);
    return node;
}

Node* makeTernary(lexer.Token opTok, Node* condition, Node* thenExpr, Node* elseExpr) {
    Node* node = new Node;
    node.type = NodeType.Ternary;
    node.token = opTok;
    node.ternary = Ternary(opTok.type, condition, thenExpr, elseExpr);
    return node;
}

Node* makeParenthesis(lexer.Token tok, Node* expr) {
    Node* node = new Node;
    node.type = NodeType.Parenthesis;
    node.token = tok;
    node.parenthesis = Parenthesis(expr);
    return node;
}

Node* makeBlock(lexer.Token tok, Node*[] items) {
    Node* node = new Node;
    node.type = NodeType.Block;
    node.token = tok;
    node.block = Block(tok.type, items);
    return node;
}

Node* makeVariable(lexer.Token tok, string id) {
    Node* node = new Node;
    node.type = NodeType.Variable;
    node.token = tok;
    node.variable = Variable(id);
    return node;
}

Node* makeAssign(lexer.Token tok, string id, Node* expr, bool isMut, bool isShadow) {
    Node* node = new Node;
    node.type = NodeType.Assign;
    node.token = tok;
    node.assign = Assign(id, expr, isMut, isShadow);
    return node;
}

Node* makePrint(lexer.Token tok, Node* expr, bool nobrk) {
    Node* node = new Node;
    node.type = NodeType.Print;
    node.token = tok;
    node.print = Print(expr, nobrk);
    return node;
}

Node* makeInput(lexer.Token tok, Node* prompt) {
    Node* node = new Node;
    node.type = NodeType.Input;
    node.token = tok;
    node.input = Input(prompt);
    return node;
}

Node* makeIf(lexer.Token tok, Node* condition, Node* thenBlock, Node* elseBlock) {
    Node* node = new Node;
    node.type = NodeType.If;
    node.token = tok;
    node.ifstmt = If(tok.type, condition, thenBlock, elseBlock);
    return node;
}

Node* makeWhile(lexer.Token tok, Node* condition, Node* block) {
    Node* node = new Node;
    node.type = NodeType.While;
    node.token = tok;
    node.whileLoop = While(tok.type, condition, block);
    return node;
}

Node* makeBreak(lexer.Token tok) {
    Node* node = new Node;
    node.type = NodeType.Break;
    node.token = tok;
    node.breakstmt = Break(tok.type);
    return node;
}

Node* makeContinue(lexer.Token tok) {
    Node* node = new Node;
    node.type = NodeType.Continue;
    node.token = tok;
    node.continuestmt = Continue(tok.type);
    return node;
}

Node* makeFunction(lexer.Token tok, string id, Param[] parameters, Node* expr) {
    Node* node = new Node;
    node.type = NodeType.Function;
    node.token = tok;
    node.fun = Function(tok.type, id, parameters, expr);
    return node;
}

Node* makeCall(lexer.Token tok, Node* callee, Node*[] args) {
    Node* node = new Node;
    node.type = NodeType.Call;
    node.token = tok;
    node.call = Call(tok.type, callee, args);
    return node;
}

Node* makeReturn(lexer.Token tok, Node* expr) {
    Node* node = new Node;
    node.type = NodeType.Return;
    node.token = tok;
    node.returnstmt = Return(expr);
    return node;
}

Node* makeMember(lexer.Token tok, Node* object, string name) {
    Node* node = new Node;
    node.type = NodeType.Member;
    node.token = tok;
    node.member = Member(object, name);
    return node;
}

Node* makeAssignMember(lexer.Token tok, Node* object, string name, Node* expr) {
    Node* node = new Node;
    node.type = NodeType.AssignMember;
    node.token = tok;
    node.assignMember = AssignMember(object, name, expr);
    return node;
}

Node* makeObject(lexer.Token tok, Node* block) {
    Node* node = new Node;
    node.type = NodeType.Object;
    node.token = tok;
    node.objectLit = Object(block);
    return node;
}

Node* makeList(lexer.Token tok, Node*[] items) {
    Node* node = new Node;
    node.type = NodeType.List;
    node.token = tok;
    node.list = List(items);
    return node;
}

Node* makeIndex(lexer.Token tok, Node* object, Node* index) {
    Node* node = new Node;
    node.type = NodeType.Index;
    node.token = tok;
    node.index = Index(object, index);
    return node;
}

Node* makeAssignIndex(lexer.Token tok, Node* object, Node* index, Node* expr) {
    Node* node = new Node;
    node.type = NodeType.AssignIndex;
    node.token = tok;
    node.assignIndex = AssignIndex(object, index, expr);
    return node;
}

bool isAtEnd(lexer.Token[] tokens, size_t i) {
    return i >= tokens.length || tokens[i].type == lexer.TokenType.EOL;
}

Node* parseTerm(lexer.Token[] tokens, ref size_t i) {
    auto node = parsePower(tokens, i);
    while(!isAtEnd(tokens, i) &&
        (tokens[i].type == lexer.TokenType.STAR 
        || tokens[i].type == lexer.TokenType.FSLASH)) {
        auto opTok = tokens[i];
        i++;
        auto rhs = parsePower(tokens, i);
        node = makeBinOp(opTok, node, rhs);
    }
    return node;
}

Node* parsePower(lexer.Token[] tokens, ref size_t i) {
    auto node = parseUnary(tokens, i);
    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.POWER) {
        auto opTok = tokens[i];
        i++;
        auto rhs = parsePower(tokens, i);
        return makeBinOp(opTok, node, rhs);
    }
    return node;
}

Node* parseUnary(lexer.Token[] tokens, ref size_t i) {
    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.MINUS) {
        auto opTok = tokens[i];
        i++;
        auto rhs = parseUnary(tokens, i);
        return makeUnOp(opTok, rhs);
    }
    return parseFactor(tokens, i);
}

Node* parseComparison(lexer.Token[] tokens, ref size_t i) {
    auto node = parseExpression(tokens, i);
    while(!isAtEnd(tokens, i) 
    && (tokens[i].type == lexer.TokenType.EQ
    || tokens[i].type == lexer.TokenType.NEQ
    || tokens[i].type == lexer.TokenType.LT
    || tokens[i].type == lexer.TokenType.LTE
    || tokens[i].type == lexer.TokenType.GT
    || tokens[i].type == lexer.TokenType.GTE)) {
        auto opTok = tokens[i];
        i++;
        auto rhs = parseExpression(tokens, i);
        node = makeCompare(opTok, node, rhs);
    }
    return node;
}

Node* parseBoolNot(lexer.Token[] tokens, ref size_t i) {
    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.NOT) {
        auto opTok = tokens[i];
        i++;
        auto rhs = parseBoolNot(tokens, i);
        return makeUnOp(opTok, rhs);
    }
    return parseComparison(tokens, i);
}

Node* parseBoolAnd(lexer.Token[] tokens, ref size_t i) {
    auto node = parseBoolNot(tokens, i);
    while(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.AND) {
        auto opTok = tokens[i];
        i++;
        auto rhs = parseBoolNot(tokens, i);
        node = makeBoolOp(opTok, node, rhs);
    }
    return node;
}

Node* parseBoolOr(lexer.Token[] tokens, ref size_t i) {
    auto node = parseBoolAnd(tokens, i);
    while(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.OR) {
        auto opTok = tokens[i];
        i++;
        auto rhs = parseBoolAnd(tokens, i);
        node = makeBoolOp(opTok, node, rhs);
    }
    return node;
}

Node* parseBoolExpr(lexer.Token[] tokens, ref size_t i) {
    return parseBoolOr(tokens, i);
}

Node* parseTernary(lexer.Token[] tokens, ref size_t i) {
    auto node = parseBoolExpr(tokens, i);

    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.QUESTION) {
        auto opTok = tokens[i];
        i++;

        auto thenExpr = parseTernary(tokens, i);

        if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.COLON)
            throw new Exception("Expected ':' in ternary");
        
        i++;
        auto elseExpr = parseTernary(tokens, i);

        return makeTernary(opTok, node, thenExpr, elseExpr);
    }

    return node;
}

Node* parseNegNumber(lexer.Token[] tokens, ref size_t i) {
    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.MINUS) {
        auto opTok = tokens[i];
        i++;
        auto rhs = parseNegNumber(tokens, i);
        return makeUnOp(opTok, rhs);
    }
    return parseFactor(tokens, i);
}

Node* parseFactor(lexer.Token[] tokens, ref size_t i) {
    if(isAtEnd(tokens, i)) {
        throw new Exception("Unexpected end of input");
    }

    auto tok = tokens[i];
    Node* node;
    switch(tok.type) {
        case lexer.TokenType.NUMBER:
            i++;
            node = makeNumber(tok);
            break;
        case lexer.TokenType.STRING:
            i++;
            node = makeString(tok);
            break;
        case lexer.TokenType.TRUE:
        case lexer.TokenType.FALSE:
            i++;
            node = makeBoolean(tok);
            break;
        case lexer.TokenType.LPAREN:
            i++;
            auto expr = parseTernary(tokens, i);
            if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.RPAREN) {
                throw new Exception("Expected ')'");
            }
            auto closeTok = tokens[i];
            i++;
            node = makeParenthesis(closeTok, expr);
            break;
        case lexer.TokenType.LCURLY:
            node = parseBlock(tokens, i);
            break;
        case lexer.TokenType.LBRACKET: {
            auto openTok = tok;
            i++; // consume '['
            Node*[] items;
            if(!isAtEnd(tokens, i) && tokens[i].type != lexer.TokenType.RBRACKET) {
                items ~= parseTernary(tokens, i);
                while(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.COMMA) {
                    i++;
                    items ~= parseTernary(tokens, i);
                }
            }
            if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.RBRACKET) {
                throw new Exception("Expected ']' after list literal");
            }
            i++;
            node = makeList(openTok, items);
            break;
        }
        case lexer.TokenType.ID:
            i++;
            node = makeVariable(tok, tok.id);
            break;
        case lexer.TokenType.FUN:
            node = parseFunction(tokens, i);
            break;
        case lexer.TokenType.INPUT:
            i++;
            auto prompt = parseTernary(tokens, i);
            node = makeInput(tok, prompt);
            break;
        default:
            throw new Exception("Unexpected token in factor: " ~ to!string(tok.type));
    }

    while(!isAtEnd(tokens, i)) {
        if(tokens[i].type == lexer.TokenType.DOT) {
            auto dotTok = tokens[i];
            i++;
            if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.ID) {
                throw new Exception("Expected identifier after '.'");
            }
            auto nameTok = tokens[i];
            i++;
            node = makeMember(dotTok, node, nameTok.id);
            continue;
        }
        if(tokens[i].type == lexer.TokenType.LBRACKET) {
            auto idxTok = tokens[i];
            i++; // consume '['
            auto idxExpr = parseTernary(tokens, i);
            if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.RBRACKET) {
                throw new Exception("Expected ']' after index");
            }
            i++;
            node = makeIndex(idxTok, node, idxExpr);
            continue;
        }
        if(tokens[i].type == lexer.TokenType.LPAREN) {
            auto callTok = tokens[i];
            i++; // consume '('
            Node*[] args;
            if(!isAtEnd(tokens, i) && tokens[i].type != lexer.TokenType.RPAREN) {
                args ~= parseTernary(tokens, i);
                while(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.COMMA) {
                    i++;
                    args ~= parseTernary(tokens, i);
                }
            }
            if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.RPAREN) {
                throw new Exception("Expected ')' after function arguments");
            }
            i++;
            node = makeCall(callTok, node, args);
            continue;
        }
        break;
    }
    return node;
}

Node* parseExpression(lexer.Token[] tokens, ref size_t i) {
    auto node = parseTerm(tokens, i);
    while(!isAtEnd(tokens, i) &&
        (tokens[i].type == lexer.TokenType.PLUS || tokens[i].type == lexer.TokenType.MINUS)) {
        auto opTok = tokens[i];
        i++;
        auto rhs = parseTerm(tokens, i);
        node = makeBinOp(opTok, node, rhs);
    }
    return node;
}


Node* parseStatement(lexer.Token[] tokens, ref size_t i) {
    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.FUN){
        return parseFunction(tokens, i);
    }

    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.RETURN){
        auto tok = tokens[i];
        i++;
        if(isAtEnd(tokens, i) || tokens[i].type == lexer.TokenType.RCURLY) {
            return makeReturn(tok, null);
        }
        auto expr = parseTernary(tokens, i);
        return makeReturn(tok, expr);
    }

    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.WHILE){
        return parseWhileLoop(tokens, i);
    }

    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.IF){
        return parseIfStmt(tokens, i);
    }

    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.BREAK) {
        auto tok = tokens[i];
        i++;
        return makeBreak(tok);
    }

    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.CONTINUE) {
        auto tok = tokens[i];
        i++;
        return makeContinue(tok);
    }

    bool isMut = false;
    bool isShadow = false;
    bool hasQualifier = false;
    bool seenMutConst = false;
    while(!isAtEnd(tokens, i) && 
        (tokens[i].type == lexer.TokenType.MUT 
        || tokens[i].type == lexer.TokenType.CONST
        || tokens[i].type == lexer.TokenType.SHAD)) {
        hasQualifier = true;
        if(tokens[i].type == lexer.TokenType.SHAD) {
            if(isShadow) {
                throw new Exception("Duplicate 'shad' qualifier");
            }
            isShadow = true;
        } else {
            if(seenMutConst) {
                throw new Exception("Multiple mut/const qualifiers");
            }
            seenMutConst = true;
            if(tokens[i].type == lexer.TokenType.MUT) {
                isMut = true;
            }
        }
        i++;
    }

    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.ID) {
        size_t j = i;
        auto lvalTok = tokens[j];
        Node* lval = makeVariable(lvalTok, lvalTok.id);
        j++;
        while(!isAtEnd(tokens, j)) {
            if(tokens[j].type == lexer.TokenType.DOT) {
                auto dotTok = tokens[j];
                j++;
                if(isAtEnd(tokens, j) || tokens[j].type != lexer.TokenType.ID) {
                    throw new Exception("Expected identifier after '.'");
                }
                auto nameTok = tokens[j];
                j++;
                lval = makeMember(dotTok, lval, nameTok.id);
                continue;
            }
            if(tokens[j].type == lexer.TokenType.LBRACKET) {
                auto idxTok = tokens[j];
                j++;
                auto idxExpr = parseTernary(tokens, j);
                if(isAtEnd(tokens, j) || tokens[j].type != lexer.TokenType.RBRACKET) {
                    throw new Exception("Expected ']' after index");
                }
                j++;
                lval = makeIndex(idxTok, lval, idxExpr);
                continue;
            }
            break;
        }
        if(!isAtEnd(tokens, j) && tokens[j].type == lexer.TokenType.EQUAL) {
            j++;
            i = j;
            auto rhs = parseTernary(tokens, i);
            if(rhs.type == NodeType.Block) {
                rhs = makeObject(lvalTok, rhs);
            }
            if(lval.type == NodeType.Variable) {
                return makeAssign(lvalTok, lval.variable.id, rhs, isMut, isShadow);
            }
            if(lval.type == NodeType.Member) {
                if(hasQualifier) {
                    throw new Exception("mut/const/shad can only be used with variables");
                }
                return makeAssignMember(lvalTok, lval.member.object, lval.member.name, rhs);
            }
            if(lval.type == NodeType.Index) {
                if(hasQualifier) {
                    throw new Exception("mut/const/shad can only be used with variables");
                }
                return makeAssignIndex(lvalTok, lval.index.object, lval.index.index, rhs);
            }
        }
    }

    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.PRINT){
        auto printTok = tokens[i];
        i++;
        auto rhs = parseTernary(tokens, i);
        bool nobrk = false;
        if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.NOBRK) {
            nobrk = true;
            i++;
        }
        return makePrint(printTok, rhs, nobrk);
    }

    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.INPUT){
        auto inputTok = tokens[i];
        i++;
        auto prompt = parseFactor(tokens, i);
        return makeInput(inputTok, prompt);
    }


    return parseTernary(tokens, i);
}

Node* parseBlock(lexer.Token[] tokens, ref size_t i) {
    if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.LCURLY) {
        throw new Exception("Expected '{' to start block");
    }

    auto opTok = tokens[i];
    i++;

    Node*[] items;
    while(!isAtEnd(tokens, i) && tokens[i].type != lexer.TokenType.RCURLY) {
        items ~= parseStatement(tokens, i);
    }

    if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.RCURLY) {
        throw new Exception("Expected '}' to close block");
    }
    i++;

    return makeBlock(opTok, items);
}

Node* parseIfStmt(lexer.Token[] tokens, ref size_t i) {
    auto opTok = tokens[i];
    i++;
    auto condition = parseBoolExpr(tokens, i);
    auto thenBlock = parseBlock(tokens, i);

    Node* elseBlock;
    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.ELSE) {
        i++;
        if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.IF) {
            elseBlock = parseIfStmt(tokens, i);
        } else {
            elseBlock = parseBlock(tokens, i);
        }
    }

    return makeIf(opTok, condition, thenBlock, elseBlock);
}

Node* parseWhileLoop(lexer.Token[] tokens, ref size_t i) {
    auto opTok = tokens[i];
    i++;
    auto condition = parseBoolExpr(tokens, i);
    auto block = parseBlock(tokens, i);

    return makeWhile(opTok, condition, block);
}

Node* parseFunction(lexer.Token[] tokens, ref size_t i) {
    auto opTok = tokens[i];
    i++;
    string name = "";
    if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.ID) {
        name = tokens[i].id;
        i++;
    }
    if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.LPAREN) {
        throw new Exception("Expected '(' after fun");
    }
    i++;
    Param[] parameters;
    if(!isAtEnd(tokens, i) && tokens[i].type != lexer.TokenType.RPAREN) {
        if(tokens[i].type != lexer.TokenType.ID) {
            throw new Exception("Expected parameter name");
        }
        bool paramMut = false;
        if(tokens[i].type == lexer.TokenType.MUT || tokens[i].type == lexer.TokenType.CONST) {
            paramMut = (tokens[i].type == lexer.TokenType.MUT);
            i++;
            if(isAtEnd(tokens, i)) {
                throw new Exception("Expected parameter name");
            }
        }
        if(tokens[i].type != lexer.TokenType.ID) {
            throw new Exception("Expected parameter name");
        }
        auto p = Param(tokens[i].id, null, paramMut);
        i++;
        if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.EQUAL) {
            i++;
            p.defaultExpr = parseTernary(tokens, i);
        }
        parameters ~= p;
        while(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.COMMA) {
            i++;
            bool paramMut2 = false;
            if(!isAtEnd(tokens, i) && 
                (tokens[i].type == lexer.TokenType.MUT 
                || tokens[i].type == lexer.TokenType.CONST)) {
                paramMut2 = (tokens[i].type == lexer.TokenType.MUT);
                i++;
            }
            if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.ID) {
                throw new Exception("Expected parameter name");
            }
            auto p2 = Param(tokens[i].id, null, paramMut2);
            i++;
            if(!isAtEnd(tokens, i) && tokens[i].type == lexer.TokenType.EQUAL) {
                i++;
                p2.defaultExpr = parseTernary(tokens, i);
            }
            parameters ~= p2;
        }
    }
    if(isAtEnd(tokens, i) || tokens[i].type != lexer.TokenType.RPAREN) {
        throw new Exception("Expected ')' after parameters");
    }
    i++;
    auto expr = parseBlock(tokens, i);
    return makeFunction(opTok, name, parameters, expr);
}

Node* parse(lexer.Token[] tokens) {
    size_t i = 0;
    Node*[] items;
    while(!isAtEnd(tokens, i)) {
        items ~= parseStatement(tokens, i);
    }
    if(items.length == 1) {
        return items[0];
    }
    return makeBlock(Token(lexer.TokenType.LCURLY), items);
}

Node* parseInlineExpression(lexer.Token[] tokens) {
    size_t i = 0;
    auto expr = parseTernary(tokens, i);
    if(!isAtEnd(tokens, i)) {
        throw new Exception("Unexpected tokens after expression");
    }
    return expr;
}
