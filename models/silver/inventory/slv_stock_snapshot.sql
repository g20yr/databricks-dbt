{{ config(**delta_managed(incremental=true, unique_key='snapshot_id', tags=['silver', 'inventory'])) }}

with source as (

    select * from {{ ref('stock_snapshot') }}

),

cleaned as (

    select
        snapshot_id,
        store_id,
        {{ normalize_upper('product_sku') }} as product_sku,
        cast(quantity_on_hand as int) as quantity_on_hand,
        cast(business_date as date) as business_date,
        cast(updated_at as timestamp) as updated_at,
        {{ audit_columns() }}
    from source
    where snapshot_id is not null

)

select * from cleaned
where 1 = 1
{{ watermark_filter('updated_at') }}