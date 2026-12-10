{% macro cents_to_decimal(cents_column, scale=2) %}
    cast({{ cents_column }} as decimal(18, {{ scale }})) / 100
{% endmacro %}


{% macro safe_divide(numerator, denominator, default_value=none) %}
    case
        when {{ denominator }} is null or {{ denominator }} = 0
        then {% if default_value is none %}null{% else %}{{ default_value }}{% endif %}
        else {{ numerator }} / {{ denominator }}
    end
{% endmacro %}