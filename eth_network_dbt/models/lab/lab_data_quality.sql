{{
    config(
        enabled=(target.name == 'lab'),
        materialized='table',
        tags=['lab', 'data_quality']
    )
}}

with transactions as (

    select *
    from values
        ('tx_001', '2026-11-15', 100),
        ('tx_002', '2026-11-15', -10),
        ('tx_003', '2026-11-16', -20),
        ('tx_004', '2026-11-16', 0),
        ('tx_005', '2026-11-16', null)
    as t(
        transaction_hash,
        block_date,
        execution_fee_wei
    )

)

select
    transaction_hash::varchar as transaction_hash,
    block_date::date as block_date,
    execution_fee_wei::number(38,0) as execution_fee_wei
from transactions