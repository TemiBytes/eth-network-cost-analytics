{{
    config(
        materialized='incremental',
        unique_key='transaction_hash',
        incremental_strategy='merge',
        on_schema_change='fail'
    )
}}

{% set lookback_days = var('transaction_lookback_days', 2) %}
{% set backfill_date = var('transaction_backfill_date', none) %}

{% if lookback_days is not integer or lookback_days < 0 %}

    {{ exceptions.raise_compiler_error(
        'transaction_lookback_days must be a non-negative integer.'
    ) }}

{% endif %}

with transactions as (
    select 
        *
    from {{ ref('int_transactions__with_block_fees') }}

    {% if is_incremental() %}

    where (
        block_date >= (
            select coalesce(
                dateadd(day, -{{ lookback_days }}, max(block_date)),
                '1900-01-01'::date
            )
            from {{ this }}
        )

        {% if backfill_date is not none %}
            or block_date = '{{ backfill_date }}'::date
        {% endif %}
    )
    {% endif %}
),
transaction_types as (
    select
        transaction_type,
        transaction_type_name
    from {{ ref('transaction_types') }}
),
enriched as (
    select 
        -- identifiers and time
        t.transaction_hash,
        t.block_number,
        t.block_hash,
        t.transaction_index,
        t.block_timestamp,
        t.block_date,
        
        -- addresses and classifications
        t.from_address,
        t.to_address,
        t.receipt_contract_address,
        t.fee_recipient_address,
        t.transaction_type,
        coalesce(tt.transaction_type_name, 'Unknown') as transaction_type_name,
        t.is_successful,

        -- gas metrics
        t.gas_limit,
        t.receipt_gas_used,
        t.effective_gas_price_wei,
        t.effective_gas_price_gwei,
        t.base_fee_per_gas_wei,
        t.base_fee_per_gas_gwei,
        t.priority_fee_per_gas_wei,
        t.priority_fee_per_gas_gwei,

        -- monetary metrics
        t.transaction_value_eth_approx,
        t.execution_fee_wei,
        t.execution_fee_eth,
        t.burned_fee_wei,
        t.burned_fee_eth,
        t.priority_fee_wei,
        t.priority_fee_eth,

        -- operational metadata
        t.is_block_matched,
        t._loaded_at,
        t.last_modified
    from transactions t
    left join transaction_types tt 
    on t.transaction_type = tt.transaction_type
)
select * from enriched