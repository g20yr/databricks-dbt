{{ config(**delta_managed(incremental=true, unique_key='line_id', tags=['silver', 'pos'])) }}

with source as (

    select * from {{ ref('pos_line') }}

),

cleaned as (

    select
        line_id,
        transaction_id,
        product_sku,
        product_name,
        cast(quantity as int) as quantity,
        cast(unit_price as decimal(18, 2)) as unit_price,
        cast(line_total as decimal(18, 2)) as line_total,
        cast(updated_at as timestamp) as updated_at
    from source
    where line_id is not null

)

select * from cleaned
where 1 = 1
{{ watermark_filter('updated_at') }}