=head1 Name

SPVM::Document::Language::SyntaxParsing - Syntax Parsing in the SPVM Language

=head1 Description

This document describes the grammer of the SPVM language and syntax parsing.

=head1 Syntax Parsing

Syntax parsing is the step to build an AST.

Thie step is just after L<tokenization|SPVM::Document::Language::Tokenization>.

Syntax parsing is performed according to the grammer of the SPVM language.

=head2 Grammer

The grammer of the SPVM language is described using L<GNU Bison|https://en.wikipedia.org/wiki/GNU_Bison> syntax.

  %token <opval> CLASS HAS GET SET METHOD OUR ENUM MY USE AS REQUIRE ALIAS ALLOW OUTMOST_CLASS MUTABLE
  %token <opval> ATTRIBUTE MAKE_READ_ONLY MAKE_FIXED_LENGTH INTERFACE ERROR_ID ERROR_NAME ARGS_WIDTH VERSION_DECL VERSION_FROM
  %token <opval> IF UNLESS ELSIF ELSE FOR WHILE LAST NEXT SWITCH CASE DEFAULT BREAK EVAL BREAK_POINT
  %token <opval> SYMBOL_NAME VAR_NAME CONSTANT EXCEPTION_VAR COPY_FIELDS EXISTS DELETE
  %token <opval> UNDEF VOID BYTE SHORT INT LONG FLOAT DOUBLE STRING OBJECT ELEMENT TRUE FALSE END_OF_FILE
  %token <opval> RW RO WO INIT END NEW OF BASIC_TYPE_ID EXTENDS SUPER SET_LENGTH SET_CAPACITY
  %token <opval> RETURN WEAKEN DIE WARN WARN_LEVEL DIAG PRINT SAY STDERR OUTMOST_CLASS_NAME UNWEAKEN ENABLE_OPTIONS DISABLE_OPTIONS
  %token <opval> PUSH UNSHIFT SPLICE
  %type <opval> grammar
  %type <opval> field_name method_name class_name
  %type <opval> basic_type  opt_basic_type array_type array_type_with_length type runtime_type ref_type return_type opt_return_type opt_method_args
  %type <opval> union_type generic_type
  %type <opval> opt_classes classes class class_block opt_extends version_decl version_from
  %type <opval> opt_definitions definitions definition
  %type <opval> enumeration enumeration_block opt_enumeration_items enumeration_items enumeration_items_without_last_comma enumeration_item
  %type <opval> method opt_args args args_without_last_comma arg use use_without_alias require class_alias our has getter opt_getter setter opt_setter anon_method_field interface allow
  %type <opval> anon_method anon_method_fields anon_method_fields_without_last_comma
  %type <opval> opt_attributes attributes
  %type <opval> opt_statements statements statement if_statement else_statement
  %type <opval> for_statement while_statement foreach_statement
  %type <opval> switch_statement case_statement case_statements opt_case_statements default_statement
  %type <opval> block eval_block init_block end_block switch_block if_require_statement
  %type <opval> die
  %type <opval> var_decl var
  %type <opval> operator opt_operators operators operators_without_last_comma opt_operator
  %type <opval> void_return_operator warn warn_level
  %type <opval> unary_operator array_dereference hash_dereference
  %type <opval> inc dec
  %type <opval> binary_operator arithmetic_operator bit_operator comparison_operator string_concatenation logical_operator defined_or ternary_operator
  %type <opval> assign
  %type <opval> new array_init
  %type <opval> type_check type_cast can
  %type <opval> call_method caller
  %type <opval> array_element_access field_access field_access_from_var hash_value_access hash_value_access_from_var
  %type <opval> weaken_field unweaken_field isweak_field exists_field delete_field
  %type <opval> weaken_hash_value unweaken_hash_value isweak_hash_value exists_hash_value delete_hash_value
  %type <opval> sequential copy_fields break_point keys
  %type <opval> push pop shift unshift splice
  %left <opval> ',' FATCAMMA
  %right <opval> ASSIGN SPECIAL_ASSIGN
  %right <oval> '?' ':'
  %left <opval> LOGICAL_OR DEFINED_OR
  %left <opval> LOGICAL_AND
  %left <opval> BIT_OR BIT_XOR
  %left <opval> BIT_AND
  %nonassoc <opval> NUMEQ NUMNE STREQ STRNE
  %nonassoc <opval> NUMGT NUMGE NUMLT NUMLE STRGT STRGE STRLT STRLE ISA ERROR_TYPE_ISA IS ERROR_TYPE_IS COMPILE_TYPE_IS NUMERIC_CMP STRING_CMP CAN
  %left <opval> BIT_SHIFT
  %left <opval> '+' '-' '.'
  %left <opval> '*' DIVIDE DIVIDE_UNSIGNED_INT DIVIDE_UNSIGNED_LONG MODULO  MODULO_UNSIGNED_INT MODULO_UNSIGNED_LONG
  %right <opval> LOGICAL_NOT BIT_NOT '@' '%' REFERENCE DEREFERENCE PLUS MINUS CONVERT SCALAR STRING_LENGTH ISWEAK TYPE_NAME COMPILE_TYPE_NAME DUMP NEW_STRING_LEN IS_READ_ONLY IS_FIXED_LENGTH COPY ADDRESS IS_OPTIONS CAPACITY CALLER KEYS POP SHIFT
  %nonassoc <opval> INC DEC
  %left <opval> ARROW
  %nonassoc <opval> ')'
  %left <opval> '('
  %left <opval> '[' '{'

  grammar
    : opt_classes

  field_name
    : SYMBOL_NAME

  method_name
    : SYMBOL_NAME

  class_name
    : SYMBOL_NAME

  runtime_type
    : basic_type
    | array_type

  type
    : runtime_type
    | ref_type
    | union_type
    | generic_type
    | MUTABLE type

  union_type
    : type BIT_OR type

  generic_type
    : basic_type OF type

  basic_type
    : SYMBOL_NAME
    | BYTE
    | SHORT
    | INT
    | LONG
    | FLOAT
    | DOUBLE
    | OBJECT
    | STRING

  ref_type
    : basic_type '*'

  array_type
    : basic_type '[' ']'
    | array_type '[' ']'
    | basic_type '.' '.' '.'

  array_type_with_length
    : basic_type '[' operator ']'
    | array_type '[' operator ']'

  return_type
    : type
    | VOID
    | ELEMENT
    | ELEMENT '[' ']'

  opt_classes
    : /* Empty */
    | classes

  classes
    : classes class
    | class

  class
    : CLASS opt_basic_type opt_extends class_block END_OF_FILE
    | CLASS opt_basic_type opt_extends ':' opt_attributes class_block END_OF_FILE
    | CLASS opt_basic_type opt_extends ';' END_OF_FILE
    | CLASS opt_basic_type opt_extends ':' opt_attributes ';' END_OF_FILE
    | opt_statements END_OF_FILE

  opt_basic_type
    : /* Empty */
    | basic_type

  opt_extends
    : /* Empty */
    | EXTENDS basic_type

  class_block
    : '{' opt_definitions '}'

  opt_definitions
    : /* Empty */
    | definitions

  definitions
    : definitions definition
    | definition

  definition
    : version_decl
    | version_from
    | use
    | class_alias
    | allow
    | interface
    | init_block
    | end_block
    | enumeration
    | our
    | has ';'
    | method

  init_block
    : INIT block

  end_block
    : END block

  version_decl
    : VERSION_DECL CONSTANT ';'

  version_from
    : VERSION_FROM basic_type ';'

  use_without_alias
    : USE basic_type ';'

  use
    : use_without_alias
    | USE basic_type AS class_name ';'

  require
    : REQUIRE basic_type

  class_alias
    : ALIAS basic_type AS class_name ';'

  allow
    : ALLOW basic_type ';'

  interface
    : INTERFACE basic_type ';'

  enumeration
    : opt_attributes ENUM enumeration_block

  enumeration_block
    : '{' opt_enumeration_items '}'

  opt_enumeration_items
    : /* Empty */
    | enumeration_items

  enumeration_items
    : enumeration_items_without_last_comma
    | enumeration_items_without_last_comma ','

  enumeration_items_without_last_comma
    : enumeration_items_without_last_comma ',' enumeration_item
    | enumeration_item

  enumeration_item
    : method_name
    | method_name ASSIGN CONSTANT

  our
    : OUR VAR_NAME ':' opt_attributes type opt_getter opt_setter ';'

  has
    : HAS field_name ':' opt_attributes type opt_getter opt_setter

  opt_getter
    : /* Empty */
    | getter

  getter
    : GET block

  opt_setter
    : /* Empty */
    | setter

  setter
    : SET block
    | SET '(' arg ')' block
    | SET ':' return_type '(' arg ')' block
    | SET ':' return_type

  method
    : opt_attributes METHOD method_name ':' return_type '(' opt_args ')' block
    | opt_attributes METHOD method_name ':' return_type '(' opt_args ')' ';'
    | opt_attributes METHOD ':' return_type '(' opt_args ')' block
    | opt_attributes METHOD ':' return_type '(' opt_args ')' ';'

  anon_method
    : opt_attributes METHOD opt_return_type opt_method_args block
    | '[' anon_method_fields ']' opt_attributes METHOD opt_return_type opt_method_args block

  opt_return_type
    : ':' return_type
    | /* empty */

  opt_method_args
    : '(' opt_args ')'
    | /* empty */

  opt_args
    : /* Empty */
    | args

  args
    : args_without_last_comma
    | args_without_last_comma ','

  args_without_last_comma
    : args_without_last_comma ',' arg
    | arg

  arg
    : var ':' type
    | var ':' type ASSIGN operator

  anon_method_fields
    : anon_method_fields_without_last_comma
    | anon_method_fields_without_last_comma ','

  anon_method_fields_without_last_comma
    : anon_method_fields_without_last_comma ',' anon_method_field
    | anon_method_field

  anon_method_field
    : HAS field_name ':' opt_attributes type
    | HAS field_name ':' opt_attributes type ASSIGN operator
    | var ':' opt_attributes type
    | var ':' opt_attributes type ASSIGN operator
    | var ':'
    | var ':' ASSIGN operator

  opt_attributes
    : /* Empty */
    | attributes

  attributes
    : attributes ATTRIBUTE
    | ATTRIBUTE

  opt_statements
    : /* Empty */
    | statements

  statements
    : statements statement
    | statement

  statement
    : if_statement
    | for_statement
    | foreach_statement
    | while_statement
    | block
    | switch_statement
    | case_statement
    | default_statement
    | eval_block
    | if_require_statement
    | LAST ';'
    | NEXT ';'
    | BREAK ';'
    | RETURN ';'
    | RETURN operator ';'
    | die ';'
    | operator ';'
    | void_return_operator ';'
    | ';'
    | use_without_alias

  die
    : DIE operator
    | DIE
    | DIE basic_type operator
    | DIE basic_type
    | DIE operator ',' operator

  void_return_operator
    : warn
    | warn_level
    | PRINT operator
    | PRINT STDERR operator
    | SAY operator
    | SAY STDERR operator
    | weaken_field
    | unweaken_field
    | weaken_hash_value
    | unweaken_hash_value
    | MAKE_READ_ONLY operator
    | MAKE_FIXED_LENGTH operator
    | ENABLE_OPTIONS operator
    | DISABLE_OPTIONS operator
    | copy_fields
    | SET_LENGTH '(' operator ',' operator ')'
    | SET_CAPACITY '(' operator ',' operator ')'
    | break_point
    | push
    | unshift

  for_statement
    : FOR '(' opt_operator ';' opt_operator ';' opt_operator ')' block

  foreach_statement
    : FOR var_decl '(' array_dereference ')' block

  while_statement
    : WHILE '(' operator ')' block

  switch_statement
    : SWITCH '(' operator ')' switch_block

  switch_block
    : '{' opt_case_statements '}'
    | '{' opt_case_statements default_statement '}'

  opt_case_statements
    : /* Empty */
    | case_statements

  case_statements
    : case_statements case_statement
    | case_statement

  case_statement
    : CASE operator ':' block
    | CASE operator ':'

  default_statement
    : DEFAULT ':' block
    | DEFAULT ':'

  if_require_statement
    : IF '(' require ')' block
    | IF '(' require ')' block ELSE block

  if_statement
    : IF '(' operator ')' block else_statement
    | UNLESS '(' operator ')' block else_statement

  else_statement
    : /* NULL */
    | ELSE block
    | ELSIF '(' operator ')' block else_statement

  block
    : '{' opt_statements '}'

  eval_block
    : EVAL block

  var_decl
    : MY var ':' type
    | MY var

  var
    : VAR_NAME

  opt_operators
    : /* Empty */
    | operators

  opt_operator
    : /* Empty */
    | operator

  operator
    : var
    | EXCEPTION_VAR
    | CONSTANT
    | UNDEF
    | type_cast
    | new
    | var_decl
    | ERROR_ID
    | ERROR_NAME
    | ARGS_WIDTH
    | TRUE
    | FALSE
    | OUTMOST_CLASS_NAME
    | unary_operator
    | binary_operator
    | ternary_operator
    | assign
    | inc
    | dec
    | type_check
    | BASIC_TYPE_ID type
    | can
    | array_init
    | array_element_access
    | field_access
    | hash_value_access
    | isweak_field
    | exists_field
    | delete_field
    | isweak_hash_value
    | exists_hash_value
    | delete_hash_value
    | call_method
    | sequential
    | caller
    | keys
    | pop
    | shift
    | splice

  sequential
    : '(' operators ')'
    | '(' operators_without_last_comma ',' if_statement ',' operator ')'

  operators
    : operators_without_last_comma
    | operators_without_last_comma ','

  operators_without_last_comma
    : operators_without_last_comma ',' operator
    | operator

  unary_operator
    : '+' operator %prec PLUS
    | '-' operator %prec MINUS
    | BIT_NOT operator
    | TYPE_NAME operator
    | COMPILE_TYPE_NAME operator
    | STRING_LENGTH operator
    | DUMP operator
    | DEREFERENCE var
    | REFERENCE operator
    | NEW_STRING_LEN operator
    | COPY operator
    | IS_READ_ONLY operator
    | IS_FIXED_LENGTH operator
    | array_dereference
    | hash_dereference
    | ADDRESS operator
    | IS_OPTIONS operator
    | CAPACITY operator

  keys
    : KEYS hash_dereference
    | SCALAR keys

  array_dereference
    : '@' operator
    | '@' '{' operator '}'
    | SCALAR array_dereference

  hash_dereference
    : '%' operator
    | '%' '{' operator '}'

  inc
    : INC operator
    | operator INC

  dec
    : DEC operator
    | operator DEC

  binary_operator
    : arithmetic_operator
    | bit_operator
    | comparison_operator
    | string_concatenation
    | logical_operator
    | defined_or

  arithmetic_operator
    : operator '+' operator
    | operator '-' operator
    | operator '*' operator
    | operator DIVIDE operator
    | operator DIVIDE_UNSIGNED_INT operator
    | operator DIVIDE_UNSIGNED_LONG operator
    | operator MODULO operator
    | operator MODULO_UNSIGNED_INT operator
    | operator MODULO_UNSIGNED_LONG operator

  ternary_operator
    : operator '?' operator ':' operator

  bit_operator
    : operator BIT_XOR operator
    | operator BIT_AND operator
    | operator BIT_OR operator
    | operator BIT_SHIFT operator

  comparison_operator
    : operator NUMEQ operator
    | operator NUMNE operator
    | operator NUMGT operator
    | operator NUMGE operator
    | operator NUMLT operator
    | operator NUMLE operator
    | operator NUMERIC_CMP operator
    | operator STREQ operator
    | operator STRNE operator
    | operator STRGT operator
    | operator STRGE operator
    | operator STRLT operator
    | operator STRLE operator
    | operator STRING_CMP operator

  string_concatenation
    : operator '.' operator

  logical_operator
    : operator LOGICAL_OR operator
    | operator LOGICAL_AND operator
    | LOGICAL_NOT operator

  defined_or
    : operator DEFINED_OR operator

  type_check
    : operator ISA runtime_type
    | operator ERROR_TYPE_ISA runtime_type
    | operator IS runtime_type
    | operator ERROR_TYPE_IS runtime_type
    | operator COMPILE_TYPE_IS type

  type_cast
    : '(' type ')' operator %prec CONVERT
    | operator ARROW '(' type ')' %prec CONVERT

  can
    : operator CAN method_name
    | operator CAN CONSTANT

  assign
    : operator ASSIGN operator
    | operator SPECIAL_ASSIGN operator

  new
    : NEW basic_type
    | NEW array_type_with_length
    | anon_method

  array_init
    : '[' opt_operators ']'
    | '{' operators '}'
    | '{' '}'

  call_method
    : OUTMOST_CLASS SYMBOL_NAME '(' opt_operators  ')'
    | OUTMOST_CLASS SYMBOL_NAME
    | basic_type ARROW method_name '(' opt_operators  ')'
    | basic_type ARROW method_name
    | operator ARROW method_name '(' opt_operators ')'
    | operator ARROW method_name
    | operator ARROW '(' opt_operators ')'

  array_element_access
    : operator ARROW '[' operator ']'
    | array_element_access '[' operator ']'
    | field_access '[' operator ']'
    | hash_value_access '[' operator ']'

  field_access
    : operator ARROW '{' field_name '}'
    | array_element_access '{' field_name '}'
    | field_access '{' field_name '}'
    | hash_value_access '{' field_name '}'

  hash_value_access
    : operator ARROW '{' operator '}'
    | array_element_access '{' operator '}'
    | field_access '{' operator '}'
    | hash_value_access '{' operator '}'

  field_access_from_var
    : var ARROW '{' field_name '}'

  weaken_field
    : WEAKEN field_access_from_var

  unweaken_field
    : UNWEAKEN field_access_from_var

  isweak_field
    : ISWEAK field_access_from_var

  exists_field
    : EXISTS field_access_from_var

  delete_field
    : DELETE field_access_from_var

  hash_value_access_from_var
    : var ARROW '{' operator '}'

  weaken_hash_value
    : WEAKEN hash_value_access_from_var

  unweaken_hash_value
    : UNWEAKEN hash_value_access_from_var

  isweak_hash_value
    : ISWEAK hash_value_access_from_var

  exists_hash_value
    : EXISTS hash_value_access_from_var

  delete_hash_value
    : DELETE hash_value_access_from_var

  warn
    : WARN operator
    | WARN

  warn_level
    : WARN_LEVEL operator ',' operator

  copy_fields
    : COPY_FIELDS operator ',' operator ',' type

  caller
    : CALLER
    | CALLER operator

  break_point
    : BREAK_POINT

  push
    : PUSH '(' array_dereference ',' operators ')'
    | PUSH array_dereference ',' operators

  pop
    : POP array_dereference
    | POP '(' array_dereference ')'

  unshift
    : UNSHIFT '(' array_dereference ',' operators ')'
    | UNSHIFT array_dereference ',' operators

  shift
    : SHIFT array_dereference
    | SHIFT '(' array_dereference ')'

  splice
    : SPLICE '(' array_dereference ',' operator ')'
    | SPLICE '(' array_dereference ',' operator ',' operator ')'
    | SPLICE '(' array_dereference ',' operator ',' operator ',' operators ')'

