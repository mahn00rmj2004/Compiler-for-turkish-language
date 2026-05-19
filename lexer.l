%{
#include "parser.tab.h"
#include <string.h>
#include <stdlib.h>
void yyerror(const char *s);
%}
%option yylineno
%%
"tamsayi"               { return INT; }
"eger"                  { return IF; }
"degilse"               { return ELSE; }
"iken"                  { return WHILE; }
[a-zA-Z_][a-zA-Z0-9_]* { yylval.str = strdup(yytext); return ID; }
[0-9]+                  { yylval.str = strdup(yytext); return NUM; }
"+"                     { return '+'; }
"-"                     { return '-'; }
"*"                     { return '*'; }
"/"                     { return '/'; }
"="                     { return '='; }
"<"                     { return '<'; }
">"                     { return '>'; }
";"                     { return ';'; }
"("                     { return '('; }
")"                     { return ')'; }
[ \t\r\n]+              { /* Ignore whitespace */ }
"//".* { /* Ignore comments */ }
.                       { printf("Sözdizimsel Hata satır %d: Tanımlanamayan karakter '%s'\n", yylineno, yytext); }
%%
int yywrap() { return 1; }