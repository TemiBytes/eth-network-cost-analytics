{% macro wei_to_eth(column_name) %}
    (({{ column_name }}) * 0.000000000000000001)::number(38, 18)
{% endmacro %}