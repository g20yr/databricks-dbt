{#
  Run OPTIMIZE (+ optional ZORDER), ANALYZE, and VACUUM for one relation.
  Batch by tag: run_delta_maintenance_by_tag (see delta_maintenance_by_tag.sql).
#}
{% macro run_delta_maintenance(
    relation=this,
    zorder_columns=none,
    where_predicate=none,
    retain_hours=none,
    run_analyze=true,
    run_vacuum=true,
    run_optimize=true
) %}
    {% if not execute %}
        {{ return('') }}
    {% endif %}

    {% do log('Delta maintenance start: ' ~ relation, info=true) %}

    {% if run_optimize %}
        {{ optimize_delta(relation, zorder_columns, where_predicate) }}
    {% endif %}
    {% if run_analyze %}
        {{ analyze_delta(relation) }}
    {% endif %}
    {% if run_vacuum %}
        {{ vacuum_delta(relation, retain_hours) }}
    {% endif %}

    {% if var('delta_maintenance_log_detail', false) %}
        {{ log_delta_detail(relation) }}
    {% endif %}

    {% do log('Delta maintenance finished: ' ~ relation, info=true) %}
{% endmacro %}