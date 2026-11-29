-- block_date (from block_timestamp) should match the raw date= file partition.
-- warn: downstream uses block_date, so a mismatch is a provider finding, not corrupt output (ED-022).
{{ config(severity='warn') }}

select
    block_number,
    block_timestamp,
    block_date,
    partition_date
from {{ ref('stg_ethereum__blocks') }}
where block_date is distinct from partition_date
