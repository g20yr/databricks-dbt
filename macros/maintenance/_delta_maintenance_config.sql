{#
  Shared flags for Delta maintenance macros (optimize / vacuum / analyze).
  Patterns inspired by dbt-databricks optimize.sql and community run-operation batches.
#}
{% macro skip_delta_optimize() %}
    {{ return(
        var('databricks_skip_optimize', 'false') | lower == 'true'
        or var('DATABRICKS_SKIP_OPTIMIZE', 'false') | lower == 'true'
        or var('skip_delta_optimize', false)
    ) }}
{% endmacro %}


{% macro skip_delta_vacuum() %}
    {{ return(
        var('skip_delta_vacuum', false)
        or var('databricks_skip_vacuum', false)
    ) }}
{% endmacro %}


{% macro skip_delta_analyze() %}
    {{ return(var('skip_delta_analyze', false)) }}
{% endmacro %}


{% macro default_vacuum_retain_hours() %}
    {{ return(var('delta_vacuum_retain_hours', 168) | int) }}
{% endmacro %}


{% macro maintenance_dry_run() %}
    {{ return(var('delta_maintenance_dry_run', false)) }}
{% endmacro %}


{% macro resolve_zorder_columns(relation) %}
    {% if not execute %}
        {{ return(none) }}
    {% endif %}
    {% set relation_id = relation.identifier if relation.identifier is defined else none %}
    {% for candidate in graph.nodes.values() if candidate.resource_type == 'model' %}
        {% set alias = candidate.alias if candidate.alias else candidate.name %}
        {% if relation_id and alias == relation_id %}
            {% set z = candidate.config.get('zorder', none) %}
            {% if z is string %}
                {{ return([z]) }}
            {% elif z is sequence %}
                {{ return(z) }}
            {% endif %}
        {% endif %}
    {% endfor %}
    {{ return(none) }}
{% endmacro %}