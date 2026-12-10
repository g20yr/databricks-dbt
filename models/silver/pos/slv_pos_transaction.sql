{{ config(**delta_managed(incremental=true, unique_key='transaction_id', tags=['silver', 'pos'])) }}

with source as (

    select * from {{ ref('pos_header') }}

),

cleaned as (

    select
        transaction_id,
        store_id,
        cast(business_date as date) as business_date,
        cast(subtotal as decimal(18, 2)) as subtotal,
        cast(tax as decimal(18, 2)) as tax,
        cast(total as decimal(18, 2)) as total,
        cast(updated_at as timestamp) as updated_at
    from source
    where transaction_id is not null

)

select * from cleaned
where 1 = 1
{{ watermark_filter('updated_at') }}