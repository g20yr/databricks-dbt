{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if use_sandbox_schema() -%}
        {{ sandbox_schema_for(custom_schema_name) }}
    {%- elif custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}