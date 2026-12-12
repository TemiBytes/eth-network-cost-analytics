{{ config(
    group='network_engineering'
) }}

select 
    transaction_hash,
    block_number,
    block_hash,
    burned_fee_wei,
    priority_fee_wei,
    execution_fee_wei
from 
{{ ref('int_transactions__with_block_fees') }}
where
    burned_fee_wei + priority_fee_wei is distinct from execution_fee_wei
   