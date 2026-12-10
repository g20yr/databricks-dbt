{% macro audit_columns() %}
    cast(current_timestamp() as timestamp) as _loaded_at,
    '{{ env_var("DBT_RUN_ID", "manual") }}' as _run_id
{% endmacro %}


{% macro record_updated_at(source_column) %}
    cast({{ source_column }} as timestamp) as updated_at,
    {{ audit_columns() }}
{% endmacro %}