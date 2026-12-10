{% macro active_row_filter(active_column='is_active', treat_null_as_active=true) %}
    {%- if treat_null_as_active -%}
        and coalesce({{ active_column }}, true)
    {%- else -%}
        and {{ active_column }}
    {%- endif -%}
{% endmacro %}


{% macro effective_date_filter(
    as_of_column='business_date',
    valid_from='valid_from',
    valid_to='valid_to'
) %}
    and {{ as_of_column }} >= coalesce({{ valid_from }}, date '1900-01-01')
    and {{ as_of_column }} < coalesce({{ valid_to }}, date '9999-12-31')
{% endmacro %}