{{
    config(
        enabled=(target.name == 'lab'),
        materialized='incremental',
        incremental_strategy=var('lab_strategy', 'merge'),
        unique_key='transaction_hash',
        on_schema_change='fail',
        merge_update_columns=var('lab_update_columns', none),
        merge_exclude_columns=var('lab_exclude_columns', none),
        tags=['lab']
    )
}}

{% set batch = var('lab_batch', 1) %}

with incoming_transactions as (

    {% if batch == 1 %}

        select *
        from values
            ('tx_001', '2026-11-09', 100),
            ('tx_002', '2026-11-10', 200),
            ('tx_003', '2026-11-15', 300)
        as t(transaction_hash, block_date, execution_fee_wei)

    {% elif batch == 2 %}

        select *
        from values
            ('tx_002', '2026-11-10', 250),
            ('tx_004', '2026-11-16', 400)
        as t(transaction_hash, block_date, execution_fee_wei)

    {% elif batch == 3 %}

    select *
    from values
        ('tx_002', '2026-11-10', 250),
        ('tx_002', '2026-11-10', 275)
    as t(transaction_hash, block_date, execution_fee_wei)

    {% elif batch == 4 %}

        select *
        from values
            ('tx_005', '2026-11-16', 500),
            ('tx_005', '2026-11-16', 550)
        as t(transaction_hash, block_date, execution_fee_wei)

    {% elif batch == 5 %}

        select *
        from values
            (null, '2026-11-16', 50)
        as t(transaction_hash, block_date, execution_fee_wei)

    {% elif batch == 6 %}

        select *
        from values
            ('tx_002', '2026-11-11', 250),
            ('tx_004', '2026-11-16', 400)
        as t(transaction_hash, block_date, execution_fee_wei)

    {% else %}

        {{ exceptions.raise_compiler_error(
            'Unsupported lab batch: ' ~ batch
        ) }}

    {% endif %}

)

select
    transaction_hash::varchar as transaction_hash,
    block_date::date as block_date,
    execution_fee_wei::number(38,0) as execution_fee_wei
from incoming_transactions