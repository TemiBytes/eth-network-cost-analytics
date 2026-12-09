{{
    config(
        materialized='incremental',
        incremental_strategy='microbatch',
        event_time='block_hour',
        begin='2026-10-01',
        batch_size='day',
        lookback=2,
        full_refresh=false
    )
}}

-- Both refs declare event_time = block_timestamp, so microbatch limits each

with blocks as (

    select
        date_trunc('hour', block_timestamp) as block_hour,
        gas_used,
        gas_limit
    from {{ ref('stg_ethereum__blocks') }}

),

transactions as (

    select
        date_trunc('hour', block_timestamp) as block_hour,
        is_successful,
        execution_fee_wei,
        burned_fee_wei,
        priority_fee_wei
    from {{ ref('fct_transactions') }}

),

-- aggregate each grain to the hour BEFORE joining,
-- so the join is 1:1 on block_hour and cannot fan out.
hourly_blocks as (

    select
        block_hour,
        -- block_number is unique in staging, so count(*) avoids a distinct aggregate.
        count(*) as total_blocks,
        sum(gas_used) as total_gas_used,
        sum(gas_limit) as total_gas_limit
    from blocks
    group by block_hour

),

hourly_transactions as (

    select
        block_hour,
        count(*) as total_transactions,
        count_if(is_successful) as successful_transactions,
        count_if(not is_successful) as failed_transactions,
        -- Aggregate exact wei only; convert to ETH once, after aggregation.
        sum(execution_fee_wei) as total_execution_fee_wei,
        sum(burned_fee_wei) as total_burned_fee_wei,
        sum(priority_fee_wei) as total_priority_fee_wei
    from transactions
    group by block_hour

),

-- Block hours are the reporting spine. Hours with blocks but no
-- transactions report zero counts and fees rather than nulls.
joined as (

    select
        hb.block_hour,
        hb.total_blocks,
        coalesce(ht.total_transactions, 0) as total_transactions,
        coalesce(ht.successful_transactions, 0) as successful_transactions,
        coalesce(ht.failed_transactions, 0) as failed_transactions,
        hb.total_gas_used,
        hb.total_gas_limit,
        coalesce(ht.total_execution_fee_wei, 0) as total_execution_fee_wei,
        coalesce(ht.total_burned_fee_wei, 0) as total_burned_fee_wei,
        coalesce(ht.total_priority_fee_wei, 0) as total_priority_fee_wei
    from hourly_blocks as hb
    left join hourly_transactions as ht
        on hb.block_hour = ht.block_hour

),

-- every percentage and average is a ratio of hourly sums,
-- never an average of per-block or per-transaction ratios.
final as (

    select
        block_hour,
        block_hour::date as block_date,

        total_blocks,
        total_transactions,
        successful_transactions,
        failed_transactions,
        -- Null when the hour has no transactions (safe_divide uses nullif).
        ({{ safe_divide('100 * failed_transactions', 'total_transactions') }})::number(9, 6)
            as transaction_failure_rate_pct,

        total_gas_used,
        total_gas_limit,
        -- Multiply by 100 before dividing so the 6-decimal division scale applies to the percentage.
        ({{ safe_divide('100 * total_gas_used', 'total_gas_limit') }})::number(9, 6)
            as gas_utilization_pct,

        total_execution_fee_wei,
        {{ wei_to_eth('total_execution_fee_wei') }} as total_execution_fee_eth,
        total_burned_fee_wei,
        {{ wei_to_eth('total_burned_fee_wei') }} as total_burned_fee_eth,
        total_priority_fee_wei,
        {{ wei_to_eth('total_priority_fee_wei') }} as total_priority_fee_eth,

        -- Null when the hour has no transactions.
        ({{ safe_divide(wei_to_eth('total_execution_fee_wei'), 'total_transactions') }})::number(38, 18)
            as avg_execution_fee_eth
    from joined

)

select * from final
