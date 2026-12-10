{{ config(**delta_managed(incremental=true, unique_key='product_sku', tags=['silver', 'inventory'])) }}

with source as (

    select * from {{ ref('product') }}

),

cleaned as (

    select
        {{ normalize_upper('product_sku') }} as product_sku,
        {{ clean_string('product_name') }} as product_name,
        {{ clean_string('category') }} as category,
        {{ cents_to_decimal('unit_cost_cents') }} as unit_cost,
        coalesce(cast(is_active as boolean), true) as is_active,
        cast(updated_at as timestamp) as updated_at,
        {{ audit_columns() }}
    from source
    where product_sku is not null
      and coalesce(cast(is_active as boolean), true)

)

select * from cleaned
where 1 = 1
{{ watermark_filter('updated_at') }}