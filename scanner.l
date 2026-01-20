%{
/* LEXICAL ANALYZER (SCANNER) 
 * This is the first phase of compilation - breaking input into tokens
 * Flex generates a scanner from these rules that reads character by character
 * 
 * Features:
 * - Recognizes all valid keywords, operators and constructs
 * - Tracks line and column numbers for precise error reporting
 * - Generates detailed lexical errors with exact locations 
 * - Certifies source code correctness when no errors found
 */ 

 #include <stdio.h>
 #include <stdlib.h>
 #include <string.h>
 #include "parser.tab.h" /* Token definitions from Bison */
 #include "symtab.h"

 /* Global variables for tracking postion and errors */
 int yycolumn = 1;          /* current column number */
 int lexical_errors = 0;    /* Count of lexical errors encountered */

 /* Update column position after each token */
 #define UPDATE_COLUMN yycolumn += yyleng
 %}

 /* Flex options */
 %option nounput
 %option noinput
 %option yylineno

 /* Regular expression defintions for clarity */
 DIGIT      [0-9]
 LETTER     [a-zA-z_]
 ID         {LETTER}({LETTER}|{DIGIT})
 NUMBER     {DIGIT}+
 WHITESPACE [ \t\r]
 NEWLINE    \n 

 %% 

 "int"          { UPDATE_COLUMN; return INT; }

 "print"        { UPDATE_COLUMN; return PRINT ; }

 {ID}           { yylval.str = strdup(yytext); UPDATE_COLUMN;  return ID; }

 {NUMBER}       { yylval.num = atoi(yytext);   UPDATE_COLUMN; return NUM; }

 "+"            { UPDATE_COLUMN; return '+'; }

 "="            { UPDATE_COLUMN; return '='; }

 ";"            { UPDATE_COLUMN; return ';'; }

 "("            { UPDATE_COLUMN; return '('; }

 ")"            { UPDATE_COLUMN; return ')'; }

 {WHITESPACE}   { UPDATE_COLUMN; }

 {NEWLINE}      { yycolumn = 1; }


.               {
                    fprintf(stderr, "\n╔═══════════════════════════════════════════════╗\n");
                    fprintf(stderr, "║           LEXICAL ERROR DETECTED              ║\n");
                    fprintf(stderr, "╚═══════════════════════════════════════════════╝\n");
                    fprintf(stderr, "Error Type:    Unknown character\n");
                    fprintf(stderr, "Character:     '%c' (ASCII %d)\n", *yytext, *yytext);
                    fprintf(stderr, "Location:      Line %d, Column %d\n", yylineno, yycolumn);
                    fprintf(stderr, "Description:   Illegal character in source code\n");
                    fprintf(stderr, "───────────────────────────────────────────────\n\n");
                    lexical_errors++;
                    UPDATE_COLUMN;
                }

%%

/* Required by Flex - signals end of input */
int yywrap() {
    return 1; /* 1 means no more input files */
}

/* Function to get lexical error count - called by main compiler */
int getLexicalErrors() {
    return lexical_errors;
}

/* Function to reset error count for multiple file compilation */
void resetLexicalErrors() {
    lexical_errors = 0;
    yylineno = 1; 
    yycolumn = 1;
}

/* Function to print lexical analysis results */
void printLexicalSummary() {
    printf("\n");
    printf("╔════════════════════════════════════════════════════╗\n");
    printf("║      LEXICAL ANALYSIS PHASE - COMPLETE            ║\n");
    printf("╚════════════════════════════════════════════════════╝\n");
    printf("  Total Lines Scanned:     %d\n", yylineno);
    printf("  Lexical Errors Found:    %d\n", lexical_errors);

    if (lexical_errors == 0) {
        printf("\n");
        printf("  ╔══════════════════════════════════════════╗\n");
        printf("  ║    ✓ LEXICAL ANALYSIS: PASSED           ║\n");
        printf("  ║                                          ║\n");
        printf("  ║  Source code is lexically correct!      ║\n");
        printf("  ║  All tokens recognized successfully.    ║\n");
        printf("  ╚══════════════════════════════════════════╝\n");
    } else {
        printf("\n");
        printf("  ╔══════════════════════════════════════════╗\n");
        printf("  ║    ✗ LEXICAL ANALYSIS: FAILED           ║\n");
        printf("  ║                                          ║\n");
        printf("  ║  Found %d lexical error(s).              ║\n", lexical_errors);
        printf("  ║  Please fix errors and recompile.       ║\n");
        printf("  ╚══════════════════════════════════════════╝\n");
    }
    printf("\n");
}
