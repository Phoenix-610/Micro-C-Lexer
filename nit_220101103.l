%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Token definitions
#define KEYWORD 1
#define IDENTIFIER 2
#define INTEGER_CONSTANT 3
#define FLOATING_CONSTANT 4
#define CHARACTER_CONSTANT 5
#define STRING_LITERAL 6
#define PUNCTUATOR 7
#define ERROR 8
#define COMMENT_TOKEN 9

// Symbol table structure
struct Symbol {
    char *name;
    char *type;
    int line;
};

// Symbol table
struct Symbol symbol_table[1000];
int symbol_count = 0;
int line_number = 1;
int comment_start_line = 0;

// File pointers for output
FILE *lexer_output;

// Function to add to symbol table
void add_to_symbol_table(char *name, char *type) {
    // Check if the symbol already exists
    for(int i = 0; i < symbol_count; i++) {
        if(strcmp(symbol_table[i].name, name) == 0) {
            return; // Symbol already exists
        }
    }

    // Add new symbol
    symbol_table[symbol_count].name = strdup(name);
    symbol_table[symbol_count].type = strdup(type);
    symbol_table[symbol_count].line = line_number;
    symbol_count++;
}

// Function to handle newlines in comments and strings
void count_newlines(char *text) {
    for(int i = 0; text[i] != '\0'; i++) {
        if(text[i] == '\n') line_number++;
    }
}
%}

%option noyywrap
%option nounput
%option noinput

