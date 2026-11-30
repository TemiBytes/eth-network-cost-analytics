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
        -- wei_to_gwei multiplies by 0.000000001(1e-9) rather than dividing: number(38,0) * a 9-decimal literal
        -- keeps scale 9 exactly, whereas integer division stops at 6 decimal places.
        {{ wei_to_gwei('base_fee_per_gas') }} as base_fee_per_gas_gwei,
        -- Multiply by 100 before dividing so the 6-decimal division scale applies to the percentage.
        ({{ safe_divide('100 * gas_used', 'gas_limit') }})::number(9, 6) as gas_utilization_pct,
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