{% macro wei_to_gwei(column_name) %}
    (({{ column_name }}) * 0.000000001)::number(38, 9)
{% endmacro %}