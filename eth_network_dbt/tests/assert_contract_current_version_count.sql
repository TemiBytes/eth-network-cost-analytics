
with contract_version_timestamp as (
    select
        'timestamp' as snapshot_strategy,
        contract_address,
        count(*) as version_count
    from {{ ref('snap_contract_labels_timestamp') }}
    where dbt_valid_to is null
    group by contract_address
),
contract_versions_check as (
    select
        'check' as snapshot_strategy,
        contract_address,
        count(*) as version_count
    from {{ ref('snap_contract_labels_check') }}
    where dbt_valid_to is null
    group by contract_address
)

select *
from contract_version_timestamp as cvt
where version_count > 1
union all
select *
from contract_versions_check as cvc
where version_count > 1
