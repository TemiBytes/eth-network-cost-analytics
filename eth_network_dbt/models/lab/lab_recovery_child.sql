{{
    config(
        enabled=(target.name == 'lab'),
        materialized='table',
        tags=['lab', 'pipeline_recovery']
    )
}}

select
    count(*) as total_transactions,
    sum(execution_fee_wei) as total_execution_fee_wei
from {{ ref('lab_recovery_parent') }}