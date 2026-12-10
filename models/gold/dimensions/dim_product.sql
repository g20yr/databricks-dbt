{{ config(**delta_managed(tags=['gold', 'dimension', 'inventory'])) }}

select
    product_sku,
    product_name,
    category,
    unit_cost,
    is_active,
    updated_at,
    {{ audit_columns() }}
from {{ ref('slv_product') }}