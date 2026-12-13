{{
    config(
        enabled=(target.name == 'lab'),
        materialized='table',
        tags=['lab', 'pipeline_recovery']
    )
}}

with transactions as (

    select *
    from values
        ('tx_001', 100),
        ('tx_002', 200),
        ('tx_003', 300)
    as t(transaction_hash, execution_fee_wei)

)

select
    transaction_hash::varchar as transaction_hash,
    execution_fee_wei::number(38,0) as execution_fee_wei
from transactions