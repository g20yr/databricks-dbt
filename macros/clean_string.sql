{% macro clean_string(column_expr, null_sentinels=none) %}
    {%- set sentinels = null_sentinels if null_sentinels is not none else ['', 'null', 'n/a', 'na', 'unknown'] -%}
    case
        when {{ column_expr }} is null then null
        when lower(trim(cast({{ column_expr }} as string))) in (
            {%- for value in sentinels -%}
                '{{ value | lower }}'{% if not loop.last %}, {% endif %}
            {%- endfor -%}
        ) then null
        else trim(cast({{ column_expr }} as string))
    end
{% endmacro %}


{% macro normalize_upper(column_expr) %}
    upper({{ clean_string(column_expr) }})
{% endmacro %}