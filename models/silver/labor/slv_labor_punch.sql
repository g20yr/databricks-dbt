{{ config(**delta_managed(incremental=true, unique_key='punch_id', tags=['silver', 'labor'])) }}

with source as (

    select * from {{ ref('labor_punch') }}

),

cleaned as (

    select
        punch_id,
        shift_id,
        lower(trim(punch_type)) as punch_type,
        cast(punched_at as timestamp) as punched_at,
        cast(updated_at as timestamp) as updated_at
    from source
    where punch_id is not null

)

select * from cleaned
where 1 = 1
{{ watermark_filter('updated_at') }}