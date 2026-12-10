{{ config(**delta_managed(incremental=true, unique_key='redemption_id', tags=['silver', 'promo'])) }}

with source as (

    select * from {{ ref('promo_redemption') }}

),

cleaned as (

    select
        redemption_id,
        promo_id,
        transaction_id,
        store_id,
        cast(business_date as date) as business_date,
        cast(discount_amount as decimal(18, 2)) as discount_amount,
        cast(updated_at as timestamp) as updated_at,
        {{ audit_columns() }}
    from source
    where redemption_id is not null

)

select * from cleaned
where 1 = 1
{{ watermark_filter('updated_at') }}