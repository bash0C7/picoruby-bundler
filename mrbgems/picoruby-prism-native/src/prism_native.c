#include <string.h>
#include <mruby.h>
#include <mruby/array.h>
#include <mruby/string.h>

#include "prism/buffer.h"
#include "prism/errors_format.h"
#include "prism/serialize.h"
#include "prism/string_query.h"
#include "prism/version.h"

extern MRC_THREAD_LOCAL mrb_state *global_mrb;

typedef void (*serialize_fn)(pm_buffer_t *buffer, const uint8_t *source, size_t size, const char *data);

static mrb_value
terminated_copy(mrb_state *mrb, mrb_value str)
{
  return mrb_str_new(mrb, RSTRING_PTR(str), RSTRING_LEN(str));
}

static mrb_value
buffer_string(mrb_state *mrb, pm_buffer_t *buffer)
{
  return mrb_str_new(mrb, pm_buffer_value(buffer), pm_buffer_length(buffer));
}

static mrb_value
serialize(mrb_state *mrb, serialize_fn fn)
{
  mrb_value source, options;
  mrb_get_args(mrb, "SS", &source, &options);
  source = terminated_copy(mrb, source);
  options = terminated_copy(mrb, options);

  mrb_state *saved = global_mrb;
  global_mrb = mrb;
  pm_buffer_t *buffer = pm_buffer_new();
  fn(buffer, (const uint8_t *)RSTRING_PTR(source), (size_t)RSTRING_LEN(source), RSTRING_PTR(options));
  mrb_value result = buffer_string(mrb, buffer);
  pm_buffer_free(buffer);
  global_mrb = saved;
  return result;
}

static mrb_value
prism_native_version(mrb_state *mrb, mrb_value self)
{
  return mrb_str_new_cstr(mrb, pm_version());
}

static mrb_value
prism_native_parse(mrb_state *mrb, mrb_value self)
{
  return serialize(mrb, pm_serialize_parse);
}

static mrb_value
prism_native_parse_comments(mrb_state *mrb, mrb_value self)
{
  return serialize(mrb, pm_serialize_parse_comments);
}

static mrb_value
prism_native_lex(mrb_state *mrb, mrb_value self)
{
  return serialize(mrb, pm_serialize_lex);
}

static mrb_value
prism_native_parse_lex(mrb_state *mrb, mrb_value self)
{
  return serialize(mrb, pm_serialize_parse_lex);
}

static mrb_value
prism_native_parse_success_p(mrb_state *mrb, mrb_value self)
{
  mrb_value source, options;
  mrb_get_args(mrb, "SS", &source, &options);
  source = terminated_copy(mrb, source);
  options = terminated_copy(mrb, options);

  mrb_state *saved = global_mrb;
  global_mrb = mrb;
  bool success = pm_serialize_parse_success_p((const uint8_t *)RSTRING_PTR(source), (size_t)RSTRING_LEN(source), RSTRING_PTR(options));
  global_mrb = saved;
  return mrb_bool_value(success);
}

static mrb_value
prism_native_parse_errors_format(mrb_state *mrb, mrb_value self)
{
  mrb_value source, options;
  mrb_int format;
  mrb_get_args(mrb, "SSi", &source, &options, &format);
  source = terminated_copy(mrb, source);
  options = terminated_copy(mrb, options);

  mrb_state *saved = global_mrb;
  global_mrb = mrb;
  pm_buffer_t *buffer = pm_buffer_new();
  int8_t level = pm_serialize_parse_errors_format(buffer, (const uint8_t *)RSTRING_PTR(source), (size_t)RSTRING_LEN(source), RSTRING_PTR(options), (pm_errors_format_type_t)format);
  mrb_value result = mrb_ary_new_capa(mrb, 2);
  mrb_ary_push(mrb, result, mrb_fixnum_value(level));
  mrb_ary_push(mrb, result, buffer_string(mrb, buffer));
  pm_buffer_free(buffer);
  global_mrb = saved;
  return result;
}

static mrb_value
prism_native_string_query(mrb_state *mrb, mrb_value self)
{
  mrb_sym kind;
  mrb_value string;
  const char *encoding_name;
  mrb_get_args(mrb, "nSz", &kind, &string, &encoding_name);
  string = terminated_copy(mrb, string);

  const uint8_t *source = (const uint8_t *)RSTRING_PTR(string);
  size_t length = (size_t)RSTRING_LEN(string);
  pm_string_query_t result;

  if (kind == mrb_intern_lit(mrb, "local")) {
    result = pm_string_query_local(source, length, encoding_name);
  }
  else if (kind == mrb_intern_lit(mrb, "constant")) {
    result = pm_string_query_constant(source, length, encoding_name);
  }
  else if (kind == mrb_intern_lit(mrb, "method_name")) {
    result = pm_string_query_method_name(source, length, encoding_name);
  }
  else if (kind == mrb_intern_lit(mrb, "keyword")) {
    result = pm_string_query_keyword(source, length, encoding_name);
  }
  else {
    mrb_raise(mrb, E_ARGUMENT_ERROR, "unknown string query kind");
  }
  return mrb_fixnum_value((mrb_int)result);
}

void
mrb_picoruby_prism_native_gem_init(mrb_state *mrb)
{
  struct RClass *module = mrb_define_module(mrb, "PrismNative");
  mrb_define_module_function(mrb, module, "version", prism_native_version, MRB_ARGS_NONE());
  mrb_define_module_function(mrb, module, "parse", prism_native_parse, MRB_ARGS_REQ(2));
  mrb_define_module_function(mrb, module, "parse_comments", prism_native_parse_comments, MRB_ARGS_REQ(2));
  mrb_define_module_function(mrb, module, "lex", prism_native_lex, MRB_ARGS_REQ(2));
  mrb_define_module_function(mrb, module, "parse_lex", prism_native_parse_lex, MRB_ARGS_REQ(2));
  mrb_define_module_function(mrb, module, "parse_success?", prism_native_parse_success_p, MRB_ARGS_REQ(2));
  mrb_define_module_function(mrb, module, "parse_errors_format", prism_native_parse_errors_format, MRB_ARGS_REQ(3));
  mrb_define_module_function(mrb, module, "string_query", prism_native_string_query, MRB_ARGS_REQ(3));
}

void
mrb_picoruby_prism_native_gem_final(mrb_state *mrb)
{
}
