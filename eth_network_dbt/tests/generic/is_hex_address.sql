{% test is_hex_address(model, column_name) %}

select
    {{column_name}}
from
    {{model}}
where 
    {{column_name}} is not null
    and not regexp_like(
            {{column_name}},
            '^0x[0-9a-fA-F]{40}$'
)

{% endtest %}