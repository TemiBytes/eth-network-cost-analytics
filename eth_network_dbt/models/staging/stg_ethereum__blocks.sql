with source as (
    select 
        *
    from {{ source('ethereum', 'blocks') }}
),
renamed as (
    select 
        number as block_number,
        hash as block_hash,
        timestamp as block_timestamp,
        miner as fee_recipient_address,
        size as block_size_bytes,
        difficulty,
        nonce,
        gas_used,
        gas_limit,
        base_fee_per_gas as base_fee_per_gas_wei,
        -- Multiply rather than divide: number(38,0) * a 9-decimal literal keeps scale 9 exactly,
        -- whereas integer division stops at 6 decimal places.
        -- Swap for the wei_to_gwei() macro after Task 2.4.
        (base_fee_per_gas * 0.000000001)::number(38,9) as base_fee_per_gas_gwei,
        -- Multiply by 100 before dividing so the 6-decimal division scale applies to the percentage.
        -- Kept in staging by decision (see engineering_decisions.md). Swap for safe_divide after Task 2.4.
        (100 * gas_used / nullif(gas_limit, 0))::number(9,6) as gas_utilization_pct,
        transaction_count,
        parent_hash,
        timestamp::date as block_date,
        date::date as partition_date,
        last_modified,
        extra_data,
        logs_bloom,
        state_root,
        receipts_root,
        transactions_root,
        sha3_uncles,
        _source_file,
        _file_last_modified,
        _loaded_at
    from source
)
select 
    *
from renamed