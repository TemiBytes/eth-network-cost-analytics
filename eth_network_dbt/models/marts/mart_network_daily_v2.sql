{{ config(
    materialized='table',
    pre_hook="select current_timestamp() as model_started",
    post_hook="grant usage on schema {{ this.database }}.{{ this.schema }} to role REPORTER"
) }}

with hourly as (
    select 
        *
    from {{ ref('mart_network_hourly') }}
),

daily_aggregated as (
    select 
        block_date,
        count(block_hour) as total_hours,
        sum(total_blocks) as total_blocks,
        sum(total_transactions) as total_transactions,
        sum(successful_transactions) as successful_transactions,
        sum(failed_transactions) as failed_transactions,
        sum(total_gas_used) as total_gas_used,
        sum(total_gas_limit) as total_gas_limit,
        sum(total_execution_fee_wei) as total_execution_fee_wei,
        sum(total_burned_fee_wei) as total_burned_fee_wei,
        sum(total_priority_fee_wei) as total_priority_fee_wei
    from hourly
    group by block_date
),
final as (
    select
        block_date,
        total_hours,
        total_blocks,
        total_transactions,
        successful_transactions,
        failed_transactions,
        ({{safe_divide('100 * failed_transactions', 'total_transactions') }})::numeric(9,6) as transaction_failure_rate_pct,
        total_gas_used,
        total_gas_limit,
        ({{ safe_divide('100 * total_gas_used', 'total_gas_limit') }})::number(9, 6) as gas_utilization_pct,
        total_execution_fee_wei,
         {{ wei_to_eth('total_execution_fee_wei') }} as total_execution_fee_eth,
        total_burned_fee_wei,
        {{ wei_to_eth('total_burned_fee_wei') }} as total_burned_fee_eth,
        total_priority_fee_wei,
        {{ wei_to_eth('total_priority_fee_wei') }} as total_priority_fee_eth,
        ({{ safe_divide(wei_to_eth('total_execution_fee_wei'), 'total_transactions') }})::number(38, 18) as avg_execution_fee_per_transaction_eth
    from daily_aggregated
)
select * from final
