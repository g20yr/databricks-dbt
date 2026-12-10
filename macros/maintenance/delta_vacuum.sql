{#
  VACUUM Delta tables (removes files older than retain window).
  Use sparingly — limits time travel. Default retain: var delta_vacuum_retain_hours (168).
#}
{% macro vacuum_delta(relation=this, retain_hours=none) %}
    {% if skip_delta_vacuum() %}
        {% do log('Skipping VACUUM (skip_delta_vacuum)', info=true) %}
        {{ return('') }}
    {% endif %}

    {% set hours = (retain_hours if retain_hours is not none else default_vacuum_retain_hours()) | int %}
    {% if hours < 0 %}
        {% do exceptions.raise_compiler_error('vacuum_delta retain_hours must be >= 0') %}
    {% endif %}

    {% set sql %}
        vacuum {{ relation }} retain {{ hours }} hours
    {% endset %}

    {% if maintenance_dry_run() %}
        {% do log('[dry_run] ' ~ sql, info=true) %}
        {{ return('') }}
    {% endif %}

    {% call statement('delta_vacuum_' ~ relation.identifier, fetch_result=false) %}
        {{ sql }}
    {% endcall %}
    {% do log('VACUUM complete: ' ~ relation ~ ' (retain ' ~ hours ~ ' hours)', info=true) %}
{% endmacro %}