{% macro eth_to_wei(column_name) %}

    (({{ column_name }}) * 1000000000000000000)::number(38, 0)

{% endmacro %}