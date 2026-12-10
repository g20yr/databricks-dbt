{#
  Collect column stats for the Databricks SQL optimizer.
#}
{% macro analyze_delta(relation=this, for_all_columns=true) %}
    {% if skip_delta_analyze() %}
        {% do log('Skipping ANALYZE (skip_delta_analyze)', info=true) %}
        {{ return('') }}
    {% endif %}

    {% set sql %}
        analyze table {{ relation }}
        {% if for_all_columns %}
            compute statistics for all columns
        {% else %}
            compute statistics
        {% endif %}
    {% endset %}

    {% if maintenance_dry_run() %}
        {% do log('[dry_run] ' ~ sql, info=true) %}
        {{ return('') }}
    {% endif %}

    {% call statement('delta_analyze_' ~ relation.identifier, fetch_result=false) %}
        {{ sql }}
    {% endcall %}
    {% do log('ANALYZE complete: ' ~ relation, info=true) %}
{% endmacro %}