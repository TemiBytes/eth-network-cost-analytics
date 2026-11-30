with source as (
    select
        *
    from {{ source('ethereum', 'transactions') }}
),
renamed as (
    select 
        hash as transaction_hash,
        block_number,
        block_hash,
        transaction_index,
        from_address,
        to_address,
        receipt_contract_address,
        nonce,
        input,
        gas as gas_limit,
        receipt_gas_used,
        receipt_cumulative_gas_used,
        gas_price as gas_price_wei,
        {{ wei_to_gwei('gas_price') }} as gas_price_gwei,
        receipt_effective_gas_price as effective_gas_price_wei,
        {{ wei_to_gwei('receipt_effective_gas_price') }} as effective_gas_price_gwei,
        max_fee_per_gas as max_fee_per_gas_wei,
        {{ wei_to_gwei('max_fee_per_gas') }} as max_fee_per_gas_gwei,
        max_priority_fee_per_gas as max_priority_fee_per_gas_wei,
        {{ wei_to_gwei('max_priority_fee_per_gas') }} as max_priority_fee_per_gas_gwei,
        value as transaction_value_wei_approx,
        receipt_status,
        transaction_type,
        block_timestamp,
        block_timestamp::date as block_date,
        date::date as partition_date,
        last_modified,
        _source_file,
        _file_last_modified,
        _loaded_at
    from 
        source
),
derived as (
    select
        *,
        -- Preserve the approximate nature of the source FLOAT.
        transaction_value_wei_approx * 0.000000000000000001
            as transaction_value_eth_approx,

        receipt_gas_used * effective_gas_price_wei
            as execution_fee_wei,

        (receipt_status = 1) as is_successful
    from renamed
),
final as (
    select
        *,
        {{ wei_to_eth('execution_fee_wei') }} as execution_fee_eth
    from derived
)
select *
from final