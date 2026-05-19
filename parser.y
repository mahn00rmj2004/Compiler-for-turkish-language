%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
void yyerror(const char *s);
int yylex();
extern int yylineno;

struct Symbol {
    char name[50];
    struct Symbol* next;
};
struct Symbol* symbolTable = NULL;
void insertSymbol(char* name);
int lookupSymbol(char* name);

int tempCount = 0;
int labelCount = 0;
char* newTemp();
char* newLabel();
%}

%union {
    char* str;
}
%token <str> ID NUM
%token INT IF ELSE WHILE
%right '='
%left '<' '>'
%left '+' '-'
%left '*' '/'
%type <str> exp

%%
program: statements ;
statements: statement statements | /* empty */ ;
statement: declaration | assignment | if_statement | while_statement ;

declaration: INT ID ';' {
    if (lookupSymbol($2)) {
        printf("Anlamsal Hata satır %d: '%s' değişkeni zaten tanımlanmış.\n", yylineno, $2);
    } else {
        insertSymbol($2);
        printf("Geçerli Tanımlama: %s\n", $2);
    }
} ;

assignment: ID '=' exp ';' {
    if (!lookupSymbol($1)) {
        printf("Anlamsal Hata satır %d: '%s' değişkeni tanımlanmamış.\n", yylineno, $1);
    } else {
        printf("%s = %s\n", $1, $3);
    }
} ;

if_statement: IF '(' exp ')' {
    char* labelTrue = newLabel();
    char* labelFalse = newLabel();
    char* labelEnd = newLabel();
    printf("if %s goto %s\n", $3, labelTrue);
    printf("goto %s\n", labelFalse);
    printf("%s:\n", labelTrue);
    char** labels = malloc(2 * sizeof(char*));
    labels[0] = labelFalse; labels[1] = labelEnd;
    $<str>$ = (char*)labels;
} statement {
    char** labels = (char**)$<str>5;
    printf("goto %s\n", labels[1]);
    printf("%s:\n", labels[0]);
} else_part {
    char** labels = (char**)$<str>5;
    printf("%s:\n", labels[1]);
    free(labels);
} ;

else_part: ELSE statement | /* empty */ ;

while_statement: WHILE {
    char* labelStart = newLabel();
    printf("%s:\n", labelStart);
    $<str>$ = labelStart;
} '(' exp ')' {
    char* labelBody = newLabel();
    char* labelEnd = newLabel();
    printf("if %s goto %s\n", $4, labelBody);
    printf("goto %s\n", labelEnd);
    printf("%s:\n", labelBody);
    char** labels = malloc(2 * sizeof(char*));
    labels[0] = $<str>2; labels[1] = labelEnd;
    $<str>$ = (char*)labels;
} statement {
    char** labels = (char**)$<str>6;
    printf("goto %s\n", labels[0]);
    printf("%s:\n", labels[1]);
    free(labels);
} ;

exp:
    exp '+' exp { char* t = newTemp(); printf("%s = %s + %s\n", t, $1, $3); $$ = t; }
    | exp '-' exp { char* t = newTemp(); printf("%s = %s - %s\n", t, $1, $3); $$ = t; }
    | exp '*' exp { char* t = newTemp(); printf("%s = %s * %s\n", t, $1, $3); $$ = t; }
    | exp '/' exp { char* t = newTemp(); printf("%s = %s / %s\n", t, $1, $3); $$ = t; }
    | exp '<' exp { char* t = newTemp(); printf("%s = %s < %s\n", t, $1, $3); $$ = t; }
    | exp '>' exp { char* t = newTemp(); printf("%s = %s > %s\n", t, $1, $3); $$ = t; }
    | '(' exp ')' { $$ = $2; }
    | ID { if (!lookupSymbol($1)) { printf("Anlamsal Hata satır %d: '%s' değişkeni tanımlanmamış.\n", yylineno, $1); } $$ = $1; }
    | NUM { $$ = $1; }
    ;
%%

void insertSymbol(char* name) {
    struct Symbol* sym = (struct Symbol*)malloc(sizeof(struct Symbol));
    strcpy(sym->name, name); sym->next = symbolTable; symbolTable = sym;
}
int lookupSymbol(char* name) {
    struct Symbol* curr = symbolTable;
    while(curr != NULL) { if(strcmp(curr->name, name) == 0) return 1; curr = curr->next; }
    return 0;
}
char* newTemp() { char* buf = malloc(10); sprintf(buf, "t%d", ++tempCount); return buf; }
char* newLabel() { char* buf = malloc(10); sprintf(buf, "L%d", ++labelCount); return buf; }
void yyerror(const char *s) { fprintf(stderr, "Sözdizimi Hatası satır %d: %s\n", yylineno, s); }

int main() {
    printf("--- Mini Derleyici Çalışma Çıktısı ---\n");
    yyparse();
    return 0;
}