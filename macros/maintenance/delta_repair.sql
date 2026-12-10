{#
  REPAIR TABLE for Delta — reconcile metastore/partition metadata after external changes.
  Use only when needed (not part of routine maintenance).
#}
{% macro repair_delta_table(relation=this) %}
    {% set sql %}
        repair table {{ relation }}
    {% endset %}

    {% if maintenance_dry_run() %}
        {% do log('[dry_run] ' ~ sql, info=true) %}
        {{ return('') }}
    {% endif %}

    {% call statement('delta_repair_' ~ relation.identifier, fetch_result=false) %}
        {{ sql }}
    {% endcall %}
    {% do log('REPAIR TABLE complete: ' ~ relation, info=true) %}
{% endmacro %}