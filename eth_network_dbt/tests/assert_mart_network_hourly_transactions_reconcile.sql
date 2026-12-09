-- Every transaction in fct_transactions must be counted in mart_network_hourly.
-- The mart uses block hours as its spine (left join), so a transaction in an hour
-- with no block row would be dropped silently. This test also flags hours where the
-- mart is stale, e.g. after an fct_transactions backfill older than the microbatch lookback.
-- Returns one row per hour whose transaction count or fee totals disagree.

with mart as (

    select
        block_hour,
        total_transactions,
        total_execution_fee_wei,
        total_burned_fee_wei,
        total_priority_fee_wei
    from {{ ref('mart_network_hourly') }}

),

source_hourly as (

    select
        date_trunc('hour', block_timestamp) as block_hour,
        count(*) as total_transactions,
        sum(execution_fee_wei) as total_execution_fee_wei,
        sum(burned_fee_wei) as total_burned_fee_wei,
        sum(priority_fee_wei) as total_priority_fee_wei
    from {{ ref('fct_transactions') }}
    group by 1

)

select
    coalesce(s.block_hour, m.block_hour) as block_hour,
    s.total_transactions as source_transactions,
    m.total_transactions as mart_transactions,
    s.total_burned_fee_wei as source_burned_fee_wei,
    m.total_burned_fee_wei as mart_burned_fee_wei,
    s.total_execution_fee_wei as source_execution_fee_wei,
    s.total_priority_fee_wei as source_priority_fee_wei,
    m.total_priority_fee_wei as mart_priority_fee_wei,
    m.total_execution_fee_wei as mart_execution_fee_wei
from source_hourly as s
full outer join mart as m
    on s.block_hour = m.block_hour
where coalesce(s.total_transactions, 0) is distinct from coalesce(m.total_transactions, 0)
    or coalesce(s.total_execution_fee_wei, 0) is distinct from coalesce(m.total_execution_fee_wei, 0)
    or coalesce(s.total_burned_fee_wei, 0) is distinct from coalesce(m.total_burned_fee_wei, 0)
    or coalesce(s.total_priority_fee_wei, 0) is distinct from coalesce(m.total_priority_fee_wei, 0)
