with source as (
    select 
        *
    from  {{ source('ethereum', 'contracts') }}
),
renamed as (
    select 
        address as contract_address,
        block_number,
        block_hash,
        block_timestamp,
        block_timestamp::date as block_date,
        date::date as partition_date,
        last_modified,
        _source_file,
        _file_last_modified,
        _loaded_at
    from source
),
deduplicated as(
    select 
        contract_address,
        block_number,
        block_hash,
        block_timestamp,
        block_date,
        partition_date,
        last_modified,
        _source_file,
        _file_last_modified,
        _loaded_at
    from renamed
    qualify row_number() over(
        partition by contract_address, block_number
        order by 
            last_modified desc nulls last,
            _loaded_at desc nulls last,
            _file_last_modified desc nulls last,
            _source_file desc nulls last
    ) = 1
)
select * from deduplicated