// This is a test file for micro C lexer
// Testing single-line comments

/* This is a multi-line comment
   which spans multiple lines
   to test the comment handling */

// Testing keywords
return void float integer
char for const while
bool if do else
begin end

// Testing identifiers
foo
bar123
x
y_coordinate
thisIsALongIdentifier

// Testing constants
// Integer constants
0
123
9999

// Floating constants
123.456
0.5
1.0
1e5
2.5e-3
.5

// Character constants
'a'
'\n'
'\t'
'\''

// String literals
"Hello, World!"
"This is a \"quoted\" text"
"Special chars: \n\t\\"

// Testing punctuators
[ ] ( ) -> ++ -- & * + - !
/ % << >> < > <= >= == != ^ | && ||
? : ; = ,

// Testing a simple program structure
integer main() begin
    integer x = 5;
    float y = 2.5;
    
    if (x > 3) begin
        x = x + 1;
    end else begin
        x = x - 1;
    end
    
    while (x > 0) begin
        x = x - 1;
    end
    
    return 0;
end