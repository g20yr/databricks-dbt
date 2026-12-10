{{ config(**delta_managed(incremental=true, unique_key='shift_id', tags=['gold', 'fact', 'labor'])) }}

with punches as (

    select
        shift_id,
        min(case when punch_type = 'clock_in' then punched_at end) as clock_in_at,
        max(case when punch_type = 'clock_out' then punched_at end) as clock_out_at
    from {{ ref('slv_labor_punch') }}
    group by 1

),

shifts as (

    select * from {{ ref('slv_labor_shift') }}

),

joined as (

    select
        shifts.shift_id,
        shifts.store_id,
        shifts.employee_id,
        shifts.job_role,
        cast(punches.clock_in_at as date) as business_date,
        shifts.hourly_rate,
        cast(
            (unix_timestamp(punches.clock_out_at) - unix_timestamp(punches.clock_in_at)) / 3600.0
            as decimal(18, 2)
        ) as actual_hours,
        cast(
            (unix_timestamp(punches.clock_out_at) - unix_timestamp(punches.clock_in_at)) / 3600.0
            * shifts.hourly_rate
            as decimal(18, 2)
        ) as labor_cost,
        shifts.updated_at
    from shifts
    inner join punches on shifts.shift_id = punches.shift_id
    where punches.clock_in_at is not null and punches.clock_out_at is not null

)

select * from joined
where 1 = 1
{{ watermark_filter('updated_at') }}