=head2 Grammer Token

These are tokens for L<grammer/"Grammer">.

=begin html

<table>
  <tr>
    <th>Tokens</td><th>Token Values</th>
  </tr>
  <tr>
    <td>ADDRESS</td><td>address</td>
  </tr>
  <tr>
    <td>ALIAS</td><td>alias</td>
  </tr>
  <tr>
    <td>ALLOW</td><td>allow</td>
  </tr>
  <tr>
    <td>ARROW</td><td>-></td>
  </tr>
  <tr>
    <td>AS</td><td>as</td>
  </tr>
  <tr>
    <td>ASSIGN</td><td>=</td>
  </tr>
  <tr>
    <td>ATTRIBUTE</td><td>An attribute name</td>
  </tr>
  <tr>
    <td>BIT_AND</td><td>&</td>
  </tr>
  <tr>
    <td>BASIC_TYPE_ID</td><td>basic_type_id</td>
  </tr>
  <tr>
    <td>BREAK_POINT</td><td>break_point</td>
  </tr>
  <tr>
    <td>BIT_NOT</td><td>~</td>
  </tr>
  <tr>
    <td>BIT_OR</td><td>|</td>
  </tr>
  <tr>
    <td>BIT_XOR</td><td>^</td>
  </tr>
  <tr>
    <td>BREAK</td><td>break</td>
  </tr>
  <tr>
    <td>BYTE</td><td>byte</td>
  </tr>
  <tr>
    <td>CAPACITY</td><td>capacity</td>
  </tr>
  <tr>
    <td>CALLER</td><td>caller</td>
  </tr>
  <tr>
    <td>CASE</td><td>case</td>
  </tr>
  <tr>
    <td>CLASS</td><td>class</td>
  </tr>
  <tr>
    <td>VAR_NAME</td><td>A variable name</td>
  </tr>
  <tr>
    <td>COMPILE_TYPE_NAME</td><td>compile_type_name</td>
  </tr>
  <tr>
    <td>CONSTANT</td><td>A literal</td>
  </tr>
  <tr>
    <td>CONVERT</td><td>(TYPE_NAME)</td>
  </tr>
  <tr>
    <td>COPY</td><td>copy</td>
  </tr>
  <tr>
    <td>COPY_FIELDS</td><td>copy_fields</td>
  </tr>
  <tr>
    <td>OUTMOST_CLASS</td><td>&</td>
  </tr>
  <tr>
    <td>OUTMOST_CLASS_NAME</td><td>__PACKAGE__</td>
  </tr>
  <tr>
    <td>DEC</td><td>--</td>
  </tr>
  <tr>
    <td>DEFAULT</td><td>default</td>
  </tr>
  <tr>
    <td>DELETE</td><td>delete</td>
  </tr>
  <tr>
    <td>DEREFERENCE</td><td>$</td>
  </tr>
  <tr>
    <td>DIAG</td><td>diag</td>
  </tr>
  <tr>
    <td>DIE</td><td>die</td>
  </tr>
  <tr>
    <td>DISABLE_OPTIONS</td><td>disable_options</td>
  </tr>
  <tr>
    <td>DIVIDE</td><td>/</td>
  </tr>
  <tr>
    <td>DIVIDE_UNSIGNED_INT</td><td>div_uint</td>
  </tr>
  <tr>
    <td>DIVIDE_UNSIGNED_LONG</td><td>div_ulong</td>
  </tr>
  <tr>
    <td>DOUBLE</td><td>double</td>
  </tr>
  <tr>
    <td>DUMP</td><td>dump</td>
  </tr>
  <tr>
    <td>ELEMENT</td><td>element</td>
  </tr>
  <tr>
    <td>ELSE</td><td>else</td>
  </tr>
  <tr>
    <td>ELSIF</td><td>elsif</td>
  </tr>
  <tr>
    <td>ENABLE_OPTIONS</td><td>enable_options</td>
  </tr>
  <tr>
    <td>END_OF_FILE</td><td>The end of the file</td>
  </tr>
  <tr>
    <td>ENUM</td><td>enum</td>
  </tr>
  <tr>
    <td>EVAL_ERROR_ID</td><td>error_id</td>
  </tr>
  <tr>
    <td>EVAL_ERROR_NAME</td><td>error_name</td>
  </tr>
  <tr>
    <td>EXTENDS</td><td>extends</td>
  </tr>
  <tr>
    <td>EVAL</td><td>eval</td>
  </tr>
  <tr>
    <td>EXCEPTION_VAR</td><td>$@</td>
  </tr>
  <tr>
    <td>EXISTS</td><td>exists</td>
  </tr>
  <tr>
    <td>FATCAMMA</td><td>=></td>
  </tr>
  <tr>
    <td>FLOAT</td><td>float</td>
  </tr>
  <tr>
    <td>FOR</td><td>for</td>
  </tr>
  <tr>
    <td>GET</td><td>get</td>
  </tr>
  <tr>
    <td>HAS</td><td>has</td>
  </tr>
  <tr>
    <td>CAN</td><td>can</td>
  </tr>
  <tr>
    <td>IF</td><td>if</td>
  </tr>
  <tr>
    <td>INTERFACE</td><td>interface</td>
  </tr>
  <tr>
    <td>INC</td><td>++</td>
  </tr>
  <tr>
    <td>INIT</td><td>INIT</td>
  </tr>
  <tr>
    <td>INT</td><td>int</td>
  </tr>
  <tr>
    <td>ISA</td><td>isa</td>
  </tr>
  <tr>
    <td>ISWEAK</td><td>isweak</td>
  </tr>
  <tr>
    <td>IS</td><td>is</td>
  </tr>
  <tr>
    <td>IS_OPTIONS</td><td>is_options</td>
  </tr>
  <tr>
    <td>IS_FIXED_LENGTH</td><td>is_fixed_length</td>
  </tr>
  <tr>
    <td>IS_READ_ONLY</td><td>is_read_only</td>
  </tr>
  <tr>
    <td>KEYS</td><td>keys</td>
  </tr>
  <tr>
    <td>LAST</td><td>last</td>
  </tr>
  <tr>
    <td>LENGTH</td><td>length</td>
  </tr>
  <tr>
    <td>LOGICAL_AND</td><td>&&</td>
  </tr>
  <tr>
    <td>LOGICAL_NOT</td><td>!</td>
  </tr>
  <tr>
    <td>LOGICAL_OR</td><td>||</td>
  </tr>
  <tr>
    <td>DEFINED_OR</td><td>//</td>
  </tr>
  <tr>
    <td>LONG</td><td>long</td>
  </tr>
  <tr>
    <td>MAKE_FIXED_LENGTH</td><td>make_fixed_length</td>
  </tr>
  <tr>
    <td>MAKE_READ_ONLY</td><td>make_read_only</td>
  </tr>
  <tr>
    <td>METHOD</td><td>method</td>
  </tr>
  <tr>
    <td>MINUS</td><td>-</td>
  </tr>
  <tr>
    <td>MUTABLE</td><td>mutable</td>
  </tr>
  <tr>
    <td>MY</td><td>my</td>
  </tr>
  <tr>
    <td>NEW</td><td>new</td>
  </tr>
  <tr>
    <td>NEW_STRING_LEN</td><td>new_string_len</td>
  </tr>
  <tr>
    <td>OF</td><td>of</td>
  </tr>
  <tr>
    <td>NEXT</td><td>next</td>
  </tr>
  <tr>
    <td>NUMEQ</td><td>==</td>
  </tr>
  <tr>
    <td>NUMERIC_CMP</td><td>&lt;=&gt;</td>
  </tr>
  <tr>
    <td>NUMGE</td><td>&gt;=</td>
  </tr>
  <tr>
    <td>NUMGT</td><td>&gt;</td>
  </tr>
  <tr>
    <td>NUMLE</td><td>&lt;=</td>
  </tr>
  <tr>
    <td>NUMLT</td><td>&lt;</td>
  </tr>
  <tr>
    <td>NUMNE</td><td>!=</td>
  </tr>
  <tr>
    <td>OBJECT</td><td>object</td>
  </tr>
  <tr>
    <td>OUR</td><td>our</td>
  </tr>
  <tr>
    <td>PLUS</td><td>+</td>
  </tr>
  <tr>
    <td>POP</td><td>pop</td>
  </tr>
  <tr>
    <td>PRINT</td><td>print</td>
  </tr>
  <tr>
    <td>PUSH</td><td>push</td>
  </tr>
  <tr>
    <td>REF</td><td>\</td>
  </tr>
  <tr>
    <td>TYPE_NAME</td><td>type_name</td>
  </tr>
  <tr>
    <td>MODULO</td><td>%</td>
  </tr>
  <tr>
    <td>MODULO_UNSIGNED_INT</td><td>mod_uint</td>
  </tr>
  <tr>
    <td>MODULO_UNSIGNED_LONG</td><td>mod_ulong</td>
  </tr>
  <tr>
    <td>REQUIRE</td><td>require</td>
  </tr>
  <tr>
    <td>RETURN</td><td>return</td>
  </tr>
  <tr>
    <td>RO</td><td>ro</td>
  </tr>
  <tr>
    <td>RW</td><td>rw</td>
  </tr>
  <tr>
    <td>SAY</td><td>say</td>
  </tr>
  <tr>
    <td>SCALAR</td><td>scalar</td>
  </tr>
  <tr>
    <td>SET</td><td>set</td>
  </tr>
  <tr>
    <td>SET_CAPACITY</td><td>set_capacity</td>
  </tr>
  <tr>
    <td>SET_LENGTH</td><td>set_length</td>
  </tr>
  <tr>
    <td>SHIFT</td><td>shift</td>
  </tr>
  <tr>
    <td>BIT_SHIFT</td><td>&lt;&lt;<br>&gt;&gt;<br>&gt;&gt;&gt;</td>
  </tr>
  <tr>
    <td>SHORT</td><td>short</td>
  </tr>
  <tr>
    <td>SPECIAL_ASSIGN</td><td>+=<br>-=<br>*=<br>/=<br>&=<br>|=<br>^=<br>%=<br>&lt;&lt;=<br>&gt;&gt;=<br>&gt;&gt;&gt;=<br>.=</td>
  </tr>
  <tr>
    <td>SPLICE</td><td>splice</td>
  </tr>
  <tr>
    <td>SRING_CMP</td><td>cmp</td>
  </tr>
  <tr>
    <td>STDERR</td><td>STDERR</td>
  </tr>
  <tr>
    <td>STREQ</td><td>eq</td>
  </tr>
  <tr>
    <td>STRGE</td><td>ge</td>
  </tr>
  <tr>
    <td>STRGT</td><td>gt</td>
  </tr>
  <tr>
    <td>STRING</td><td>string</td>
  </tr>
  <tr>
    <td>STRLE</td><td>le</td>
  </tr>
  <tr>
    <td>STRLT</td><td>lt</td>
  </tr>
  <tr>
    <td>STRNE</td><td>ne</td>
  </tr>
  <tr>
    <td>SYMBOL_NAME</td><td>A symbol name</td>
  </tr>
  <tr>
    <td>SWITCH</td><td>switch</td>
  </tr>
  <tr>
    <td>UNDEF</td><td>undef</td>
  </tr>
  <tr>
    <td>UNLESS</td><td>unless</td>
  </tr>
  <tr>
    <td>UNSHIFT</td><td>unshift</td>
  </tr>
  <tr>
    <td>UNWEAKEN</td><td>unweaken</td>
  </tr>
  <tr>
    <td>USE</td><td>use</td>
  </tr>
  <tr>
    <td>VAR</td><td>var</td>
  </tr>
  <tr>
    <td>VERSION</td><td>version</td>
  </tr>
  <tr>
    <td>VERSION_FROM</td><td>version_from</td>
  </tr>
  <tr>
    <td>VOID</td><td>void</td>
  </tr>
  <tr>
    <td>WARN</td><td>warn</td>
  </tr>
  <tr>
    <td>WARN_LEVEL</td><td>warn_level</td>
  </tr>
  <tr>
    <td>WEAKEN</td><td>weaken</td>
  </tr>
  <tr>
    <td>WHILE</td><td>while</td>
  </tr>
  <tr>
    <td>WO</td><td>wo</td>
  </tr>
