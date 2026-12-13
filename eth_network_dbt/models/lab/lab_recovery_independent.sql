{{
    config(
        enabled=(target.name == 'lab'),
        materialized='table',
        tags=['lab', 'pipeline_recovery']
    )
}}

select
    1 as pipeline_identifier,
    'independent_pipeline'::varchar as pipeline_name