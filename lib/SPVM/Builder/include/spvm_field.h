// Copyright (c) 2023 Yuki Kimoto
// MIT License

#ifndef SPVM_FIELD_H
#define SPVM_FIELD_H

#include "spvm_typedecl.h"

struct spvm_field {
  SPVM_OP* op_field;
  SPVM_OP* op_name;
  SPVM_OP* op_anon_method_field_default;
  SPVM_TYPE* anon_method_field_cast_type;
  const char* name;
  const char* abs_name;
  SPVM_TYPE* type;
  SPVM_BASIC_TYPE* current_basic_type;
  SPVM_OP* op_getter;
  SPVM_OP* op_setter;
  SPVM_FIELD* exists_field;
  int32_t index;
  int32_t offset;
  int32_t order;
  int8_t is_anon_method_field;
  int8_t has_setter;
  int8_t has_getter;
  int8_t access_control_type;
  int8_t need_var_decl_in_anon_method;
  int8_t is_parent_field;
  int8_t is_virtual;
  int8_t exists_bit;
  int8_t enable_anon_method_field_cast_type_inference;
};

SPVM_FIELD* SPVM_FIELD_new(SPVM_COMPILER* compiler);

#endif
