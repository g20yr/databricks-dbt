{#
  Unity Catalog managed Delta tables (default table type on Databricks).
  Use at the top of a model: {{ delta_managed(incremental=true, unique_key='id') }}
#}
{% macro delta_managed(incremental=false, unique_key=none, partition_by=none, tags=none) %}
    {% set model_config = {
        'file_format': 'delta',
        'on_schema_change': 'append_new_columns',
    } %}

    {% if incremental %}
        {% do model_config.update({
            'materialized': 'incremental',
            'incremental_strategy': 'merge',
        }) %}
        {% if unique_key is not none %}
            {% do model_config.update({'unique_key': unique_key}) %}
        {% endif %}
    {% else %}
        {% do model_config.update({'materialized': 'table'}) %}
    {% endif %}

    {% if partition_by is not none %}
        {% do model_config.update({'partition_by': partition_by}) %}
    {% endif %}

    {% if tags is not none %}
        {% do model_config.update({'tags': tags}) %}
    {% endif %}

    {{ return(model_config) }}
{% endmacro %}

{% macro watermark_filter(timestamp_column, default_timestamp='1900-01-01T00:00:00') %}
    {% if is_incremental() %}
        and {{ timestamp_column }} > (
            select coalesce(max({{ timestamp_column }}), cast('{{ default_timestamp }}' as timestamp))
            from {{ this }}
        )
    {% endif %}
{% endmacro %}