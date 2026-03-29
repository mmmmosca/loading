module lexer;

import std;

enum TokenType {
    NUMBER,
    STRING,
    LPAREN,
    RPAREN,
    LCURLY,
    RCURLY,
    PLUS,
    MINUS,
    STAR,
    FSLASH,
    POWER,
    COMMA,
    LBRACKET,
    RBRACKET,
    DOT,
    LT,
    GT,
    LTE,
    GTE,
    EQ,
    NEQ,
    NOT,
    AND,
    OR,
    COLON,
    QUESTION,
    TRUE,
    FALSE,
    EQUAL,
    PRINT,
    INPUT,
    IF,
    ELSE,
    WHILE,
    FUN,
    RETURN,
    MUT,
    CONST,
    SHAD,
    BREAK,
    CONTINUE,
    NOBRK,
    ID,
    EOL
}

struct Token {
    TokenType type;
    double num;
    string id;
    string str;
    bool boolean;
}

Token[] tokenize(string line) {
    Token[] result;

    for(int i = 0; i < line.length; i++) {
        auto hasNext = i + 1 < line.length;
        auto c = line[i];
        if(hasNext) {
            auto n = line[i + 1];
            if(c == '>' && n == '=') { result ~= Token(TokenType.GTE); i++; continue; }
            if(c == '<' && n == '=') { result ~= Token(TokenType.LTE); i++; continue; }
            if(c == '=' && n == '=') { result ~= Token(TokenType.EQ); i++; continue; }
            if(c == '!' && n == '=') { result ~= Token(TokenType.NEQ); i++; continue; }
            if(c == '&' && n == '&') { result ~= Token(TokenType.AND); i++; continue; }
            if(c == '|' && n == '|') { result ~= Token(TokenType.OR); i++; continue; }
        }

        switch(line[i]) {
            case '+':
                result ~= Token(TokenType.PLUS);
                break;
            case '-':
                result ~= Token(TokenType.MINUS);
                break;
            case '*':
                result ~= Token(TokenType.STAR);
                break;
            case '/':
                result ~= Token(TokenType.FSLASH);
                break;
            case '^':
                result ~= Token(TokenType.POWER);
                break;
            case ',':
                result ~= Token(TokenType.COMMA);
                break;
            case '[':
                result ~= Token(TokenType.LBRACKET);
                break;
            case ']':
                result ~= Token(TokenType.RBRACKET);
                break;
            case '.':
                result ~= Token(TokenType.DOT);
                break;
            case '>':
                result ~= Token(TokenType.GT);
                break;
            case '<':
                result ~= Token(TokenType.LT);
                break;
            case '&':
                result ~= Token(TokenType.AND);
                break;
            case '|':
                result ~= Token(TokenType.OR);
                break;
            case ':':
                result ~= Token(TokenType.COLON);
                break;
            case '?':
                result ~= Token(TokenType.QUESTION);
                break;
            case '(':
                result ~= Token(TokenType.LPAREN);
                break;
            case ')':
                result ~= Token(TokenType.RPAREN);
                break;
            case '{':
                result ~= Token(TokenType.LCURLY);
                break;
            case '}':
                result ~= Token(TokenType.RCURLY);
                break;
            case '=':
                result ~= Token(TokenType.EQUAL);
                break;
            case '!':
                result ~= Token(TokenType.NOT);
                break;
            default: break;
        }

        if(isDigit(line[i])) {
            int n = i;
            string number;
            if(isDigit(line[n]) && n + 1 < line.length && line[n+1] == '.') {
                number ~= line[n];
                number ~= line[n+1];
                n += 2;
            }
            while(n < line.length && isDigit(line[n])) {
                number ~= line[n];
                n++;
            }
            
            result ~= Token(TokenType.NUMBER, to!double(number));
            i = n-1;
            continue;
        }

        if(line[i] == '"') {
            i++;
            string str;
            int s = i;
            while(s < line.length && line[s] != '"') {
                if(line[s] == '\\') {
                    if(s + 1 >= line.length) {
                        break;
                    }
                    auto esc = line[s + 1];
                    switch(esc) {
                        case 'n': str ~= '\n'; break;
                        case 't': str ~= '\t'; break;
                        case 'r': str ~= '\r'; break;
                        case '"': str ~= '"'; break;
                        case '\\': str ~= '\\'; break;
                        case '[': str ~= '\\'; str ~= '['; break;
                        case ']': str ~= '\\'; str ~= ']'; break;
                        default: str ~= esc; break;
                    }
                    s += 2;
                    continue;
                }
                str ~= line[s];
                s++;
            }

            result ~= Token(TokenType.STRING, 0, "", str);
            i = s;
            continue;
        }

        if (std.ascii.isAlphaNum(line[i]) || line[i] == '_') {
            int n = i;
            string id;
            while (n < line.length && (std.ascii.isAlphaNum(line[n]) || line[n] == '_')) {
                id ~= line[n];
                n++;
            }

            switch(id) {
                case "print":
                    result ~= Token(TokenType.PRINT);
                    break;
                case "input":
                    result ~= Token(TokenType.INPUT);
                    break;
                case "if":
                    result ~= Token(TokenType.IF);
                    break;
                case "else":
                    result ~= Token(TokenType.ELSE);
                    break;
                case "while":
                    result ~= Token(TokenType.WHILE);
                    break;
                case "fun":
                    result ~= Token(TokenType.FUN);
                    break;
                case "return":
                    result ~= Token(TokenType.RETURN);
                    break;
                case "mut":
                    result ~= Token(TokenType.MUT);
                    break;
                case "const":
                    result ~= Token(TokenType.CONST);
                    break;
                case "shad":
                    result ~= Token(TokenType.SHAD);
                    break;
                case "break":
                    result ~= Token(TokenType.BREAK);
                    break;
                case "continue":
                    result ~= Token(TokenType.CONTINUE);
                    break;
                case "nobrk":
                    result ~= Token(TokenType.NOBRK);
                    break;
                case "and":
                    result ~= Token(TokenType.AND);
                    break;
                case "or":
                    result ~= Token(TokenType.OR);
                    break;
                case "not":
                    result ~= Token(TokenType.NOT);
                    break;
                case "true":
                    result ~= Token(TokenType.TRUE, 0, "", "", true);
                    break;
                case "false":
                    result ~= Token(TokenType.FALSE, 0, "", "", false);
                    break;
                default:
                    result ~= Token(TokenType.ID, 0, id);
                    break;
            }

            i = n-1;
            continue;
        }

        if(line[i] == '#') {
            while(i < line.length && line[i] != '\n') {
                i++;
            }
            continue;
        }
    }
    result ~= Token(TokenType.EOL);
    return result;
}
