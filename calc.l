%{
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "calc.tab.h"
extern int yyerror(const char *s);
%}
%%
[0-9]+(\.[0-9]+)?([eE][+-]?[0-9]+)?    { yylval.dval = atof(yytext); return NUMBER; }
"sin"                 { return SIN; }
"cos"                 { return COS; }
"tan"                 { return TAN; }
"asin"                { return ASIN; }
"acos"                { return ACOS; }
"atan"                { return ATAN; }
"sqrt"                { return SQRT; }
"log"                 { return LOG; }
"exp"                 { return EXP; }
"abs"                 { return ABS; }
"ceil"                { return CEIL; }
"floor"               { return FLOOR; }
"factorial"           { return FACTORIAL; }
"comb"                { return COMB; }
"perm"                { return PERM; }
"km"                  { return KM; }
"mile"                { return MILE; }
"history"             { return HISTORY; }
"exit"                { exit(0); }
"("                   { return '('; }
")"                   { return ')'; }
"+"                   { return '+'; }
"-"                   { return '-'; }
"*"                   { return '*'; }
"/"                   { return '/'; }
"%"                   { return '%'; }
"^"                   { return '^'; }
"="                   { return '='; }
","                   { return ','; }
[a-zA-Z_][a-zA-Z0-9_]* { yylval.str = strdup(yytext); return VARIABLE; }
[ \t]+                ;   /* Ignore spaces and tabs */
\n                    { return '\n'; }
.                     { fprintf(stderr, "Unknown character: %s\n", yytext); }
%%
int yywrap(void) {
    return 1;
}