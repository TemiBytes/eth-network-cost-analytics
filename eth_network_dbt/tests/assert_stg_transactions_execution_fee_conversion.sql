select 
    transaction_hash
    execution_fee_eth,
    execution_fee_wei
from 
    {{ref('stg_ethereum__transactions')}}
where 
    {{ eth_to_wei('execution_fee_eth') }} is distinct from execution_fee_wei