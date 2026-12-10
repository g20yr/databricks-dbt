{#
  Run maintenance for all models with a tag (default: delta_maintenance).
  iceberg-utils-style batch pattern using graph.nodes.

  dbt run-operation run_delta_maintenance_by_tag
  dbt run-operation run_delta_maintenance_by_tag --args '{"maintenance_tag": "delta_maintenance", "retain_hours": 168}'
#}
{% macro run_delta_maintenance_by_tag(
    maintenance_tag='delta_maintenance',
    retain_hours=none,
    run_analyze=true,
    run_vacuum=true,
    run_optimize=true
) %}
    {% if not execute %}
        {{ return('') }}
    {% endif %}

    {% for node in graph.nodes.values() if node.resource_type == 'model' %}
        {% if maintenance_tag in node.tags %}
            {% set model_ref = ref(node.name) %}
            {% set zorder = node.config.get('zorder', none) %}
            {% set zorder_cols = none %}
            {% if zorder is string %}
                {% set zorder_cols = [zorder] %}
            {% elif zorder is sequence %}
                {% set zorder_cols = zorder %}
            {% endif %}
            {% do log('Maintaining model ' ~ node.name ~ ' (tag=' ~ maintenance_tag ~ ')', info=true) %}
            {{ run_delta_maintenance(
                model_ref,
                zorder_cols,
                none,
                retain_hours,
                run_analyze,
                run_vacuum,
                run_optimize,
            ) }}
        {% endif %}
    {% endfor %}

    {% do log('Delta maintenance by tag complete (tag=' ~ maintenance_tag ~ ').', info=true) %}
{% endmacro %}