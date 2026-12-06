select
    transaction_hash::varchar as transaction_hash,
    1::number(38,0) as block_number,
    null::varchar as block_hash,
    0::number(38,0) as transaction_index,

    null::varchar as from_address,
    null::varchar as to_address,
    null::varchar as receipt_contract_address,
    null::number(38,0) as nonce,
    null::varchar as input,

    null::number(38,0) as gas_limit,
    null::number(38,0) as receipt_gas_used,
    null::number(38,0) as receipt_cumulative_gas_used,

    null::number(38,0) as gas_price_wei,
    null::number(38,9) as gas_price_gwei,
    null::number(38,0) as effective_gas_price_wei,
    null::number(38,9) as effective_gas_price_gwei,

    null::number(38,0) as max_fee_per_gas_wei,
    null::number(38,9) as max_fee_per_gas_gwei,
    null::number(38,0) as max_priority_fee_per_gas_wei,
    null::number(38,9) as max_priority_fee_per_gas_gwei,

    null::float as transaction_value_wei_approx,
    1::number(38,0) as receipt_status,
    transaction_type::number(38,0) as transaction_type,

    block_date::timestamp_ntz as block_timestamp,
    block_date::date as block_date,
    block_date::date as partition_date,

    null::timestamp_ntz as last_modified,
    null::varchar as _source_file,
    null::timestamp_ntz as _file_last_modified,
    null::timestamp_ltz as _loaded_at,

    null::float as transaction_value_eth_approx,
    execution_fee_wei::number(38,0) as execution_fee_wei,
    true::boolean as is_successful,

    (execution_fee_wei * 0.000000000000000001)
        ::number(38,18) as execution_fee_eth,

    null::varchar as fee_recipient_address,
    null::number(38,0) as base_fee_per_gas_wei,
    null::number(38,9) as base_fee_per_gas_gwei,
    true::boolean as is_block_matched,

    null::number(38,0) as priority_fee_per_gas_wei,
    null::number(38,9) as priority_fee_per_gas_gwei,
    null::number(38,0) as burned_fee_wei,
    null::number(38,18) as burned_fee_eth,
    null::number(38,0) as priority_fee_wei,
    null::number(38,18) as priority_fee_eth

from values
    ('tx_001', '2026-11-09', 150, 0),
    ('tx_002', '2026-11-13', 250, 2),
    ('tx_003', '2026-11-15', 300, 2),
    ('tx_004', '2026-11-16', 400, 99)

as t (
    transaction_hash,
    block_date,
    execution_fee_wei,
    transaction_type
)