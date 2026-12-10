{{ config(**delta_managed(incremental=true, unique_key='redemption_id', tags=['gold', 'fact', 'promo'])) }}

with redemptions as (

    select * from {{ ref('slv_promo_redemption') }}

),

promotions as (

    select * from {{ ref('slv_promotion') }}

),

enriched as (

    select
        redemptions.redemption_id,
        redemptions.promo_id,
        promotions.promo_name,
        redemptions.transaction_id,
        redemptions.store_id,
        redemptions.business_date,
        redemptions.discount_amount,
        promotions.discount_pct,
        redemptions.updated_at,
        {{ audit_columns() }}
    from redemptions
    inner join promotions on redemptions.promo_id = promotions.promo_id

)

select * from enriched
where 1 = 1
{{ watermark_filter('updated_at') }}