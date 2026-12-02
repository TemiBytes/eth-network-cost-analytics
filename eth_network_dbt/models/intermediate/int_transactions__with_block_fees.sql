with

transactions as (
    select * from {{ ref('stg_ethereum__transactions') }}
),

blocks as (
    select
        block_number,
        block_hash,
        fee_recipient_address,
        base_fee_per_gas_wei,
        base_fee_per_gas_gwei
    from {{ ref('stg_ethereum__blocks') }}
),

transactions_joined_to_blocks as (
    select
        transactions.*,
        blocks.fee_recipient_address,
        blocks.base_fee_per_gas_wei,
        blocks.base_fee_per_gas_gwei,
        blocks.block_hash is not null as is_block_matched
    from transactions
    left join blocks
        on transactions.block_number = blocks.block_number
        and transactions.block_hash = blocks.block_hash
),

fee_per_gas as (
    select
        *,
        effective_gas_price_wei - base_fee_per_gas_wei as priority_fee_per_gas_wei
    from transactions_joined_to_blocks
),

fee_totals as (
    select
        *,
        receipt_gas_used * base_fee_per_gas_wei as burned_fee_wei,
        receipt_gas_used * priority_fee_per_gas_wei as priority_fee_wei
    from fee_per_gas
),

final as (
    select
        *,
        {{ wei_to_gwei('priority_fee_per_gas_wei') }} as priority_fee_per_gas_gwei,
        {{ wei_to_eth('burned_fee_wei') }} as burned_fee_eth,
        {{ wei_to_eth('priority_fee_wei') }} as priority_fee_eth
    from fee_totals
)

select * from final
