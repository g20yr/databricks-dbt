{#
  Set Delta table properties (auto-optimize, log retention, column mapping, etc.).
  Example:
    dbt run-operation set_delta_tblproperties --args '{"relation":"dim_store","properties":{"delta.autoOptimize.optimizeWrite":"true"}}'
#}
{% macro set_delta_tblproperties(relation=this, properties=none) %}
    {% if properties is none or properties | length == 0 %}
        {% do log('set_delta_tblproperties: no properties provided', info=true) %}
        {{ return('') }}
    {% endif %}

    {% set pairs = [] %}
    {% for key, value in properties.items() %}
        {% set rendered_value = value if value is string else value | string %}
        {% do pairs.append("'" ~ key ~ "' = '" ~ rendered_value ~ "'") %}
    {% endfor %}

    {% set sql %}
        alter table {{ relation }}
        set tblproperties ( {{ pairs | join(', ') }} )
    {% endset %}

    {% if maintenance_dry_run() %}
        {% do log('[dry_run] ' ~ sql, info=true) %}
        {{ return('') }}
    {% endif %}

    {% call statement('delta_tblproperties_' ~ relation.identifier, fetch_result=false) %}
        {{ sql }}
    {% endcall %}
    {% do log('TBLPROPERTIES updated: ' ~ relation, info=true) %}
{% endmacro %}


{% macro enable_delta_auto_optimize(relation=this) %}
    {{ set_delta_tblproperties(
        relation,
        {
            'delta.autoOptimize.optimizeWrite': 'true',
            'delta.autoOptimize.autoCompact': 'true',
        },
    ) }}
{% endmacro %}