/* Regular Definitions */
DIGIT           [0-9]
NONZERO_DIGIT   [1-9]
IDENTIFIER_NONDIGIT [a-zA-Z_]
IDENTIFIER      {IDENTIFIER_NONDIGIT}({IDENTIFIER_NONDIGIT}|{DIGIT})*
DIGIT_SEQUENCE  {DIGIT}+
INTEGER_CONSTANT {NONZERO_DIGIT}{DIGIT}*|"0"
FRACTIONAL_CONSTANT ({DIGIT_SEQUENCE}?"."{DIGIT_SEQUENCE}|{DIGIT_SEQUENCE}".")
SIGN            [+-]
EXPONENT_PART   [eE]{SIGN}?{DIGIT_SEQUENCE}
FLOATING_CONSTANT ({FRACTIONAL_CONSTANT}{EXPONENT_PART}?|{DIGIT_SEQUENCE}{EXPONENT_PART})
ESCAPE_SEQUENCE "\\'"|"\\\""|"\\?"|"\\\\"|"\\a"|"\\b"|"\\f"|"\\n"|"\\r"|"\\t"|"\\v"
C_CHAR          [^'\\\n]|{ESCAPE_SEQUENCE}
C_CHAR_SEQUENCE {C_CHAR}+
CHARACTER_CONSTANT "'"{C_CHAR_SEQUENCE}"'"
S_CHAR          [^"\\\n]|{ESCAPE_SEQUENCE}
S_CHAR_SEQUENCE {S_CHAR}+
STRING_LITERAL  \"({S_CHAR_SEQUENCE}?)\"
WHITESPACE      [ \t\v\f]+

%%

"//".*$ { 
    fprintf(lexer_output, "<COMMENT, %s>\n", yytext); 
    line_number++; 
    return COMMENT_TOKEN;
}

"/*"([^*]|\*+[^*/])*\*+"/" { 
    // Multiline comment handling
    int i;
    for (i = 0; yytext[i]; i++) {
        if (yytext[i] == '\n') line_number++;
    }
    fprintf(lexer_output, "<COMMENT, %s>\n", yytext);
    return COMMENT_TOKEN;
}

{WHITESPACE}    { /* Ignore whitespace */ }

\n              { line_number++; }

"return"    { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"void"      { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"float"     { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"integer"   { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"char"      { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"for"       { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"const"     { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"while"     { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"bool"      { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"if"        { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"do"        { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"else"      { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"begin"     { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }
"end"       { add_to_symbol_table(yytext, "KEYWORD"); return KEYWORD; }

{IDENTIFIER} { 
    add_to_symbol_table(yytext, "IDENTIFIER");
    return IDENTIFIER;
}

{INTEGER_CONSTANT} { 
    add_to_symbol_table(yytext, "INTEGER_CONSTANT"); 
    return INTEGER_CONSTANT;
}

{FLOATING_CONSTANT} { 
    add_to_symbol_table(yytext, "FLOATING_CONSTANT"); 
    return FLOATING_CONSTANT;
}

{CHARACTER_CONSTANT} { 
    add_to_symbol_table(yytext, "CHARACTER_CONSTANT"); 
    return CHARACTER_CONSTANT;
}

{STRING_LITERAL} { 
    add_to_symbol_table(yytext, "STRING_LITERAL");
    count_newlines(yytext);
    return STRING_LITERAL;
}

"["         { return PUNCTUATOR; }
"]"         { return PUNCTUATOR; }
"("         { return PUNCTUATOR; }
")"         { return PUNCTUATOR; }
"->"        { return PUNCTUATOR; }
"++"        { return PUNCTUATOR; }
"--"        { return PUNCTUATOR; }
"&"         { return PUNCTUATOR; }
"*"         { return PUNCTUATOR; }
"+"         { return PUNCTUATOR; }
"-"         { return PUNCTUATOR; }
"!"         { return PUNCTUATOR; }
"/"         { return PUNCTUATOR; }
"%"         { return PUNCTUATOR; }
"<<"        { return PUNCTUATOR; }
">>"        { return PUNCTUATOR; }
"<"         { return PUNCTUATOR; }
">"         { return PUNCTUATOR; }
"<="        { return PUNCTUATOR; }
">="        { return PUNCTUATOR; }
"=="        { return PUNCTUATOR; }
"!="        { return PUNCTUATOR; }
"^"         { return PUNCTUATOR; }
"|"         { return PUNCTUATOR; }
"&&"        { return PUNCTUATOR; }
"||"        { return PUNCTUATOR; }
"?"         { return PUNCTUATOR; }
":"         { return PUNCTUATOR; }
";"         { return PUNCTUATOR; }
"="         { return PUNCTUATOR; }
","         { return PUNCTUATOR; }

.           { /* Ignore any unexpected characters */ }

%%

int main() {
    int token;
    
    // Open output files
    lexer_output = fopen("non_iterative_lexer_output.txt", "w");
    if (!lexer_output) {
        perror("Failed to open lexer output file");
        return 1;
    }
    
    while((token = yylex())) {
        switch(token) {
            case KEYWORD:
                fprintf(lexer_output, "<KEYWORD, %s>\n", yytext);
                break;
            case IDENTIFIER:
                fprintf(lexer_output, "<IDENTIFIER, %s>\n", yytext);
                break;
            case INTEGER_CONSTANT:
                fprintf(lexer_output, "<INTEGER_CONSTANT, %s>\n", yytext);
                break;
            case FLOATING_CONSTANT:
                fprintf(lexer_output, "<FLOATING_CONSTANT, %s>\n", yytext);
                break;
            case CHARACTER_CONSTANT:
                fprintf(lexer_output, "<CHARACTER_CONSTANT, %s>\n", yytext);
                break;
            case STRING_LITERAL:
                fprintf(lexer_output, "<STRING_LITERAL, %s>\n", yytext);
                break;
            case PUNCTUATOR:
                fprintf(lexer_output, "<PUNCTUATOR, %s>\n", yytext);
                break;
            case COMMENT_TOKEN:
                // Comments are already printed in the lexer rules
                break;
        }
    }
    
    // Open symbol table output file
    FILE *symbol_table_file = fopen("non_iterative_symbol_table.txt", "w");
    if (!symbol_table_file) {
        perror("Failed to open symbol table file");
        fclose(lexer_output);
        return 1;
    }
    
    // Print symbol table to file
    fprintf(symbol_table_file, "Symbol Table:\n");
    fprintf(symbol_table_file, "Line\tName\t\tType\n");
    fprintf(symbol_table_file, "--------------------------------\n");
    for(int i = 0; i < symbol_count; i++) {
        fprintf(symbol_table_file, "%d\t%-16s%s\n", 
                symbol_table[i].line,
                symbol_table[i].name,
                symbol_table[i].type);
    }
    
    // Close files
    fclose(lexer_output);
    fclose(symbol_table_file);
    
    printf("Lexer output written to 'non_iterative_lexer_output.txt'\n");
    printf("Symbol table written to 'non_iterative_symbol_table.txt'\n");
    
    return 0;
}