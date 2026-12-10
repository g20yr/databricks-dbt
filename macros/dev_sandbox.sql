{#
  Dev sandbox routing: isolated UC schemas for local builds/tests (weekly cleanup).
  Enable with target dev_sandbox or --vars '{"use_sandbox_schema": true}' on dev/oauth.
#}
{% macro sandbox_schema_prefix() %}
    {{ return(env_var('DBT_DEV_SANDBOX_SCHEMA', 'dev_sandbox')) }}
{% endmacro %}


{% macro use_sandbox_schema() %}
    {% set enabled = var('use_sandbox_schema', false) %}
    {% set sandbox_targets = ['dev_sandbox'] %}
    {{ return(enabled or target.name in sandbox_targets) }}
{% endmacro %}


{% macro sandbox_schema_for(layer_name) %}
    {% set prefix = sandbox_schema_prefix() %}
  {%- if layer_name is none or layer_name | trim == '' -%}
        {{ prefix }}
    {%- else -%}
        {{ prefix ~ '_' ~ (layer_name | trim) }}
    {%- endif -%}
{% endmacro %}