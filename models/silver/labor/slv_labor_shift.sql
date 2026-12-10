{{ config(**delta_managed(incremental=true, unique_key='shift_id', tags=['silver', 'labor'])) }}

with source as (

    select * from {{ ref('labor_shift') }}

),

cleaned as (

    select
        shift_id,
        store_id,
        employee_id,
        lower(trim(role)) as job_role,
        cast(scheduled_start as timestamp) as scheduled_start,
        cast(scheduled_end as timestamp) as scheduled_end,
        cast(hourly_rate as decimal(18, 2)) as hourly_rate,
        cast(updated_at as timestamp) as updated_at
    from source
    where shift_id is not null

)

select * from cleaned
where 1 = 1
{{ watermark_filter('updated_at') }}