</table>

=end html

=head2 Operator Precidence

The operator precidence in the SPVM language is described using L<GNU Bison|https://en.wikipedia.org/wiki/GNU_Bison> syntax.

The bottom is the highest precidence and the top is the lowest precidence.
  
  %left <opval> ',' FATCAMMA
  %right <opval> ASSIGN SPECIAL_ASSIGN
  %right <oval> '?' ':'
  %left <opval> LOGICAL_OR DEFINED_OR
  %left <opval> LOGICAL_AND
  %left <opval> BIT_OR BIT_XOR
  %left <opval> BIT_AND
  %nonassoc <opval> NUMEQ NUMNE STREQ STRNE
  %nonassoc <opval> NUMGT NUMGE NUMLT NUMLE STRGT STRGE STRLT STRLE ISA ERROR_TYPE_ISA IS ERROR_TYPE_IS COMPILE_TYPE_IS NUMERIC_CMP STRING_CMP CAN
  %left <opval> BIT_SHIFT
  %left <opval> '+' '-' '.'
  %left <opval> '*' DIVIDE DIVIDE_UNSIGNED_INT DIVIDE_UNSIGNED_LONG MODULO  MODULO_UNSIGNED_INT MODULO_UNSIGNED_LONG
  %right <opval> LOGICAL_NOT BIT_NOT '@' '%' REFERENCE DEREFERENCE PLUS MINUS CONVERT SCALAR STRING_LENGTH ISWEAK TYPE_NAME COMPILE_TYPE_NAME DUMP NEW_STRING_LEN IS_READ_ONLY IS_FIXED_LENGTH COPY ADDRESS IS_OPTIONS CAPACITY CALLER KEYS POP SHIFT
  %nonassoc <opval> INC DEC
  %left <opval> ARROW
  %nonassoc <opval> ')'
  %left <opval> '('
  %left <opval> '[' '{'

The operator precidence can be increased using C<()>.

  #  a * b is calculated at first
  a * b + c
  
  # b + c is calculated at first
  a * (b + c)

=head1 See Also

=over 2

=item * L<SPVM::Document::Language::Tokenization>

=item * L<SPVM::Document::Language>

=item * L<SPVM::Document>

=back

=head1 Copyright & License

Copyright (c) 2023 Yuki Kimoto

MIT License
