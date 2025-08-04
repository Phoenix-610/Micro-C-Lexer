%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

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
    fprintf(lexer_output, "COMMENT: Line comment at line %d\n", line_number); 
    line_number++; 
}

"/*"([^*]|\*+[^*/])*\*+"/" { 
    // Multiline comment handling
    int i;
    for (i = 0; yytext[i]; i++) {
        if (yytext[i] == '\n') line_number++;
    }
    fprintf(lexer_output, "COMMENT: Block comment at line %d\n", line_number); 
}

{WHITESPACE}    { /* Ignore whitespace */ }

\n              { line_number++; }

"return"    { fprintf(lexer_output, "KEYWORD: return\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"void"      { fprintf(lexer_output, "KEYWORD: void\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"float"     { fprintf(lexer_output, "KEYWORD: float\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"integer"   { fprintf(lexer_output, "KEYWORD: integer\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"char"      { fprintf(lexer_output, "KEYWORD: char\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"for"       { fprintf(lexer_output, "KEYWORD: for\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"const"     { fprintf(lexer_output, "KEYWORD: const\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"while"     { fprintf(lexer_output, "KEYWORD: while\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"bool"      { fprintf(lexer_output, "KEYWORD: bool\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"if"        { fprintf(lexer_output, "KEYWORD: if\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"do"        { fprintf(lexer_output, "KEYWORD: do\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"else"      { fprintf(lexer_output, "KEYWORD: else\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"begin"     { fprintf(lexer_output, "KEYWORD: begin\n"); add_to_symbol_table(yytext, "KEYWORD"); }
"end"       { fprintf(lexer_output, "KEYWORD: end\n"); add_to_symbol_table(yytext, "KEYWORD"); }

{IDENTIFIER} { 
    fprintf(lexer_output, "IDENTIFIER: %s\n", yytext);
    add_to_symbol_table(yytext, "IDENTIFIER");
}

{INTEGER_CONSTANT} { 
    fprintf(lexer_output, "INTEGER_CONSTANT: %s\n", yytext); 
    add_to_symbol_table(yytext, "INTEGER_CONSTANT"); 
}

{FLOATING_CONSTANT} { 
    fprintf(lexer_output, "FLOATING_CONSTANT: %s\n", yytext); 
    add_to_symbol_table(yytext, "FLOATING_CONSTANT"); 
}

{CHARACTER_CONSTANT} { 
    fprintf(lexer_output, "CHARACTER_CONSTANT: %s\n", yytext); 
    add_to_symbol_table(yytext, "CHARACTER_CONSTANT"); 
}

{STRING_LITERAL} { 
    fprintf(lexer_output, "STRING_LITERAL: %s\n", yytext);
    add_to_symbol_table(yytext, "STRING_LITERAL");
    count_newlines(yytext);
}

"["         { fprintf(lexer_output, "PUNCTUATOR: [\n"); }
"]"         { fprintf(lexer_output, "PUNCTUATOR: ]\n"); }
"("         { fprintf(lexer_output, "PUNCTUATOR: (\n"); }
")"         { fprintf(lexer_output, "PUNCTUATOR: )\n"); }
"->"        { fprintf(lexer_output, "PUNCTUATOR: ->\n"); }
"++"        { fprintf(lexer_output, "PUNCTUATOR: ++\n"); }
"--"        { fprintf(lexer_output, "PUNCTUATOR: --\n"); }
"&"         { fprintf(lexer_output, "PUNCTUATOR: &\n"); }
"*"         { fprintf(lexer_output, "PUNCTUATOR: *\n"); }
"+"         { fprintf(lexer_output, "PUNCTUATOR: +\n"); }
"-"         { fprintf(lexer_output, "PUNCTUATOR: -\n"); }
"!"         { fprintf(lexer_output, "PUNCTUATOR: !\n"); }
"/"         { fprintf(lexer_output, "PUNCTUATOR: /\n"); }
"%"         { fprintf(lexer_output, "PUNCTUATOR: %%\n"); }
"<<"        { fprintf(lexer_output, "PUNCTUATOR: <<\n"); }
">>"        { fprintf(lexer_output, "PUNCTUATOR: >>\n"); }
"<"         { fprintf(lexer_output, "PUNCTUATOR: <\n"); }
">"         { fprintf(lexer_output, "PUNCTUATOR: >\n"); }
"<="        { fprintf(lexer_output, "PUNCTUATOR: <=\n"); }
">="        { fprintf(lexer_output, "PUNCTUATOR: >=\n"); }
"=="        { fprintf(lexer_output, "PUNCTUATOR: ==\n"); }
"!="        { fprintf(lexer_output, "PUNCTUATOR: !=\n"); }
"^"         { fprintf(lexer_output, "PUNCTUATOR: ^\n"); }
"|"         { fprintf(lexer_output, "PUNCTUATOR: |\n"); }
"&&"        { fprintf(lexer_output, "PUNCTUATOR: &&\n"); }
"||"        { fprintf(lexer_output, "PUNCTUATOR: ||\n"); }
"?"         { fprintf(lexer_output, "PUNCTUATOR: ?\n"); }
":"         { fprintf(lexer_output, "PUNCTUATOR: :\n"); }
";"         { fprintf(lexer_output, "PUNCTUATOR: ;\n"); }
"="         { fprintf(lexer_output, "PUNCTUATOR: =\n"); }
","         { fprintf(lexer_output, "PUNCTUATOR: ,\n"); }

.           { /* Ignore any unexpected characters */ }

%%

int main() {
    // Open output files
    lexer_output = fopen("iterative_lexer_output.txt", "w");
    if (!lexer_output) {
        perror("Failed to open lexer output file");
        return 1;
    }
    
    yylex();
    
    // Open symbol table output file
    FILE *symbol_table_file = fopen("iterative_symbol_table.txt", "w");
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
    
    printf("Lexer output written to 'iterative_lexer_output.txt'\n");
    printf("Symbol table written to 'iterative_symbol_table.txt'\n");
    
    return 0;
}