{#
  Drops all Unity Catalog schemas matching DBT_DEV_SANDBOX_SCHEMA prefix.
  Run: dbt run-operation cleanup_dev_sandbox_schemas --target dev_sandbox
#}
{% macro cleanup_dev_sandbox_schemas(dry_run=false) %}
    {% if not execute %}
        {{ return('') }}
    {% endif %}

    {% set catalog = target.catalog %}
    {% set prefix = sandbox_schema_prefix() %}
    {% set show_sql %}
        show schemas in {{ catalog }} like '{{ prefix }}%'
    {% endset %}
    {% set schemas = run_query(show_sql) %}

    {% if schemas | length == 0 %}
        {% do log('No dev sandbox schemas matched prefix: ' ~ prefix, info=true) %}
    {% endif %}

    {% for row in schemas %}
        {% set schema_name = row[0] %}
        {% if dry_run %}
            {% do log('[dry_run] would drop ' ~ catalog ~ '.' ~ schema_name, info=true) %}
        {% else %}
            {% set drop_sql %}
                drop schema if exists {{ catalog }}.`{{ schema_name }}` cascade
            {% endset %}
            {% do run_query(drop_sql) %}
            {% do log('Dropped schema ' ~ catalog ~ '.' ~ schema_name, info=true) %}
        {% endif %}
    {% endfor %}
{% endmacro %}