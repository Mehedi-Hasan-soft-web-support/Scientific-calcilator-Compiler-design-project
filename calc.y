%{
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>

struct variable {
    char name[50];
    double value;
};

struct variable variables[100];
int var_count = 0;
#define MAX_VAR 100

void define_variable(char* name, double value);
double get_variable_value(char* name);
void print_history(void);
double factorial(int n);
double combination(int n, int r);
double permutation(int n, int r);
double km_to_miles(double km);
double miles_to_km(double miles);

struct history {
    char expression[256];
    double result;
};

struct history history_list[100];
int history_count = 0;

int yylex(void);
int yyerror(const char *s);

%}

%union {
    double dval;
    char* str;
}

%token <dval> NUMBER
%token <str> VARIABLE
%token SIN COS TAN ASIN ACOS ATAN SQRT LOG EXP ABS CEIL FLOOR FACTORIAL COMB PERM
%token KM MILE HISTORY
%left '+' '-'
%left '*' '/'
%left '%'
%right '^'
%right UMINUS
%type <dval> expr

%%

input:
    
    | input line
    ;

line:
    '\n'
    | expr '\n' { 
        printf("\t\t\t\tResult: %lf\n", $1);
        if (history_count < 100) {
            snprintf(history_list[history_count].expression, sizeof(history_list[history_count].expression), "expression");
            history_list[history_count].result = $1;
            history_count++;
        }
    }
    | HISTORY '\n' { print_history(); }
    | error '\n' { yyerrok; }
    ;

expr:
      NUMBER                   { $$ = $1; }
    | VARIABLE                 { $$ = get_variable_value($1); free($1); }
    | expr '+' expr            { $$ = $1 + $3; }
    | expr '-' expr            { $$ = $1 - $3; }
    | expr '*' expr            { $$ = $1 * $3; }
    | expr '/' expr            { 
        if ($3 == 0) {
            yyerror("Division by zero");
            $$ = 0;
        } else {
            $$ = $1 / $3;
        }
    }
    | expr '%' expr            { $$ = fmod($1, $3); }
    | expr '^' expr            { $$ = pow($1, $3); }
    | '-' expr %prec UMINUS    { $$ = -$2; }
    | '(' expr ')'             { $$ = $2; }
    | SIN '(' expr ')'         { $$ = sin($3); }
    | COS '(' expr ')'         { $$ = cos($3); }
    | TAN '(' expr ')'         { $$ = tan($3); }
    | ASIN '(' expr ')'        { $$ = asin($3); }
    | ACOS '(' expr ')'        { $$ = acos($3); }
    | ATAN '(' expr ')'        { $$ = atan($3); }
    | SQRT '(' expr ')'        { $$ = sqrt($3); }
    | LOG '(' expr ')'         { $$ = log($3); }
    | EXP '(' expr ')'         { $$ = exp($3); }
    | ABS '(' expr ')'         { $$ = fabs($3); }
    | CEIL '(' expr ')'        { $$ = ceil($3); }
    | FLOOR '(' expr ')'       { $$ = floor($3); }
    | FACTORIAL '(' expr ')'   { $$ = factorial((int)$3); }
    | COMB '(' expr ',' expr ')' { $$ = combination((int)$3, (int)$5); }
    | PERM '(' expr ',' expr ')' { $$ = permutation((int)$3, (int)$5); }
    | VARIABLE '=' expr        { 
        define_variable($1, $3);
        $$ = $3; 
        free($1);
    }
    | expr KM                  { $$ = km_to_miles($1); }
    | expr MILE                { $$ = miles_to_km($1); }
    ;

%%

void define_variable(char* name, double value) {
    int found = 0;
    for (int i = 0; i < var_count; i++) {
        if (strcmp(variables[i].name, name) == 0) {
            variables[i].value = value;
            found = 1;
            break;
        }
    }
    if (!found && var_count < MAX_VAR) {
        strcpy(variables[var_count].name, name);
        variables[var_count].value = value;
        var_count++;
    }
}

double get_variable_value(char* name) {
    for (int i = 0; i < var_count; i++) {
        if (strcmp(variables[i].name, name) == 0) {
            return variables[i].value;
        }
    }
    fprintf(stderr, "Warning: Variable '%s' not defined, using 0\n", name);
    return 0;
}

double factorial(int n) {
    if (n < 0) return 0;
    if (n == 0) return 1;
    double result = 1;
    for (int i = 1; i <= n; i++) {
        result *= i;
    }
    return result;
}

double combination(int n, int r) {
    if (r > n || r < 0) return 0;
    return factorial(n) / (factorial(r) * factorial(n - r));
}

double permutation(int n, int r) {
    if (r > n || r < 0) return 0;
    return factorial(n) / factorial(n - r);
}

double km_to_miles(double km) {
    return km * 0.621371;
}

double miles_to_km(double miles) {
    return miles / 0.621371;
}

void print_history() {
    if (history_count == 0) {
        printf("No history available.\n");
        return;
    }
    for (int i = 0; i < history_count; i++) {
        printf("\t\t\t\tHistory %d: Result = %lf\n", i + 1, history_list[i].result);
    }
}

int yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
    return 0;
}

int main() {
    printf("\t\t\t\t|============================================================|\n");
printf("\t\t\t\t|            Advanced Scientific Calculator                  |\n");
printf("\t\t\t\t|============================================================|\n");
printf("\t\t\t\t| Commands: 'history' to show history                        |\n");
printf("\t\t\t\t|           'exit' or Ctrl+D to quit                         |\n");
printf("\t\t\t\t|============================================================|\n");
printf("\t\t\t\t| Examples:                                                  |\n");
printf("\t\t\t\t|   2+2                                                      |\n");
printf("\t\t\t\t|   sin(3.14)                                                |\n");
printf("\t\t\t\t|   factorial(5)                                             |\n");
printf("\t\t\t\t|   comb(10,3)                                               |\n");
printf("\t\t\t\t|============================================================|\n\n\t\t\t\t");
    yyparse();
    
    printf("\nExiting calculator.\n");
    return 0;
}
