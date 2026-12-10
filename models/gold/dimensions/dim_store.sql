{{ config(**delta_managed(tags=['gold', 'dimension'])) }}

select
    store_id,
    store_name,
    region,
    city,
    cast(opened_date as date) as opened_date
from {{ source('raw_shared', 'store') }}