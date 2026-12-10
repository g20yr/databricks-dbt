{#
  OPTIMIZE Delta tables; optional ZORDER BY and WHERE predicate.
  Complements dbt-databricks automatic optimize when model config.zorder is set.
  Manual: dbt run-operation optimize_delta --args '{"relation": "fct_pos_sales"}'
#}
{% macro optimize_delta(relation=this, zorder_columns=none, where_predicate=none) %}
    {% if skip_delta_optimize() %}
        {% do log('Skipping OPTIMIZE (skip_delta_optimize)', info=true) %}
        {{ return('') }}
    {% endif %}

    {% set cols = zorder_columns if zorder_columns is not none else resolve_zorder_columns(relation) %}
    {% set sql %}
        optimize {{ relation }}
        {% if where_predicate is not none and (where_predicate | trim) != '' %}
            where {{ where_predicate }}
        {% endif %}
        {% if cols is not none and cols | length > 0 %}
            zorder by (
                {%- for col in cols -%}
                    {{ col }}{% if not loop.last %}, {% endif %}
                {%- endfor -%}
            )
        {% endif %}
    {% endset %}

    {% if maintenance_dry_run() %}
        {% do log('[dry_run] ' ~ sql, info=true) %}
        {{ return('') }}
    {% endif %}

    {% call statement('delta_optimize_' ~ relation.identifier, fetch_result=false) %}
        {{ sql }}
    {% endcall %}
    {% do log('OPTIMIZE complete: ' ~ relation, info=true) %}
{% endmacro %}