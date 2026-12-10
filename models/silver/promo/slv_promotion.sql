{{ config(**delta_managed(incremental=true, unique_key='promo_id', tags=['silver', 'promo'])) }}

with source as (

    select * from {{ ref('promotion') }}

),

cleaned as (

    select
        promo_id,
        {{ clean_string('promo_name') }} as promo_name,
        store_id,
        cast(start_date as date) as start_date,
        cast(end_date as date) as end_date,
        cast(discount_pct as decimal(5, 2)) as discount_pct,
        coalesce(cast(is_active as boolean), true) as is_active,
        cast(updated_at as timestamp) as updated_at,
        {{ audit_columns() }}
    from source
    where promo_id is not null
      and coalesce(cast(is_active as boolean), true)

)

select * from cleaned
where 1 = 1
{{ watermark_filter('updated_at') }}