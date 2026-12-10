{{ config(**delta_managed(
    incremental=true,
    unique_key='line_id',
    zorder=['store_id', 'business_date'],
    tags=['gold', 'fact', 'pos', 'delta_maintenance'],
)) }}

with lines as (

    select * from {{ ref('slv_pos_line_item') }}

),

headers as (

    select * from {{ ref('slv_pos_transaction') }}

),

joined as (

    select
        lines.line_id,
        lines.transaction_id,
        headers.store_id,
        headers.business_date,
        lines.product_sku,
        lines.product_name,
        lines.quantity,
        lines.unit_price,
        lines.line_total as net_sales,
        lines.updated_at
    from lines
    inner join headers on lines.transaction_id = headers.transaction_id

)

select * from joined
where 1 = 1
{{ watermark_filter('updated_at') }}