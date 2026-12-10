{#
  Log Delta table health metrics from DESCRIBE DETAIL (file counts, size, partition info).
#}
{% macro log_delta_detail(relation=this) %}
    {% if not execute %}
        {{ return('') }}
    {% endif %}

    {% set sql %}
        describe detail {{ relation }}
    {% endset %}
    {% set result = run_query(sql) %}
    {% if result | length == 0 %}
        {% do log('DESCRIBE DETAIL returned no rows for ' ~ relation, info=true) %}
        {{ return('') }}
    {% endif %}
    {% for row in result %}
        {% do log('Delta detail for ' ~ relation ~ ': ' ~ row, info=true) %}
    {% endfor %}
{% endmacro %}